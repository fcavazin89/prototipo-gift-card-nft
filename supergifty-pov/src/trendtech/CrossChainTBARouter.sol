// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./TrendTechModule.sol";

/**
 * @title CrossChainTBARouter
 * @dev Módulo TrendTech para interoperabilidade cross-chain de TBAs.
 * Implementa a tendência "Cross-Chain UX" via LayerZero/CCIP.
 *
 * Fluxo:
 *   Chain A: lockFunds → sendMessage → pendingTransfer criado
 *   Chain B: onMessageReceived → releaseFunds → TBA destino atualizado
 */
contract CrossChainTBARouter is TrendTechModule {

    // ─── Interface do messenger cross-chain ──────────────────────────────────

    interface ICrossChainMessenger {
        function send(
            uint256 destChainId,
            bytes calldata payload,
            uint256 confirmations
        ) external payable returns (bytes32 messageHash);
    }

    // ─── Estruturas ───────────────────────────────────────────────────────────

    struct ChainConfig {
        bool     enabled;
        uint256  minConfirmations;
        uint256  maxSlippagePct;        // Slippage máximo em swaps cross-chain (basis points)
        address[] supportedProtocols;   // DeFi suportados na chain destino
    }

    struct CrossChainMessage {
        uint256 sourceChain;
        uint256 destChain;
        address sender;
        address recipient;
        uint256 tokenId;
        uint256 amount;
        bytes   payload;
        uint256 nonce;
    }

    struct TransferState {
        uint256 sourceChainId;
        uint256 destChainId;
        address sender;
        address recipient;
        uint256 tokenId;
        uint256 amount;
        uint256 initiatedAt;
        bool    completed;
        bytes32 messageHash;
    }

    // ─── Estado ───────────────────────────────────────────────────────────────

    ICrossChainMessenger public messenger;
    address public admin;

    mapping(uint256 => ChainConfig) public chainConfigs;
    mapping(bytes32 => TransferState) public pendingTransfers;
    mapping(address => uint256) public nonces;

    // Escrow interno: tokenId → amount locked
    mapping(uint256 => uint256) public lockedFunds;

    uint256 public totalTransfersInitiated;
    uint256 public totalTransfersCompleted;

    // ─── Eventos ──────────────────────────────────────────────────────────────

    event CrossChainTransferInitiated(
        bytes32 indexed transferId,
        uint256 tokenId,
        uint256 sourceChainId,
        uint256 destChainId,
        uint256 amount
    );
    event CrossChainTransferCompleted(
        bytes32 indexed transferId,
        uint256 tokenId,
        uint256 amount
    );

    modifier onlyAdmin()    { require(msg.sender == admin, "Only admin"); _; }
    modifier onlyMessenger(){ require(msg.sender == address(messenger), "Only messenger"); _; }

    constructor(address _messenger, address _admin) {
        messenger = ICrossChainMessenger(_messenger);
        admin     = _admin;
        moduleMetadata = ModuleMetadata({
            trendId: "CROSS_CHAIN_UX",
            technologyStandard: "LayerZero/CCIP",
            version: "4.0.0",
            deployedAt: block.timestamp,
            auditor: address(0),
            isOptional: true
        });
    }

    // ─── Configuração de chains ───────────────────────────────────────────────

    function configureChain(
        uint256 chainId,
        bool enabled,
        uint256 minConfirmations,
        uint256 maxSlippagePct
    ) external onlyAdmin {
        chainConfigs[chainId].enabled          = enabled;
        chainConfigs[chainId].minConfirmations = minConfirmations;
        chainConfigs[chainId].maxSlippagePct   = maxSlippagePct;
    }

    // ─── Transferência cross-chain ────────────────────────────────────────────

    /**
     * @dev Inicia transferência de TBA para outra chain.
     * Bloqueia fundos no escrow local antes de enviar mensagem.
     */
    function initiateCrossChainTransfer(
        uint256 tokenId,
        uint256 destChainId,
        address recipient,
        uint256 amount,
        bytes calldata payload
    ) external payable returns (bytes32 transferId) {

        ChainConfig storage destConfig = chainConfigs[destChainId];
        require(destConfig.enabled, "Destination chain not supported");
        require(amount > 0, "Amount must be > 0");

        // Lock de fundos em escrow
        lockedFunds[tokenId] += amount;

        uint256 currentNonce = ++nonces[msg.sender];

        CrossChainMessage memory message = CrossChainMessage({
            sourceChain: block.chainid,
            destChain:   destChainId,
            sender:      msg.sender,
            recipient:   recipient,
            tokenId:     tokenId,
            amount:      amount,
            payload:     payload,
            nonce:       currentNonce
        });

        bytes32 messageHash = messenger.send{value: msg.value}(
            destChainId,
            abi.encode(message),
            destConfig.minConfirmations
        );

        transferId = keccak256(abi.encodePacked(messageHash, currentNonce));

        pendingTransfers[transferId] = TransferState({
            sourceChainId: block.chainid,
            destChainId:   destChainId,
            sender:        msg.sender,
            recipient:     recipient,
            tokenId:       tokenId,
            amount:        amount,
            initiatedAt:   block.timestamp,
            completed:     false,
            messageHash:   messageHash
        });

        totalTransfersInitiated++;

        emit CrossChainTransferInitiated(transferId, tokenId, block.chainid, destChainId, amount);
    }

    /**
     * @dev Callback chamado pelo messenger ao receber mensagem na chain destino.
     * Libera fundos e marca transferência como concluída.
     */
    function onCrossChainMessageReceived(
        bytes32 messageHash,
        uint256 sourceChainId,
        bytes calldata payload
    ) external onlyMessenger {

        CrossChainMessage memory message = abi.decode(payload, (CrossChainMessage));

        require(
            message.sourceChain == sourceChainId &&
            message.destChain == block.chainid,
            "Chain mismatch"
        );

        bytes32 transferId = keccak256(abi.encodePacked(messageHash, message.nonce));
        TransferState storage transfer = pendingTransfers[transferId];
        require(!transfer.completed, "Transfer already completed");

        // Em produção: criar/atualizar TBA na chain destino e transferir tokens
        // Aqui registramos a conclusão para rastreabilidade
        transfer.completed = true;
        totalTransfersCompleted++;

        emit CrossChainTransferCompleted(transferId, message.tokenId, message.amount);
    }

    // ─── Score de relevância ─────────────────────────────────────────────────

    function evaluateTrendRelevance(bytes32 /*instanceId*/)
        public
        view
        override
        returns (uint256 currentScore, bytes32[] memory signals)
    {
        // Relevância cresce com volume de transferências cross-chain
        uint256 completionRate = totalTransfersInitiated > 0
            ? (totalTransfersCompleted * 100) / totalTransfersInitiated
            : 0;

        currentScore = (totalTransfersCompleted * 3) + (completionRate * 7);
        if (currentScore > 1000) currentScore = 1000;

        signals = new bytes32[](2);
        signals[0] = bytes32(totalTransfersInitiated);
        signals[1] = bytes32(totalTransfersCompleted);
    }
}

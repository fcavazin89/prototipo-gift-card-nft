// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";
import "./IVoucherNFT.sol";
import "./IGiftyDeFi.sol";
import "./IGiftyCashback.sol";
import "./IGiftyZK.sol";

/**
 * @title VoucherManager
 * @dev Contrato para gerenciamento avançado de vouchers no ecossistema GIFTY
 * @notice Integra vouchers com funcionalidades DeFi, Cashback e ZK do GIFTY
 * @custom:doc "Yellow Paper Acadêmico" - Arquitetura Modular e Escalável
 */
contract VoucherManager is Ownable {
    // Interfaces dos contratos
    IVoucherNFT public immutable voucherNFT;
    IGiftyDeFi public immutable giftyDeFi;
    IGiftyCashback public immutable giftyCashback;
    IGiftyZK public immutable giftyZK;
    
    // Tipos de voucher
    enum VoucherType { GENERIC, DISCOUNT, GIFT, REWARD, EDUCATIONAL }
    
    // Categorias de voucher
    mapping(string => bool) public categoriasPermitidas;
    
    // Comerciantes autorizados
    mapping(address => bool) public comerciantesAutorizados;
    
    // Eventos
    event VoucherTypeRegistered(string category, VoucherType voucherType);
    event MerchantAuthorized(address merchant);
    event MerchantDeauthorized(address merchant);
    event BulkVoucherCreated(uint256 startIndex, uint256 endIndex);
    event VoucherTypeUpdated(uint256 tokenId, VoucherType newType);

    /**
     * @dev Construtor
     */
    constructor(
        address _voucherNFT,
        address _giftyDeFi,
        address _giftyCashback,
        address _giftyZK
    ) Ownable(msg.sender) {
        require(_voucherNFT != address(0), "VoucherNFT address cannot be zero");
        require(_giftyDeFi != address(0), "GiftyDeFi address cannot be zero");
        require(_giftyCashback != address(0), "GiftyCashback address cannot be zero");
        require(_giftyZK != address(0), "GiftyZK address cannot be zero");

        voucherNFT = IVoucherNFT(_voucherNFT);
        giftyDeFi = IGiftyDeFi(_giftyDeFi);
        giftyCashback = IGiftyCashback(_giftyCashback);
        giftyZK = IGiftyZK(_giftyZK);
        
        // Registra categorias padrão
        categoriasPermitidas["Alimentacao"] = true;
        categoriasPermitidas["Educacao"] = true;
        categoriasPermitidas["Saude"] = true;
        categoriasPermitidas["Lazer"] = true;
        categoriasPermitidas["Transporte"] = true;
        categoriasPermitidas["Vestuario"] = true;
    }

    /**
     * @dev Modificador para verificar se o chamador é o proprietário do voucher
     */
    modifier onlyVoucherOwner(uint256 tokenId) {
        require(voucherNFT.ownerOf(tokenId) == msg.sender, "Not voucher owner");
        _;
    }

    /**
     * @dev Cria múltiplos vouchers em lote
     * @custom:doc "Yellow Paper Acadêmico" - Escalabilidade e Modularidade
     */
    function createBulkVouchers(
        address[] memory destinatarios,
        string[] memory nomes,
        string[] memory generos,
        uint256[] memory valores,
        string[] memory moedas,
        string[] memory descricoes,
        string[] memory observacoes,
        uint256 diasValidade,
        uint256[] memory saldos
    ) external onlyOwner {
        require(
            destinatarios.length == nomes.length &&
            nomes.length == generos.length &&
            generos.length == valores.length &&
            valores.length == moedas.length &&
            moedas.length == descricoes.length &&
            descricoes.length == observacoes.length &&
            observacoes.length == saldos.length,
            "Arrays length mismatch"
        );
        
        uint256 startIndex = voucherNFT.getCurrentTokenId() + 1;
        
        for (uint256 i = 0; i < destinatarios.length; i++) {
            voucherNFT.createVoucher(
                destinatarios[i],
                nomes[i],
                generos[i],
                valores[i],
                moedas[i],
                observacoes[i],
                diasValidade,
                saldos[i]
            );
        }
        
        uint256 endIndex = voucherNFT.getCurrentTokenId();
        emit BulkVoucherCreated(startIndex, endIndex);
    }

    /**
     * @dev Registra uma nova categoria de voucher
     */
    function registerCategory(string memory categoria) external onlyOwner {
        require(bytes(categoria).length > 0, "Categoria invalida");
        categoriasPermitidas[categoria] = true;
        emit VoucherTypeRegistered(categoria, VoucherType.GENERIC);
    }

    /**
     * @dev Autoriza um comerciante para resgatar vouchers
     */
    function authorizeMerchant(address merchant) external onlyOwner {
        require(merchant != address(0), "Endereco invalido");
        comerciantesAutorizados[merchant] = true;
        emit MerchantAuthorized(merchant);
    }

    /**
     * @dev Desautoriza um comerciante
     */
    function deauthorizeMerchant(address merchant) external onlyOwner {
        comerciantesAutorizados[merchant] = false;
        emit MerchantDeauthorized(merchant);
    }

    /**
     * @dev Resgata um voucher com funcionalidades DeFi
     * @custom:doc "PROPOSTA CIELO - GIFTY .pdf" - "APLICAÇÃO DEFI - 2ª Parte do protótipo (Pesquisas em desenvolvimento)"
     */
    function redeemVoucherWithDeFi(
        uint256 tokenId,
        bool enableDeFi
    ) external onlyVoucherOwner(tokenId) {
        // Primeiro resgata o voucher
        voucherNFT.redeemVoucher(tokenId, msg.sender);
        
        // Se habilitado, aplica funcionalidades DeFi
        if (enableDeFi) {
            // Aqui poderia integrar com o sistema DeFi do GIFTY
            // Por exemplo, staking automático de parte do valor
        }
    }

    /**
     * @dev Resgata um voucher com cashback
     * @custom:doc "White Paper GIFTY HEICTOR_.docx.pdf" - Gamificação Financeira
     */
    function redeemVoucherWithCashback(
        uint256 tokenId,
        address merchant
    ) external onlyVoucherOwner(tokenId) {
        // Primeiro resgata o voucher
        voucherNFT.redeemVoucher(tokenId, merchant);
        
        // Registra cashback
        uint256 balance = voucherNFT.getBalance(tokenId);
        if (balance > 0) {
            giftyCashback.registerCashback(tokenId, balance, merchant);
        }
    }

    /**
     * @dev Resgata um voucher com privacidade ZK
     * @custom:doc "gift card nft.pdf" - Aplicação do protótipo: Erc721-zK para privacidade
     */
    function redeemVoucherWithPrivacy(
        uint256 tokenId,
        uint256[2] memory a,
        uint256[2][2] memory b,
        uint256[2] memory c,
        uint256[1] memory input,
        uint256 nullifier
    ) external onlyVoucherOwner(tokenId) {
        giftyZK.redeemWithProof(tokenId, input[0], msg.sender, a, b, c, input, nullifier);
    }

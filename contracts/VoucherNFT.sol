// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

/**
 * @title VoucherNFT
 * @dev Contrato para criaÃ§Ã£o e gerenciamento de Vouchers NFT com saldo
 * @notice Inspirado no VOUCHER DSA.pdf. O NFT possui saldo que pode ser resgatado.
 */
contract VoucherNFT is ERC721, ERC721URIStorage, Ownable {
    using Strings for uint256;

    // --- Estrutura do Voucher ---
    struct Voucher {
        string nomeTitular;       // "NOME DO TITULAR OU ..."
        string genero;            // "ALGO DO GENERO"
        uint256 valorFiat;        // Valor em moeda fiat (centavos)
        string moeda;             // Moeda fiat ("BRL", "WT", etc.)
        string descricao;         // "DESCRIPTION ..." ou "ALGUMA DESCRIPTION ..."
        string observacao;        // "OBSERVACAO ..." ou "DESCRICAO ..."
        uint256 validade;         // Timestamp de expiraÃ§Ã£o (0 para indefinido)
        bool resgatado;           // Status de resgate
        address comerciante;      // EndereÃ§o do comerciante que resgatou
        address contaSaldo;       // EndereÃ§o da conta que armazena o saldo do voucher
    }

    // Mapeia tokenId para Voucher
    mapping(uint256 => Voucher) public vouchers;

    // EndereÃ§o do stablecoin (USDC, BRLx, etc.)
    address public immutable stablecoin;

    // Contador para IDs Ãºnicos
    uint256 private _tokenIds;

    // --- Eventos ---
    event VoucherCriado(
        uint256 indexed tokenId,
        address indexed destinatario,
        string nomeTitular,
        uint256 valorFiat,
        string moeda,
        uint256 validade,
        address contaSaldo
    );
    event VoucherResgatado(
        uint256 indexed tokenId,
        address comerciante,
        uint256 valor,
        uint256 timestamp
    );
    event SaldoCarregado(uint256 indexed tokenId, uint256 amount);
    event ContaSaldoCriada(uint256 indexed tokenId, address conta);

    /**
     * @dev Construtor
     * @param _stablecoin EndereÃ§o do contrato do stablecoin (ex: USDC)
     */
    constructor(address _stablecoin) ERC721("VoucherNFT", "VCHR") ERC721URIStorage() Ownable(msg.sender) {
        require(_stablecoin != address(0), "Endereco do stablecoin invalido");
        stablecoin = _stablecoin;
    }

    /**
     * @dev NecessÃ¡rio para resolver conflito de heranÃ§a
     */
    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }

    /**
     * @dev NecessÃ¡rio para resolver conflito de heranÃ§a
     */
    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    /**
     * @dev Cria um novo Voucher NFT com saldo
     * @param destinatario EndereÃ§o do destinatÃ¡rio do voucher
     * @param nomeTitular Nome do titular ("NOME DO TITULAR OU ...")
     * @param genero GÃªnero ou categoria ("ALGO DO GENERO")
     * @param valorFiat Valor em moeda fiat (centavos)
     * @param moeda Moeda fiat ("BRL", "WT", etc.)
     * @param descricao DescriÃ§Ã£o do voucher ("DESCRIPTION ...")
     * @param observacao ObservaÃ§Ãµes ("OBSERVACAO ..." ou "DESCRICAO ...")
     * @param diasValidade Dias de validade ("VALID THRU"). 0 para indefinido.
     * @param initialBalance Saldo inicial em stablecoin a ser transferido para o voucher
     * @param uri URI do metadado NFT (opcional)
     */
    function criarVoucher(
        address destinatario,
        string memory nomeTitular,
        string memory genero,
        uint256 valorFiat,
        string memory moeda,
        string memory descricao,
        string memory observacao,
        uint256 diasValidade,
        uint256 initialBalance,
        string memory uri
    ) external onlyOwner returns (uint256) {
        require(destinatario != address(0), "Destinatario invalido");
        require(bytes(nomeTitular).length > 0, "Nome do titular obrigatorio");
        require(valorFiat > 0, "Valor fiat deve ser maior que zero");
        require(bytes(moeda).length > 0, "Moeda obrigatoria");

        _tokenIds++;
        uint256 tokenId = _tokenIds;

        // Calcular validade
        uint256 validade = 0;
        if (diasValidade > 0) {
            validade = block.timestamp + (diasValidade * 1 days);
        }

        // Criar uma conta "simulada" para armazenar o saldo
        // Em uma implementaÃ§Ã£o com ERC-6551, isso seria uma TBA real.
        address contaSaldo = address(uint160(uint256(keccak256(abi.encodePacked(
            address(this),
            tokenId,
            "VOUCHER_SALDO_ACCOUNT"
        )))));

        // Criar o Voucher
        vouchers[tokenId] = Voucher({
            nomeTitular: nomeTitular,
            genero: genero,
            valorFiat: valorFiat,
            moeda: moeda,
            descricao: descricao,
            observacao: observacao,
            validade: validade,
            resgatado: false,
            comerciante: address(0),
            contaSaldo: contaSaldo
        });

        // Cunhar o NFT
        _mint(destinatario, tokenId);
        if (bytes(uri).length > 0) {
            _setTokenURI(tokenId, uri);
        } else {
            _setTokenURI(tokenId, string(abi.encodePacked("https://voucher.example/", tokenId.toString())));
        }

        emit ContaSaldoCriada(tokenId, contaSaldo);
        emit VoucherCriado(tokenId, destinatario, nomeTitular, valorFiat, moeda, validade, contaSaldo);

        // Carregar saldo inicial se fornecido
        if (initialBalance > 0) {
            this.carregarSaldo(tokenId, initialBalance);
        }

        return tokenId;
    }

    /**
     * @dev Carrega saldo em um voucher existente
     * @param tokenId ID do voucher
     * @param amount Quantia de stablecoin a ser transferida
     */
    function carregarSaldo(uint256 tokenId, uint256 amount) public {
        require(_exists(tokenId), "Voucher nao existe");
        require(amount > 0, "Quantia deve ser maior que zero");

        address contaVoucher = vouchers[tokenId].contaSaldo;
        require(contaVoucher != address(0), "Conta do voucher nao criada");

        // Transferir stablecoin do `msg.sender` para a conta do voucher
        bool success = IERC20(stablecoin).transferFrom(msg.sender, contaVoucher, amount);
        require(success, "Falha na transferencia de saldo");

        emit SaldoCarregado(tokenId, amount);
    }

    /**
     * @dev RESGATA (CLAIM) o valor do voucher para um comerciante.
     *      Inspirado no conceito de "resgate" do VOUCHER DSA.pdf.
     * @param tokenId ID do voucher a ser resgatado
     * @param merchant EndereÃ§o do comerciante que receberÃ¡ o saldo
     */
    function resgatarVoucher(uint256 tokenId, address merchant) external {
        // --- ValidaÃ§Ãµes de SeguranÃ§a ---
        require(_exists(tokenId), "Voucher nao existe");
        // Apenas o proprietÃ¡rio do NFT pode autorizar o resgate
        require(ownerOf(tokenId) == msg.sender, "Voce nao e o dono deste voucher");
        require(!vouchers[tokenId].resgatado, "Voucher ja foi resgatado");
        require(merchant != address(0), "Endereco do comerciante invalido");

        // Verificar validade do voucher
        if (vouchers[tokenId].validade > 0) {
            require(block.timestamp <= vouchers[tokenId].validade, "Voucher expirado");
        }

        address contaVoucher = vouchers[tokenId].contaSaldo;
        require(contaVoucher != address(0), "Conta do voucher nao encontrada");

        // --- LÃ³gica de Resgate ---
        // 1. Marcar como resgatado *antes* da transferÃªncia
        vouchers[tokenId].resgatado = true;
        vouchers[tokenId].comerciante = merchant;

        // 2. Obter o saldo atual da conta do voucher
        uint256 saldo = IERC20(stablecoin).balanceOf(contaVoucher);
        require(saldo > 0, "Voucher sem saldo para resgate");

        // 3. Transferir todo o saldo da conta do voucher para o comerciante
        bool success = IERC20(stablecoin).transferFrom(contaVoucher, merchant, saldo);
        require(success, "Falha no resgate do voucher");

        // --- Registro do Evento ---
        emit VoucherResgatado(tokenId, merchant, saldo, block.timestamp);
    }

    /**
     * @dev ObtÃ©m o saldo atual do voucher
     * @param tokenId ID do voucher
     * @return Saldo em stablecoin
     */
    function obterSaldo(uint256 tokenId) public view returns (uint256) {
        require(_exists(tokenId), "Voucher nao existe");
        address conta = vouchers[tokenId].contaSaldo;
        require(conta != address(0), "Conta do voucher nao encontrada");
        return IERC20(stablecoin).balanceOf(conta);
    }

    /**
     * @dev Verifica se o voucher estÃ¡ expirado
     * @param tokenId ID do voucher
     * @return true se expirado, false caso contrÃ¡rio
     */
    function estaExpirado(uint256 tokenId) public view returns (bool) {
        require(_exists(tokenId), "Voucher nao existe");
        uint256 validade = vouchers[tokenId].validade;
        if (validade == 0) {
            return false; // Sem data de validade
        }
        return block.timestamp > validade;
    }

    /**
     * @dev Verifica se o voucher pode ser resgatado
     * @param tokenId ID do voucher
     * @return true se pode ser resgatado, false caso contrÃ¡rio
     */
    function podeSerResgatado(uint256 tokenId) public view returns (bool) {
        return (
            _exists(tokenId) &&
            !vouchers[tokenId].resgatado &&
            !estaExpirado(tokenId) &&
            obterSaldo(tokenId) > 0
        );
    }

    /**
     * @dev ObtÃ©m todas as informaÃ§Ãµes de um voucher
     * @param tokenId ID do voucher
     */
    function obterInformacoesVoucher(uint256 tokenId) external view returns (Voucher memory) {
        require(_exists(tokenId), "Voucher nao existe");
        return vouchers[tokenId];
    }

    /**
     * @dev Verifica se um token existe (corrigido para evitar "try-catch" interno)
     */
    function _exists(uint256 tokenId) internal view returns (bool) {
        // Tenta acessar o owner. Se nÃ£o existir, vai reverter.
        // Para verificar sem reverter, podemos usar ownerOf diretamente onde for chamado.
        // Ou usar uma abordagem mais explÃ­cita:
        try this.ownerOfExternalView(tokenId) returns (address) {
            return true;
        } catch {
            return false;
        }
    }

    /**
     * @dev FunÃ§Ã£o auxiliar para verificar existÃªncia (para uso com try-catch)
     */
    function ownerOfExternalView(uint256 tokenId) external view returns (address) {
        return ownerOf(tokenId);
    }
}

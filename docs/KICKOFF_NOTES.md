está com bug

Olá! Vou ajudar você a identificar os problemas no seu contrato GiftyCard. O contrato parece ter alguns problemas de implementação que precisam ser corrigidos para funcionar adequadamente com o padrão ERC721 e suas extensões.

Primeiro, vamos visualizar a estrutura atual do seu contrato e como ela deveria ser:

```mermaid
classDiagram
    class ERC721 {
        <<contract>>
        +constructor(string _name, string _symbol)
        +supportsInterface(bytes4 interfaceId)
        +tokenURI(uint256 tokenId)
    }
    
    class ERC721URIStorage {
        <<contract>>
        +constructor()
        +tokenURI(uint256 tokenId)
        +_burn(uint256 tokenId)
    }
    
    class Ownable {
        <<contract>>
        +onlyOwner modifier
    }
    
    class GiftyCard {
        +constructor(address _registry, address _implementation, address _stablecoin)
        +createGiftCard(address to, uint256 initialBalance, string uri)
        +redeem(uint256 tokenId, uint256 amount, address merchant)
        +gerarTroco(uint256 tokenId, uint256 valor)
        +getBalance(uint256 tokenId)
        +isExpired(uint256 tokenId)
        +getCardInfo(uint256 tokenId)
        +getCurrentTokenId()
    }

    ERC721 <|-- GiftyCard
    ERC721URIStorage <|-- GiftyCard
    Ownable <|-- GiftyCard
```

No diagrama acima, podemos ver como seu contrato GiftyCard está herdando simultaneamente de ERC721, ERC721URIStorage e Ownable. A linha tracejada com a seta indica herança, onde GiftyCard é um contrato filho que herda funcionalidades dos contratos pai. Este padrão de herança múltipla pode causar conflitos quando diferentes contratos pais implementam métodos com nomes idênticos, especialmente para `supportsInterface` e `tokenURI`.

Vamos ver como deveria ser a estrutura corrigida:

```mermaid
classDiagram
    class ERC721 {
        <<contract>>
        +constructor(string _name, string _symbol)
        +supportsInterface(bytes4 interfaceId)
        +tokenURI(uint256 tokenId)
        +_burn(uint256 tokenId)
    }
    
    class ERC721URIStorage {
        <<contract>>
        +constructor()
        +tokenURI(uint256 tokenId)
        +_burn(uint256 tokenId)
    }
    
    class Ownable {
        <<contract>>
        +onlyOwner modifier
    }
    
    class GiftyCard {
        +constructor(address _registry, address _implementation, address _stablecoin)
        +createGiftCard(address to, uint256 initialBalance, string uri)
        +redeem(uint256 tokenId, uint256 amount, address merchant)
        +gerarTroco(uint256 tokenId, uint256 valor)
        +getBalance(uint256 tokenId)
        +isExpired(uint256 tokenId)
        +getCardInfo(uint256 tokenId)
        +getCurrentTokenId()
    }

    ERC721 <|-- GiftyCard
    ERC721URIStorage <|-- GiftyCard
    Ownable <|-- GiftyCard
```

Para resolver estes conflitos de herança, precisamos reorganizar a estrutura do contrato para seguir uma ordem específica que evita sobrescritas indesejadas. Veja a estrutura corrigida:

```mermaid
classDiagram
    class ERC721 {
        <<contract>>
        +constructor(string _name, string _symbol)
        +supportsInterface(bytes4 interfaceId)
        +tokenURI(uint256 tokenId)
        +_burn(uint256 tokenId)
    }
    
    class ERC721URIStorage {
        <<contract>>
        +constructor()
        +tokenURI(uint256 tokenId)
        +_burn(uint256 tokenId)
    }
    
    class Ownable {
        <<contract>>
        +onlyOwner modifier
    }
    
    class GiftyCard {
        +constructor(address _registry, address _implementation, address _stablecoin)
        +createGiftCard(address to, uint256 initialBalance, string uri)
        +redeem(uint256 tokenId, uint256 amount, address merchant)
        +gerarTroco(uint256 tokenId, uint256 valor)
        +getBalance(uint256 tokenId)
        +isExpired(uint256 tokenId)
        +getCardInfo(uint256 tokenId)
        +getCurrentTokenId()
    }

    ERC721 <|-- GiftyCard
    ERC721URIStorage <|-- GiftyCard
    Ownable <|-- GiftyCard
```

Aqui estão as principais correções necessárias no seu contrato:

Ordem Correta da Herança```solidity
contract GiftyCard is ERC721URIStorage, ERC721, Ownable {
    // ... resto do código ...
}
```

Esta ordem é crucial porque:

- ERC721URIStorage deve vir primeiro para garantir que seus modificadores sejam executados corretamente
- ERC721 em segundo lugar para fornecer a lógica base do NFT
- Ownable por último para adicionar a funcionalidade de acesso restrito

Correção dos Overrides```solidity
function supportsInterface(bytes4 interfaceId)
public
view
override(ERC721, ERC721URIStorage)
returns (bool)
{
    return super.supportsInterface(interfaceId);
}

function tokenURI(uint256 tokenId)
public
view
override(ERC721, ERC721URIStorage)
returns (string memory)
{
    return super.tokenURI(tokenId);
}

function _burn(uint256 tokenId)
internal
override(ERC721, ERC721URIStorage)
{
    super._burn(tokenId);
}
```

Estas funções precisam ser declaradas com os overrides corretos para resolver os conflitos de herança.

Inicialização Correta no Construtor```solidity
constructor(
    address _registry,
    address _implementation,
    address _stablecoin
) ERC721("GiftyCard", "GFC") ERC721URIStorage() Ownable(msg.sender) {
    require(_registry != address(0), "Registry cannot be zero address");
    require(_implementation != address(0), "Implementation cannot be zero address");
    require(_stablecoin != address(0), "Stablecoin cannot be zero address");
    registry = _registry;
    implementation = _implementation;
    stablecoin = _stablecoin;
}
```

A ordem dos construtores deve seguir a mesma ordem da herança para garantir inicialização correta.

Correção na Função gerarTroco```solidity
function gerarTroco(
    uint256 tokenId,
    uint256 valor
) external onlyOwner returns (uint256) {
    require(_exists(tokenId), "Token does not exist");
    require(valor > 0, "Valor must be > 0");
    require(!cards[tokenId].redeemed, "Card already redeemed");
    require(block.timestamp <= cards[tokenId].expiresAt, "Card expired");
    
    address tba = tokenBoundAccounts[tokenId];
    require(tba != address(0), "TBA not created");
    
    uint256 balance = IERC20(stablecoin).balanceOf(tba);
    require(balance >= valor, "Insufficient balance");
    
    // Atualiza o saldo do Gift Card original
    cards[tokenId].balance -= valor;
    
    _tokenIds.increment();
    uint256 novoTokenId = _tokenIds.current();
    
    // Calcula validade (mesma do original)
    uint256 expiresAt = cards[tokenId].expiresAt;
    
    // Cria uma conta simulada para o novo gift card
    address novaTba = address(uint160(uint256(keccak256(
        abi.encodePacked(address(this), novoTokenId, block.timestamp)
    ))));
    
    // Cria o NFT do troco
    _mint(msg.sender, novoTokenId);
    _setTokenURI(novoTokenId, string(abi.encodePacked("
```

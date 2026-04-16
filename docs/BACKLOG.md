# Backlog Do Produto Priorizado

## 🔥 Alta Prioridade (Sprint Atual)
1. **Refatorar Herança do Contrato Principal (`GiftyCard.sol`)**
   - **Descrição:** Resolver conflitos de herança Múltipla entre `ERC721`, `ERC721URIStorage` e `Ownable`.
   - **Esforço:** 5 SP
2. **Sistema de Garantia e Lastro (`contract-garantia`)**
   - **Descrição:** Integrar o MVP do código do contrato de garantia (que estava no root e foi migrado) junto à stack do Hardhat.
   - **Esforço:** 8 SP
3. **Organização da Base de Código (Concluído 🎉)**
   - **Descrição:** Reorganizar a raiz bagunçada de `*.sol` e `*.json` gerada acidentalmente pelo deploy ou ferramentas locais.

## 🌕 Média Prioridade
4. **Implementação Completa do `GiftyCashback.sol`**
   - **Descrição:** Concluir as emissões de Rewards e o vinculo do Cashback ao Token Bound Account (TBA) do usuário que comprou o vale-presente.
   - **Esforço:** 5 SP
5. **Desenvolvimento do Painel React (Merchant Panel)**
   - **Descrição:** Continuar o desenvolvimento de `GarantiaConsulta.tsx` permitindo ao usuário consultar via Ethers.js suas transações de gift card resgatadas vs. saldos disponíveis.
   - **Esforço:** 13 SP
6. **Smart Contract Testing Suite**
   - **Descrição:** Criar a suíte inicial em `tests/` com Chai e Mocha que assegure funcionamento de resgates de NFT e falhas por "Card expired".

## 🔵 Baixa Prioridade (Icebox)
7. **Modificadores do ZK (`GiftyZK.sol`)**
   - **Descrição:** Mapear arquitetura de Circom e os Verificadores solidity.
8. **Plataforma de Trading Secundária (`TradingPlatform.sol`)**
   - **Descrição:** Terminar a mecânica de fee e bid/ask (Auction) do marketplace secundário.

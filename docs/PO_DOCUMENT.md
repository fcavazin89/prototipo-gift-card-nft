
n# Product Owner Document - GIFTY

## 1. Visão Geral do Backlog

Este documento define os componentes do produto desconstruídos em Áreas/Épicos, acompanhados de User Stories que visam estruturar as Sprints e o Roadmap de desenvolvimento da plataforma Gifty.

## 2. Épicos de Desenvolvimento

### Épico 1: Contratos Inteligentes Core e Integração Blockchain
- **Escopo:** Infraestrutura on-chain do projeto (NFTs, TBA Registry e gestão de Stablecoins).
- **Features:**
  - Emissão, transferência e destruição (burn) de Vales Presente.
  - Associação de cartões a Token-Bound Accounts via ERC-6551 Registry.
  - Mecanismos de Troco/Resgate fracionário sem perda contábil.

### Épico 2: Módulos Financeiros (DeFi & Incentivos)
- **Escopo:** Agregar valor financeiro aos saldos adormecidos dos Gift Cards.
- **Features:** 
  - **Módulo GiftyDeFi:** Staking e alocação de liquidez.
  - **Módulo GiftyCashback:** Liberação de recompensas após uso.

### Épico 3: Privacidade ZK e Segurança
- **Escopo:** Validação das interações sem expor saldos abertos on-chain publicamente para as Lojas ou Usuários maliciosos.
- **Features:** 
  - **GiftyZK:** Integração de proofs para gastar saldos sem revelar identificadores do portador.

### Épico 4: Plataforma Frontend / Backend Web2.5
- **Escopo:** APIs robustas B2B e App B2C que oculta a complexidade cripto.
- **Features:** 
  - Onboarding sem custódia complexa.
  - Subsídios de Gás e painel de acompanhamento B2B de emissões.

---

## 3. User Stories Priorizadas (Fase MVP)

### US01: Emissão Primária de Gift Card Tokenizado
**Como** emersor / comércio B2B
**Eu quero** instanciar um Gift Card via API ou Painel e financiá-lo com saldo inicial em Stablecoin
**Para que** o meu cliente saia com o NFT pronto para resgate na minha rede de lojas.
- **Critérios de Aceite:**
  - O contrato GiftyCard.sol realiza um _mint_.
  - A *Token Bound Account* pertinente àquele Token ID é provisionada via ERC6551Registry.
  - A transferência do saldo (ex: USDC) para a TBA deve estar espelhada de forma consistente.

### US02: Resgate Seguro e "Troco"
**Como** cliente B2C (portador do Gift Card)
**Eu quero** usar apenas uma fração do meu saldo no estabelecimento
**Para que** o restante persista no meu cartão sem sofrer expropriação (breakage).
- **Critérios de Aceite:**
  - O contrato tem uma rotina de `gerarTroco()` correta (abate do saldo NFT principal e pode instanciar outro cartão subsidiário/nova aba TBA se necessário).
  - Controle de validação contra bloqueio, data de expiração e duplicidade garantidos em código (modifiers corretos no solidity).

### US03: Onboarding Simplificado (Walletless)
**Como** usuário B2C sem carteira de criptomoedas
**Eu quero** receber meu valioso Gift Card no meu e-mail e abri-lo num App Web amigável
**Para que** eu seja recompensado sem necessitar entender de Metamask ou pagar "Gás" em Ethereum/Polygon.
- **Critérios de Aceite:**
  - UX deve patrocinar a transação através de Gas Relayers.
  - Custódia simplificada atrelada à autenticação do usuário.

---

## 4. Roadmap de Release

- **Fase 1 (Alpha On-chain - Atual):** Auditabilidade em Testnet dos Core Contracts (GiftyCard, ERC6551Account, Registry). Ajuste de lógica de herança e validação de "Troco".
- **Fase 2 (Beta Integration):** Middleware (Node.js/API) rodando e comunicando com Smart Contracts. Criação de chaves abstraídas. Teste B2B focado em 1 loja simulada.
- **Fase 3 (Expansão Web3):** Ligar aos módulos de DeFi, Cashback e Privacidade (ZK Proofs). Lançamento B2C.

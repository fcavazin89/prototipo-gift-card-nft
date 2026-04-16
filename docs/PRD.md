# Product Requirements Document (PRD): GiftyCard Ecosystem

## 1. Visão do Produto
O GiftyCard Ecosystem é uma plataforma Web3 voltada para a criação, gerenciamento e negociação de Gift Cards na blockchain, garantindo transparência, integridade do lastro em Stablecoins e proporcionando integrações com protocolos de Finanças Descentralizadas (DeFi) e Zero-Knowledge (ZK) proofs para privacidade.

## 2. Objetivos
- Fornecer infraestrutura segura e descentralizada para emissões de vales-presente.
- Assegurar o lastro das transações com o "contrato de garantia".
- Fornecer incentivos via "GiftyCashback".
- Escalar os benefícios financeiros através do módulo "GiftyDeFi", permitindo ao portador do Gift Card alocar o saldo em pools de liquidez ou yields.

## 3. Público-Alvo
- **Comerciantes e Lojistas**: Que desejam emitir vales-presente sem dependência de plataformas opacas e de altas taxas bancárias.
- **Usuários Finais**: Que querem presentear e deter o controle e a privacidade de seus gastos e eventuais cashbacks ou rendimentos (DeFi).
- **Traders Web3**: Que buscam comprar/vender (trocar) gift cards no mercado secundário (TradingPlatform) com descontos ou oportunidades de arbitragem.

## 4. Escopo do MVP (Fase Atual)
1. **Contratos Base**: Emissão e controle via `GiftyCard.sol` e `VoucherNFT.sol`.
2. **Sistema de Garantia e Lastro**: Controle e visualização das transações garantidas.
3. **Cashback e Extensões**: Utilização primária de `GiftyCashback.sol` vinculados à ERC6551 (Token-Bound Accounts - TBAs).

## 5. Requisitos Funcionais
| ID | Requisito | Descrição |
| --- | --- | --- |
| RF01 | Emissão de Gift Cards | A plataforma deve permitir a mintagem de NFTs representando Gift Cards. |
| RF02 | Sistema de Troco | O contrato deve permitir compras fracionadas e criar "trocos" em novos Gift Cards de valor correspondente à sobra. |
| RF03 | Token-Bound Accounts (ERC-6551) | Todo Gift Card emitido deve possuir e controlar sua própria wallet recebendo e enviando Stablecoins. |
| RF04 | Lastro de Comerciantes | O lojista precisa depositar um lastro antes de vender Gift Cards, comprovável on-chain. |

## 6. Requisitos Não Funcionais
- **Segurança**: Prevenção total contra Reentrancy nos modulos ERC6551 e saques e re-verificações para trocos.
- **Auditabilidade**: Todos os saldos e transações de lastro devem ser transparentes para qualquer usuário usando a GarantiaService (React/TypeScript).

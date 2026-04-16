
# Product Management Document - Gifty

## 1. Visão Do Produto

Tornar-se a principal e mais inovadora solução de emissão e gerenciamento de Gift Cards do Brasil utilizando tecnologias Web3. O objetivo do GIFTY é democratizar a eficiência, reduzindo custos operacionais para emissores e maximizando a segurança e aproveitamento de saldos ("breakage") para os consumidores através da combinação de NFTs e Token-Bound Accounts (TBAs).

## 2. O Problema Identificado

O mercado tradicional de vales-presente apresenta ineficiências severas tanto para lojistas quanto para consumidores:

- **Altos Custos (B2B):** A emissão centralizada impõe taxas de US$ 4 a US$ 7 por cartão, reduzindo a margem do parceiro.
- **Alto "Breakage" (B2C):** Consumidores enfrentam políticas de não-fracionamento do cartão. Muitos saldos acabam aspirando sem serem utilizados, perdendo o valor intrínseco.
- **Fraude e Perda de Liquidez:** Dificuldade para liquidar os valores instantaneamente para comerciantes envolvidos, além da possibilidade de falsificações.

## 3. A Solução (Plataforma GIFTY)

GIFTY é uma infraestrutura tokenizada (B2B2C):

- **Fundação Tecnológica:** Usa o padrão **ERC-6551 (TBA)**. Cada Gift Card é emitido como um NFT único (ERC-721), mas funciona também como sua própria carteira inteligente, capaz de reter ativos líquidos (Stablecoins) em sua garantia.
- **Zero Breakage:** A capacidade do cartão carregar nativamente qualquer saldo e emitir "troco" elimina a perda de saldos.
- **Redução de Custo de Emissão:** Utilizando Layer-2s (Redes blockchain secundárias), a emissão despenca para frações de centavos de dólar.
- **Liquidação Real-time:** As transferências são fechadas em Stablecoins com liquidação programável imediata no resgate.

## 4. Mercado e Público-Alvo

- **Emissores / B2B:** E-commerces, redes varejistas, marketplaces corporativos e empresas que dão benefícios esporádicos aos funcionários.
- **Beneficiários / B2C:** O consumidor final das marcas acima, acostumado às interfaces Web2 e querendo comodidade (compras, pagamentos parcelados, fracionamento de cartão sem taxas).

## 5. Proposta de Valor

- **Segurança Privada:** Através de *Zero-Knowledge Proofs (ZK)*, o gasto ocorre com privacidade e prevenção de duplos-gastos.
- **Embarque Suave (Onboarding):** Mecanismos sem carteira cripto obrigatória na porta de entrada (Account Abstraction) para garantir a adoção em massa pelos clientes tradicionais.
- **DeFi embutido:** Além do meio de pagamento, fundos em repouso nos cartões podem participar de pools de rendimento e cashback on-chain, engajando ainda mais o usuário.

## 6. Métricas de Sucesso (KPIs)

- **Volume Total Bloqueado (TVL):** Total de saldos nas TBAs injetados via DREX/USDC.
- **Custo Médio de Emissão:** Manter consistente abaixo da faixa dos tradicionais concorrentes (< 0,5% do valor de face).
- **Taxa de Utilização de Troco:** Proporção de "segundos usos" do saldo restante em frente à mortalidade usual dos cartões tradicionais.
- **Adoção Parceira:** Volume de lojas/redes credenciadas e APIs de emissão instanciadas por mês.

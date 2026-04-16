# 🦊 Configuração da MetaMask para GiftyCard

## ✅ Serviços Rodando

| Serviço | URL | Status |
|---------|-----|--------|
| **Blockchain Local (Anvil)** | http://127.0.0.1:8545 | ✅ RODANDO |
| **Frontend React** | http://localhost:3000 | ✅ RODANDO |

---

## 🔧 Passo 1: Adicionar Rede Local na MetaMask

1. Abra a extensão da **MetaMask** no seu navegador
2. Clique no seletor de redes (topo)
3. Clique em **"Adicionar rede"** ou **"Add network"**
4. Clique em **"Adicionar uma rede manualmente"**
5. Preencha os seguintes dados:

| Campo | Valor |
|-------|-------|
| **Nome da Rede** | `Hardhat Local` |
| **Novo URL do RPC** | `http://127.0.0.1:8545` |
| **ID da Cadeia** | `31337` |
| **Símbolo do Moeda** | `ETH` |
| **URL do Explorador de Blocos** | (deixe vazio) |

6. Clique em **"Salvar"**

---

## 💰 Passo 2: Importar Contas de Teste

A blockchain local vem com contas pré-carregadas com ETH fictício.

### Contas Disponíveis (Anvil):

**Conta 1 (Recomendada):**
- **Endereço:** `0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266`
- **Chave Privada:** `0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80`
- **Saldo:** 10,000 ETH

**Conta 2:**
- **Endereço:** `0x70997970C51812dc3A010C7d01b50e0d17dc79C8`
- **Chave Privada:** `0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d`
- **Saldo:** 10,000 ETH

**Conta 3:**
- **Endereço:** `0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC`
- **Chave Privada:** `0x5de4111afa1a4b94908f83103eb1f1706367c2e68ca870fc3fb9a804cdab365a`
- **Saldo:** 10,000 ETH

### Como Importar:

1. Na MetaMask, clique no **ícone da conta** (topo direito)
2. Clique em **"Importar conta"**
3. Cole a **Chave Privada** de uma das contas acima
4. Clique em **"Importar"**
5. Você verá **10,000 ETH** na sua conta! 🎉

---

## 🎁 Passo 3: Acessar o Frontend

1. Abra o navegador
2. Acesse: **http://localhost:3000**
3. Clique em **"Connect Wallet"**
4. A MetaMask irá pedir permissão - clique em **"Conectar"**
5. Pronto! Você está conectado à aplicação GiftyCard!

---

## 🚀 Passo 4: Interagir com os Contratos

Agora você pode:

### ✅ Funcionalidades Disponíveis:

1. **Ver Preço ETH/USD** 
   - Monitoramento de preço em tempo real via Chainlink
   
2. **Criar Gift Card**
   - Preencha o endereço do destinatário
   - Defina o valor em ETH
   - Adicione uma mensagem pessoal
   - Clique em "Create Gift Card"

3. **Resgatar Gift Card**
   - Insira o ID ou código do card
   - Clique em "Redeem Now"

4. **Ver Histórico**
   - Visualize todas as suas transações

---

## 🔍 Passo 5: Deploy dos Contratos (Opcional)

Os contratos precisam ser compilados e deployados para interação completa.

### Verificar se os contratos estão deployados:

Os contratos serão deployados automatic quando você rodar:

```bash
npx hardhat run scripts/deploy.js --network localhost
```

### Endereços dos Contratos (após deploy):

Salve estes endereços após o deploy:

```
GIFTY_CARD_ADDRESS=0x...
VOUCHER_NFT_ADDRESS=0x...
TRADING_PLATFORM_ADDRESS=0x...
```

---

## ⚠️ Solução de Problemas

### MetaMask não conecta?
- Verifique se a rede "Hardhat Local" está selecionada
- Confirme que o Anvil está rodando na porta 8545
- Tente recarregar a página (F5)

### Sem saldo na conta?
- Verifique se importou a conta correta
- Confirme o ID da cadeia: **31337**
- Tente importar outra conta da lista acima

### Frontend não carrega?
- Acesse diretamente: http://localhost:3000
- Verifique o console do navegador para erros (F12)
- Reinstale dependências: `cd frontend && npm install`

### Transações falham?
- Verifique se tem ETH suficiente
- Confirme que está na rede correta
- Verifique o console para detalhes do erro

---

## 📝 Notas Importantes

⚠️ **Esta é uma blockchain LOCAL e privada**
- As transações NÃO vão para a rede Ethereum real
- O ETH é **fictício** e só existe localmente
- Perfeito para testes e desenvolvimento
- Nenhum custo real de gás

🔒 **Segurança**
- Nunca use chaves privadas de teste em produção
- Esta configuração é apenas para desenvolvimento local

---

## 🎯 Próximos Passos

1. ✅ Testar criação de Gift Cards
2. ✅ Testar resgate de Gift Cards
3. ✅ Monitorar preços Chainlink
4. ✅ Explorar funcionalidades NFT
5. ✅ Testar plataforma de trading

---

**Divirta-se testando! 🎉**

Para qualquer dúvida, consulte o arquivo `SETUP_GUIDE.md` ou `INSTALLATION_COMPLETE.md`

# 🏪 ARQUITETURA DO COMERCIANTE - PROTOCOLO UNIVERSAL GIFTYCARD

## 📋 VISÃO GERAL DO PROTOCOLO

### 🎯 Objetivo
Transformar GiftyCard em um **protocolo descentralizado universal** para emissão, gestão e resgate de:
- 🎁 **Gift Cards** (Presente genérico)
- 🎫 **Vouchers Digitais** (Descontos, promoções, cashback)
- 🍔 **Cartão Alimentação** (Refeição, supermercado, restaurantes)
- 🏥 **Cartão de Benefícios Governamentais** (Bolsa família, auxílios)
- 💼 **Cartão de Benefícios Corporativos** (Vale transporte, vale refeição)
- 🎓 **Vouchers Educacionais** (Cursos, bolsas de estudo)
- 🏋️ **Vouchers de Bem-Estar** (Academia, saúde, terapia)

---

## 🏗️ ARQUITETURA EM CAMADAS DO PROTOCOLO

```mermaid
graph TB
    subgraph "CAMADA 1: GOVERNANÇA DO PROTOCOLO"
        A1[DAO Governance<br/>Token Holders Vote]
        A2[Treasury Management<br/>Protocol Revenue]
        A3[Fee Configuration<br/>Dynamic Pricing]
        A4[Upgrade Mechanism<br/>Timelock + Multi-sig]
        
        style A1 fill:#667eea,color:#fff
        style A2 fill:#667eea,color:#fff
        style A3 fill:#667eea,color:#fff
        style A4 fill:#667eea,color:#fff
    end
    
    subgraph "CAMADA 2: CONTRATOS BASE (Core Protocol)"
        B1[CardFactory.sol<br/>Create Card Types]
        B2[CardRegistry.sol<br/>Global Registry]
        B3[Router.sol<br/>Cross-card Routing]
        B4[Settlement.sol<br/>Fund Settlement]
        
        style B1 fill:#764ba2,color:#fff
        style B2 fill:#764ba2,color:#fff
        style B3 fill:#764ba2,color:#fff
        style B4 fill:#764ba2,color:#fff
    end
    
    subgraph "CAMADA 3: TIPOS DE CARTÕES (Implementações)"
        C1[GiftCard.sol<br/>Presente Genérico]
        C2[VoucherCard.sol<br/>Descontos/Promoções]
        C3[MealCard.sol<br/>Alimentação/VR]
        C4[BenefitCard.sol<br/>Gov/Corporativo]
        C5[EduCard.sol<br/>Educacional]
        C6[WellnessCard.sol<br/>Saúde/Bem-estar]
        
        style C1 fill:#f093fb,color:#fff
        style C2 fill:#f093fb,color:#fff
        style C3 fill:#f093fb,color:#fff
        style C4 fill:#f093fb,color:#fff
        style C5 fill:#f093fb,color:#fff
        style C6 fill:#f093fb,color:#fff
    end
    
    subgraph "CAMADA 4: COMERCIANTES (Merchant Layer)"
        D1[MerchantRegistry.sol<br/>Cadastro de Lojistas]
        D2[MerchantPOS.sol<br/>Point of Sale]
        D3[PaymentGateway.sol<br/>Processador Pagamentos]
        D4[SplitPayment.sol<br/>Divisão de Pagamentos]
        D5[Commission.sol<br/>Taxas e Comissões]
        
        style D1 fill:#4facfe,color:#fff
        style D2 fill:#4facfe,color:#fff
        style D3 fill:#4facfe,color:#fff
        style D4 fill:#4facfe,color:#fff
        style D5 fill:#4facfe,color:#fff
    end
    
    subgraph "CAMADA 5: INTEGRAÇÕES EXTERNAS"
        E1[Fiat On-Ramp<br/>Stablecoin Bridge]
        E2[Bank API<br/>Open Banking]
        E3[Gov Systems<br/>Benefícios Gov]
        E4[Corporate ERP<br/>SAP/Totvs]
        E5[Payment Networks<br/>Visa/Mastercard]
        
        style E1 fill:#43e97b,color:#333
        style E2 fill:#43e97b,color:#333
        style E3 fill:#43e97b,color:#333
        style E4 fill:#43e97b,color:#333
        style E5 fill:#43e97b,color:#333
    end
    
    A1 --> B1
    A2 --> B2
    A3 --> B3
    A4 --> B4
    
    B1 --> C1
    B1 --> C2
    B1 --> C3
    B1 --> C4
    B1 --> C5
    B1 --> C6
    
    C1 --> D1
    C2 --> D1
    C3 --> D1
    C4 --> D1
    
    D1 --> D2
    D2 --> D3
    D3 --> D4
    D4 --> D5
    
    D5 --> E1
    D5 --> E2
    D5 --> E3
    D5 --> E4
    D5 --> E5
```

---

## 📊 FLUXO DE EMISÃO DE CARTÕES POR TIPO

```mermaid
graph LR
    subgraph "EMISSORES"
        A[Usuário Final<br/>Presentes]
        B[Empresa<br/>Benefícios]
        C[Governo<br/>Programas Sociais]
        D[Marca<br/>Promoções]
    end
    
    subgraph "TIPO DE CARTÃO"
        A1[🎁 Gift Card<br/>Presente Flexível]
        B1[🍔 Meal Card<br/>Alimentação]
        C1[🏥 Benefit Card<br/>Gov Benefício]
        D1[🎫 Voucher Card<br/>Desconto Específico]
    end
    
    subgraph "REGRAS DE USO"
        A2[Uso Livre<br/>Qualquer Comércio]
        B2[Uso Restrito<br/>Apenas Alimentação]
        C2[Uso Restrito<br/>Saúde/Educação]
        D2[Uso Restrito<br/>Marca Específica]
    end
    
    subgraph "COMÉRCIOS ACEITOS"
        A3[Todos os<br/>Comerciantes]
        B3[Restaurantes<br/>Mercados]
        C3[Farmácias<br/>Hospitais]
        D3[Lojas da<br/>Marca]
    end
    
    A --> A1
    B --> B1
    C --> C1
    D --> D1
    
    A1 --> A2
    B1 --> B2
    C1 --> C2
    D1 --> D2
    
    A2 --> A3
    B2 --> B3
    C2 --> C3
    D2 --> D3
    
    style A fill:#667eea,color:#fff
    style B fill:#764ba2,color:#fff
    style C fill:#f093fb,color:#fff
    style D fill:#4facfe,color:#fff
    
    style A1 fill:#ffd700,color:#333
    style B1 fill:#ff6b6b,color:#fff
    style C1 fill:#43e97b,color:#333
    style D1 fill:#4facfe,color:#fff
    
    style A2 fill:#96c93d,color:#333
    style B2 fill:#ff9a44,color:#333
    style C2 fill:#34e89e,color:#333
    style D2 fill:#4facfe,color:#fff
    
    style A3 fill:#00f2fe,color:#333
    style B3 fill:#f093fb,color:#fff
    style C3 fill:#43e97b,color:#333
    style D3 fill:#f5576c,color:#fff
```

---

## 🏪 FLUXO DE CADASTRO DE COMERCIANTE

```mermaid
sequenceDiagram
    participant M as Comerciante
    participant F as Frontend
    participant MR as MerchantRegistry.sol
    participant V as Verifier.sol
    participant B as Blockchain
    participant P as PaymentProcessor
    
    M->>F: Acessa Portal do Comerciante
    F->>M: Solicita Dados da Empresa
    M->>F: Envia Documentos<br/>(CNPJ, Licenças)
    
    F->>MR: requestRegistration(data)
    MR->>V: verifyMerchant(data)
    
    alt Verificação Automática (AI)
        V->>V: Analisa documentos<br/>com Machine Learning
        V->>MR: verificationResult(true)
        MR->>B: emit MerchantRegistered
        MR->>F: merchantId
        F->>M: ✅ Cadastro Aprovado!
    else Verificação Manual Necessária
        V->>MR: verificationResult(false)
        MR->>M: 📋 Revisão Manual (24-48h)
        M->>M: Aguarda Aprovação
    end
    
    M->>F: Recebe Terminal POS
    F->>P: Configura Payment Gateway
    P->>M: Terminal Pronto para Uso
```

**Explicação Detalhada:**

### **Fase 1: Cadastro**

**Dados Necessários:**
```json
{
  "businessInfo": {
    "cnpj": "12.345.678/0001-90",
    "businessName": "Restaurante Sabor LTDA",
    "tradeName": "Sabor Caseiro",
    "category": "restaurant",
    "subcategory": "brazilian_food",
    "address": {
      "street": "Rua das Flores, 123",
      "city": "São Paulo",
      "state": "SP",
      "zipCode": "01001-000"
    }
  },
  "bankAccount": {
    "bank": "341",
    "agency": "1234",
    "account": "56789-0"
  },
  "walletAddress": "0x1234567890abcdef1234567890abcdef12345678",
  "acceptedCards": ["giftcard", "meal", "voucher"],
  "commissionRate": 0.025
}
```

### **Fase 2: Verificação**

**Verificação Automática (AI):**
- ✅ Valida CNPJ na Receita Federal
- ✅ Verifica licenças municipais
- ✅ Confirma endereço
- ✅ Análise de risco (ML)
- ✅ Score de crédito

**Verificação Manual (se necessário):**
- 📋 Documentos enviados para equipe
- ⏰ SLA: 24-48 horas úteis
- ✅ Aprovado → Recebe terminal POS
- ❌ Reprovado → Motivo e recursos

### **Fase 3: Ativação**

**Recebe:**
- 🏪 **Merchant ID** na blockchain
- 💳 **Terminal POS** físico ou virtual
- 📱 **App Mobile** para gestão
- 🎓 **Treinamento** de uso

---

## 💰 FLUXO DE PAGAMENTO NO COMÉRCIO

```mermaid
sequenceDiagram
    participant C as Cliente
    participant POS as Terminal POS
    participant PG as PaymentGateway.sol
    participant CC as Card Contract
    participant M as Comerciante
    participant S as SplitPayment.sol
    participant T as Treasury
    
    C->>POS: Apresenta Cartão<br/>(QR Code ou NFC)
    POS->>PG: scanCard(cardData, amount)
    PG->>CC: verifyBalance(cardId)
    CC->>PG: balanceConfirmed
    
    PG->>CC: checkMerchantAllowed(merchantId)
    CC->>PG: ✅ Merchant Allowed
    
    PG->>CC: processPayment(cardId, amount)
    CC->>PG: paymentSuccess(txHash)
    
    PG->>S: splitPayment(amount)
    S->>T: protocolFee(0.5%)
    S->>CC: cashback(2%)
    S->>M: merchantPayment(97.5%)
    
    M->>C: Recibo de Pagamento
    POS->>C: ✅ Pagamento Aprovado!
```

**Explicação Detalhada:**

### **1. Iniciação do Pagamento**

**Cliente apresenta cartão:**
- 📱 QR Code no celular
- 💳 NFC (aproximação)
- 🔢 Digitação manual do código

**Terminal POS captura:**
```javascript
{
  "cardId": "GC1234567890",
  "amount": 85.50,
  "merchantId": "MERCH_001",
  "timestamp": "2026-04-09T15:30:00Z",
  "location": "Loja São Paulo - SP"
}
```

### **2. Verificação na Blockchain**

**Contrato verifica:**
- ✅ Saldo suficiente
- ✅ Cartão ativo
- ✅ Não expirado
- ✅ Merchant permitido
- ✅ Categoria compatível (se restrito)

### **3. Processamento do Pagamento**

**Split Automático:**
```
Valor da Compra: R$ 85.50

Distribuição:
├─ Comerciante:    R$ 83.36 (97.5%)
├─ Protocolo Fee:  R$ 0.43  (0.5%)
└─ Cashback:       R$ 1.71  (2.0%)
```

**Transações na Blockchain:**
1. Débito no cartão do cliente
2. Crédito na carteira do comerciante
3. Crédito na tesouraria do protocolo
4. Crédito de cashback (se aplicável)

### **4. Confirmação**

**Cliente recebe:**
- ✅ Recibo digital (QR Code)
- ✅ Notificação push
- ✅ Saldo atualizado
- ✅ Cashback creditado

**Comerciante recebe:**
- ✅ Pagamento na carteira
- ✅ Registro de venda
- ✅ Relatório atualizado

---

## 🏢 TIPOS DE COMERCIANTES NO PROTOCOLO

```mermaid
graph TB
    subgraph "CLASSIFICAÇÃO DE COMERCIANTES"
        A[Comerciante Tier 1<br/>Grandes Redes] --> A1[McDonald's, Walmart]
        A --> A2[Volume: 1000+ transações/dia]
        A --> A3[Taxa: 1.5%]
        
        B[Comerciante Tier 2<br/>Médios] --> B1[Restaurantes Locais]
        B --> B2[Volume: 100-1000/dia]
        B --> B3[Taxa: 2.0%]
        
        C[Comerciante Tier 3<br/>Pequenos] --> C1[Food Trucks, Artesãos]
        C --> C2[Volume: <100/dia]
        C --> C3[Taxa: 2.5%]
        
        D[Comerciante Tier 4<br/>Autônomos] --> D1[Freelancers, Serviços]
        D --> D2[Volume: Variável]
        D --> D3[Taxa: 3.0%]
    end
    
    subgraph "CATEGORIAS ACEITAS"
        E[🍔 Alimentação<br/>100% dos cartões]
        F[🛒 Supermercado<br/>Gift + Meal]
        G[👕 Vestuário<br/>Gift apenas]
        H[💊 Farmácia<br/>Gift + Benefit]
        I[📚 Educação<br/>Gift + Edu]
        J[🏋️ Bem-Estar<br/>Gift + Wellness]
    end
    
    A --> E
    B --> E
    C --> E
    D --> E
    
    A --> F
    B --> F
    
    A --> G
    B --> G
    C --> G
    
    A --> H
    B --> H
    C --> H
    
    A --> I
    B --> I
    
    A --> J
    B --> J
    C --> J
    
    style A fill:#ffd700,color:#333
    style B fill:#c0c0c0,color:#333
    style C fill:#cd7f32,color:#fff
    style D fill:#95a5a6,color:#fff
    
    style E fill:#43e97b,color:#333
    style F fill:#4facfe,color:#fff
    style G fill:#f093fb,color:#fff
    style H fill:#ff6b6b,color:#fff
    style I fill:#667eea,color:#fff
    style J fill:#f5576c,color:#fff
```

---

## 📱 APLICATIVO DO COMERCIANTE

```mermaid
graph LR
    subgraph "MÓDULOS DO APP COMERCIANTE"
        A[📊 Dashboard<br/>Visão Geral]
        B[💰 Vendas<br/>Processamento]
        C[📈 Relatórios<br/>Analytics]
        D[⚙️ Configurações<br/>Perfil/Taxas]
    end
    
    subgraph "DASHBOARD"
        A --> A1[Saldo Disponível]
        A --> A2[Vendas Hoje]
        A --> A3[Ticket Médio]
        A --> A4[Últimas Transações]
    end
    
    subgraph "VENDAS"
        B --> B1[Novo Pagamento]
        B --> B2[QR Code Scanner]
        B --> B3[Digitação Manual]
        B --> B4[Histórico]
    end
    
    subgraph "RELATÓRIOS"
        C --> C1[Vendas por Período]
        C --> C2[Tipos de Cartão]
        C --> C3[Horários de Pico]
        C --> C4[Exportar Dados]
    end
    
    subgraph "CONFIGURAÇÕES"
        D --> D1[Dados da Empresa]
        D --> D2[Cartões Aceitos]
        D --> D3[Taxas Aplicadas]
        D --> D4[Conta Bancária]
    end
    
    style A fill:#667eea,color:#fff
    style B fill:#764ba2,color:#fff
    style C fill:#f093fb,color:#fff
    style D fill:#4facfe,color:#fff
    
    style A1 fill:#ffd700,color:#333
    style A2 fill:#ffd700,color:#333
    style A3 fill:#ffd700,color:#333
    style A4 fill:#ffd700,color:#333
    
    style B1 fill:#ff6b6b,color:#fff
    style B2 fill:#ff6b6b,color:#fff
    style B3 fill:#ff6b6b,color:#fff
    style B4 fill:#ff6b6b,color:#fff
    
    style C1 fill:#43e97b,color:#333
    style C2 fill:#43e97b,color:#333
    style C3 fill:#43e97b,color:#333
    style C4 fill:#43e97b,color:#333
    
    style D1 fill:#4facfe,color:#fff
    style D2 fill:#4facfe,color:#fff
    style D3 fill:#4facfe,color:#fff
    style D4 fill:#4facfe,color:#fff
```

---

## 🔐 SISTEMA DE COMPLIANCE E REGULAMENTAÇÃO

```mermaid
graph TB
    subgraph "REGULAMENTAÇÕES"
        A[LGPD<br/>Proteção de Dados]
        B[BACEN<br/>Regulamentação Financeira]
        C[CVM<br/>Valores Mobiliários]
        D[Procon<br/>Defesa do Consumidor]
    end
    
    subgraph "CONFORMIDADE"
        E[AML/KYC<br/>Anti-Lavagem de Dinheiro]
        F[Tax Reporting<br/>Reporte ao Gov]
        G[Audit Trail<br/>Trilha de Auditoria]
        H[Data Retention<br/>Retenção de Dados]
    end
    
    subgraph "MECANISMOS DE SEGURANÇA"
        I[Rate Limiting<br/>Limitação de Taxa]
        J[Fraud Detection<br/>Detecção de Fraude]
        K[Emergency Stop<br/>Parada de Emergência]
        L[Multi-sig<br/>Múltiplas Assinaturas]
    end
    
    A --> E
    B --> E
    B --> F
    C --> F
    D --> G
    
    E --> I
    E --> J
    F --> G
    G --> L
    H --> I
    
    style A fill:#ff6b6b,color:#fff
    style B fill:#ff6b6b,color:#fff
    style C fill:#ff6b6b,color:#fff
    style D fill:#ff6b6b,color:#fff
    
    style E fill:#ffd700,color:#333
    style F fill:#ffd700,color:#333
    style G fill:#ffd700,color:#333
    style H fill:#ffd700,color:#333
    
    style I fill:#43e97b,color:#333
    style J fill:#43e97b,color:#333
    style K fill:#43e97b,color:#333
    style L fill:#43e97b,color:#333
```

**Explicação Detalhada:**

### **1. Regulamentações Aplicáveis**

| Órgão | Aplicação | Impacto |
|-------|-----------|---------|
| **LGPD** | Proteção de dados pessoais | Consentimento, right to be forgotten |
| **BACEN** | Instituição de pagamento | Licenciamento, capital mínimo |
| **CVM** | Tokens como valores mobiliários | Registro, divulgação |
| **Procon** | Direitos do consumidor | Prazos, reembolsos |

### **2. Conformidade Automatizada**

**AML/KYC (Anti-Money Laundering):**
```solidity
function verifyTransaction(address user, uint256 amount) public view returns (bool) {
    // Verifica limite diário
    require(dailyVolume[user] + amount <= DAILY_LIMIT, "Daily limit exceeded");
    
    // Verifica lista de sanções
    require(!isSanctioned(user), "User is on sanctions list");
    
    // Verifica comportamento suspeito
    require(!isSuspiciousPattern(user), "Suspicious pattern detected");
    
    return true;
}
```

### **3. Mecanismos de Segurança**

**Rate Limiting:**
- Máximo 50 transações/minuto por comerciante
- Máximo R$ 10,000/hora por cartão
- Máximo R$ 50,000/dia por comerciante

**Fraud Detection:**
- ML model analisa padrões em tempo real
- Alertas automáticos para comportamento anômalo
- Bloqueio preventivo em caso de suspeita

**Emergency Stop:**
- Multi-sig (3 de 5 signers) pode pausar o protocolo
- Comerciantes podem congelar próprios cartões
- Usuários podem reportar cartões perdidos/roubados

---

## 💼 MODELO DE NEGÓCIO E RECEITA DO PROTOCOLO

```mermaid
pie title Revenue Distribution
    "Transaction Fees (0.5%)" : 50
    "Merchant Subscription" : 15
    "Cashback Spread" : 10
    "FX Fees" : 10
    "Premium Features" : 10
    "Data Analytics" : 5
```

**Explicação Detalhada:**

### **Fontes de Receita:**

| Fonte | Descrição | % Revenue |
|-------|-----------|-----------|
| **Transaction Fees** | 0.5% por transação | 50% |
| **Merchant Subscription** | Mensalidade por tier | 15% |
| **Cashback Spread** | Diferença entre cashback oferecido e recebido | 10% |
| **FX Fees** | Conversão de moedas | 10% |
| **Premium Features** | Analytics avançado, API customizada | 10% |
| **Data Analytics** | Insights de mercado anonimizados | 5% |

---

## 🎯 ROADMAP DE IMPLEMENTAÇÃO

```mermaid
gantt
    title Protocol Implementation Timeline
    dateFormat  YYYY-MM-DD
    section Core Protocol
    Smart Contract Architecture     :done,    des1, 2026-04-01, 30d
    CardFactory Implementation      :active,  des2, 2026-04-15, 45d
    Merchant Registry               :         des3, 2026-05-01, 30d
    Payment Gateway                 :         des4, 2026-05-15, 30d
    
    section Merchant Features
    POS Terminal Development        :         des5, 2026-05-15, 45d
    Merchant Mobile App             :         des6, 2026-06-01, 45d
    Split Payment System            :         des7, 2026-06-15, 30d
    
    section Compliance
    AML/KYC Integration             :         des8, 2026-06-01, 30d
    BACEN Registration              :         des9, 2026-06-15, 60d
    Audit Trail System              :         des10, 2026-07-01, 30d
    
    section Launch
    Testnet Launch                  :         des11, 2026-07-15, 15d
    Beta Testing (10 merchants)     :         des12, 2026-08-01, 30d
    Mainnet Launch                  :         des13, 2026-09-01, 0d
```

---

## 📊 MATRIZ DE RESPONSABILIDADES

| Camada | Responsável | SLA | Monitoramento |
|--------|-------------|-----|---------------|
| **Smart Contracts** | Dev Team Blockchain | 99.99% | Blockchain explorers |
| **Merchant Registry** | Dev Team Backend | 99.9% | Uptime monitoring |
| **Payment Gateway** | Dev Team + Oracles | 99.95% | Transaction success rate |
| **POS Terminal** | Hardware Partner | 99.5% | Device health checks |
| **Compliance** | Legal Team + Automated | 100% | Audit logs |
| **Support** | Merchant Success Team | <2h response | Ticketing system |

---

## 🚀 PRÓXIMOS PASSOS PARA IMPLEMENTAÇÃO

### **Fase 1: Core Protocol (30-60 dias)**
1. ✅ Arquitetura definida (este documento)
2. 🔄 Implementar CardFactory.sol
3. 🔄 Implementar MerchantRegistry.sol
4. 🔄 Implementar PaymentGateway.sol
5. 🔄 Testes unitários e de integração

### **Fase 2: Merchant Features (30-45 dias)**
1. 📱 Desenvolver app do comerciante
2. 💳 Integrar com terminal POS
3. 🔌 Implementar split payments
4. 📊 Dashboard de analytics

### **Fase 3: Compliance (30-60 dias)**
1. 🔒 Implementar AML/KYC
2. 📝 Registro no BACEN
3. 🔐 Audit trail completo
4. 🛡️ Mecanismos de segurança

### **Fase 4: Launch (15-30 dias)**
1. 🧪 Deploy em testnet
2. 🎯 Beta com 10 comerciantes
3. 🐛 Bug fixes e otimizações
4. 🚀 Mainnet launch

---

**✅ ARQUITETURA COMPLETA DO COMERCIANTE ENTREGUE!**

*Este protocolo transforma GiftyCard em uma plataforma universal para Gift Cards, Vouchers, Cartões de Alimentação e Benefícios Governamentais com compliance total e suporte a múltiplos tipos de comerciantes.*

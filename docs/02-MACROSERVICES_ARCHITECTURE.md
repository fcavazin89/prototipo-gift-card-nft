# PARTE 2: ARQUITETURA DE MACROSERVIÇOS

## 6. VISÃO GERAL DA ARQUITETURA

### 6.1 Definição de Macroserviços

Macrosserviços são **componentes de alto nível** que definem as principais áreas funcionais do sistema GiftyCard. Cada macroserviço contém múltiplos microserviços e representa uma **capacidade de negócio completa**.

### 6.2 Macrosserviços do GiftyCard

```
┌─────────────────────────────────────────────────────────────────┐
│                  GIFTYCARD ECOSYSTEM                              │
│                                                                   │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │   GIFTYCARD  │  │     CRM      │  │     ERP      │          │
│  │   PLATFORM   │  │   PLATFORM   │  │   PLATFORM   │          │
│  └──────────────┘  └──────────────┘  └──────────────┘          │
│                                                                   │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐          │
│  │   BLOCKCHAIN │  │    MOBILE    │  │  ANALYTICS   │          │
│  │   PLATFORM   │  │   PLATFORM   │  │  PLATFORM    │          │
│  └──────────────┘  └──────────────┘  └──────────────┘          │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
```

---

## 6.3 MACROSSERVIÇO 1: GIFTYCARD PLATFORM

### Descrição
Platform principal para gestão de gift cards digitais, incluindo criação, resgate, transferência e monitoramento.

### Componentes
- Gift Card Management Service
- Redemption Service
- Balance Service
- Notification Service
- Template Service

### Responsabilidades
- Criar e gerenciar gift cards
- Processar resgates
- Controlar saldos
- Enviar notificações
- Gerenciar templates

### Mermaid Diagram

```mermaid
graph TB
    subgraph "GIFTYCARD PLATFORM - Macroserviço"
        A[API Gateway] --> B[Gift Card Management Service]
        A --> C[Redemption Service]
        A --> D[Balance Service]
        A --> E[Notification Service]
        A --> F[Template Service]
        
        B --> G[(Gift Cards DB)]
        C --> G
        D --> G
        E --> H[(Notifications Queue)]
        F --> I[(Templates Storage)]
        
        B --> J[Blockchain Service]
        C --> J
        D --> J
        
        J --> K[(Smart Contracts)]
        
        style A fill:#667eea,color:#fff
        style B fill:#f093fb,color:#fff
        style C fill:#f093fb,color:#fff
        style D fill:#f093fb,color:#fff
        style E fill:#f093fb,color:#fff
        style F fill:#f093fb,color:#fff
        style J fill:#ff6b6b,color:#fff
    end
    
    classDef service fill:#f093fb,color:#fff,stroke:#333,stroke-width:2px
    classDef gateway fill:#667eea,color:#fff,stroke:#333,stroke-width:2px
    classDef blockchain fill:#ff6b6b,color:#fff,stroke:#333,stroke-width:2px
    classDef database fill:#4facfe,color:#fff,stroke:#333,stroke-width:2px
```

### Explicação do Diagrama

**1. API Gateway (Rosa)**
- **Função:** Ponto único de entrada para todos os serviços
- **Responsabilidades:**
  - Roteamento de requisições
  - Rate limiting
  - Autenticação inicial
  - Load balancing
  - SSL termination
- **Por quê?** Centraliza segurança e otimiza comunicação

**2. Gift Card Management Service (Roxo)**
- **Função:** CRUD completo de gift cards
- **Responsabilidades:**
  - Criar novos gift cards
  - Atualizar informações
  - Desativar/cancelar
  - Validar dados
- **Por quê?** Serviço core do negócio, isolado para escalabilidade

**3. Redemption Service (Roxo)**
- **Função:** Processar resgates de gift cards
- **Responsabilidades:**
  - Validar códigos de resgate
  - Processar transações
  - Atualizar saldos
  - Registrar histórico
- **Por quê?** Lógica crítica isolada para segurança e auditoria

**4. Balance Service (Roxo)**
- **Função:** Gerenciar saldos em tempo real
- **Responsabilidades:**
  - Consultar saldos
  - Atualizar após transações
  - Prevenir race conditions
  - Cache de saldos
- **Por quê?** Alta frequência de leitura, precisa de performance

**5. Notification Service (Roxo)**
- **Função:** Enviar notificações aos usuários
- **Responsabilidades:**
  - Email notifications
  - Push notifications
  - SMS notifications
  - In-app notifications
- **Por quê?** Serviço assíncrono, não bloqueia operações principais

**6. Template Service (Roxo)**
- **Função:** Gerenciar templates de gift cards
- **Responsabilidades:**
  - CRUD de templates
  - Upload de imagens
  - Personalização
  - Versionamento
- **Por quê?** Separado para permitir customização independente

**7. Blockchain Service (Vermelho)**
- **Função:** Integração com blockchain
- **Responsabilidades:**
  - Mint de NFTs
  - Registro de transações
  - Consulta à blockchain
  - Gas optimization
- **Por quê?** Camada de abstração para blockchain, permite troca de rede

---

## 6.4 MACROSSERVIÇO 2: CRM PLATFORM

### Descrição
Sistema completo de gestão de relacionamento com clientes, incluindo cadastro, segmentação, interações e analytics.

### Componentes
- Customer Service
- Interaction Service
- Segmentation Service
- Loyalty Service
- Communication Service
- Analytics Service

### Mermaid Diagram

```mermaid
graph TB
    subgraph "CRM PLATFORM - Macroserviço"
        A[API Gateway] --> B[Customer Service]
        A --> C[Interaction Service]
        A --> D[Segmentation Service]
        A --> E[Loyalty Service]
        A --> F[Communication Service]
        A --> G[Analytics Service]
        
        B --> H[(Customers DB)]
        C --> I[(Interactions DB)]
        D --> J[(Segments DB)]
        E --> K[(Loyalty Points DB)]
        F --> L[(Messages Queue)]
        G --> M[(Analytics DB)]
        
        B --> N[Search Service]
        D --> N
        N --> O[(Elasticsearch)]
        
        G --> P[Reporting Engine]
        P --> Q[(Reports Storage)]
        
        style A fill:#667eea,color:#fff
        style B fill:#4facfe,color:#fff
        style C fill:#4facfe,color:#fff
        style D fill:#4facfe,color:#fff
        style E fill:#4facfe,color:#fff
        style F fill:#4facfe,color:#fff
        style G fill:#4facfe,color:#fff
        style N fill:#43e97b,color:#333
    end
    
    classDef service fill:#4facfe,color:#fff,stroke:#333,stroke-width:2px
    classDef gateway fill:#667eea,color:#fff,stroke:#333,stroke-width:2px
    classDef search fill:#43e97b,color:#333,stroke:#333,stroke-width:2px
```

### Explicação do Diagrama

**1. Customer Service (Azul)**
- **Função:** Gestão completa de clientes
- **Responsabilidades:**
  - Cadastro e atualização
  - Validação de dados
  - Merge de duplicatas
  - Wallet association
- **Por quê?** Entidade central do CRM, precisa ser altamente disponível

**2. Interaction Service (Azul)**
- **Função:** Registrar todas as interações com clientes
- **Responsabilidades:**
  - Log de emails
  - Log de chamadas
  - Log de compras
  - Log de suporte
- **Por quê?** Histórico completo para análise de relacionamento

**3. Segmentation Service (Azul)**
- **Função:** Agrupar clientes por critérios
- **Responsabilidades:**
  - Criar segmentos dinâmicos
  - Critérios customizáveis
  - Auto-update de segmentos
  - Targeting para campanhas
- **Por quê?** Permite marketing direcionado e personalizado

**4. Loyalty Service (Azul)**
- **Função:** Sistema de pontos de fidelidade
- **Responsabilidades:**
  - Acumular pontos
  - Resgatar pontos
  - Expiração de pontos
  - Tiers de fidelidade
- **Por quê?** Programa de fidelidade isolado para regras de negócio específicas

**5. Communication Service (Azul)**
- **Função:** Canais de comunicação com clientes
- **Responsabilidades:**
  - Email marketing
  - SMS campaigns
  - Push notifications
  - Chat integration
- **Por quê?** Serviço assíncrono de alta vazão

**6. Analytics Service (Azul)**
- **Função:** Análise de dados de clientes
- **Responsabilidades:**
  - Customer lifetime value
  - Churn prediction
  - Behavior analysis
  - Campaign ROI
- **Por quê?** Insights acionáveis para decisões de negócio

**7. Search Service (Verde)**
- **Função:** Busca full-text de clientes
- **Responsabilidades:**
  - Busca por múltiplos campos
  - Filtros avançados
  - Autocomplete
  - Indexação em tempo real
- **Por quê?** Elasticsearch otimiza buscas complexas

---

## 6.5 MACROSSERVIÇO 3: ERP PLATFORM

### Descrição
Sistema enterprise de gestão de recursos, incluindo inventário, pedidos, fornecedores e finanças.

### Componentes
- Inventory Service
- Purchase Order Service
- Sales Order Service
- Supplier Service
- Invoice Service
- Payment Service
- Warehouse Service

### Mermaid Diagram

```mermaid
graph TB
    subgraph "ERP PLATFORM - Macroserviço"
        A[API Gateway] --> B[Inventory Service]
        A --> C[Purchase Order Service]
        A --> D[Sales Order Service]
        A --> E[Supplier Service]
        A --> F[Invoice Service]
        A --> G[Payment Service]
        A --> H[Warehouse Service]
        
        B --> I[(Inventory DB)]
        C --> J[(Purchase Orders DB)]
        D --> K[(Sales Orders DB)]
        E --> L[(Suppliers DB)]
        F --> M[(Invoices DB)]
        G --> N[(Payments DB)]
        H --> O[(Warehouses DB)]
        
        C --> P[Stock Alert Engine]
        B --> P
        P --> Q[(Alerts Queue)]
        
        D --> R[Order Fulfillment]
        R --> S[(Fulfillment Queue)]
        
        F --> T[Tax Calculator]
        G --> U[Payment Gateway]
        
        style A fill:#667eea,color:#fff
        style B fill:#f5576c,color:#fff
        style C fill:#f5576c,color:#fff
        style D fill:#f5576c,color:#fff
        style E fill:#f5576c,color:#fff
        style F fill:#f5576c,color:#fff
        style G fill:#f5576c,color:#fff
        style H fill:#f5576c,color:#fff
        style P fill:#ffc107,color:#333
    end
    
    classDef service fill:#f5576c,color:#fff,stroke:#333,stroke-width:2px
    classDef gateway fill:#667eea,color:#fff,stroke:#333,stroke-width:2px
    classDef engine fill:#ffc107,color:#333,stroke:#333,stroke-width:2px
```

### Explicação do Diagrama

**1. Inventory Service (Rosa)**
- **Função:** Gestão de estoque em tempo real
- **Responsabilidades:**
  - Stock levels
  - Reorder points
  - Stock movements
  - Inventory valuation
- **Por quê?** Controle preciso de inventário é crítico para operações

**2. Purchase Order Service (Rosa)**
- **Função:** Pedidos de compra a fornecedores
- **Responsabilidades:**
  - Criar POs
  - Aprovar POs
  - Tracking de recebimento
  - Reconciliação
- **Por quê?** Fluxo de compra separado para aprovações e workflows

**3. Sales Order Service (Rosa)**
- **Função:** Pedidos de venda a clientes
- **Responsabilidades:**
  - Criar SOs
  - Pricing
  - Availability check
  - Order status tracking
- **Por quê?** Integração com inventory e fulfillment

**4. Supplier Service (Rosa)**
- **Função:** Gestão de fornecedores
- **Responsabilidades:**
  - Supplier cadastro
  - Performance tracking
  - Contract management
  - Payment terms
- **Por quê?** Relações com fornecedores impactam toda cadeia

**5. Invoice Service (Rosa)**
- **Função:** Gestão de faturas
- **Responsabilidades:**
  - Geração de invoices
  - Tax calculation
  - Invoice matching
  - Dispute management
- **Por quê?** Financeiro requer precisão e compliance

**6. Payment Service (Rosa)**
- **Função:** Processamento de pagamentos
- **Responsabilidades:**
  - Payment processing
  - Reconciliation
  - Refund handling
  - Payment gateway integration
- **Por quê?** Serviço crítico que requer segurança máxima

**7. Warehouse Service (Rosa)**
- **Função:** Gestão de depósitos
- **Responsabilidades:**
  - Multi-warehouse support
  - Location tracking
  - Picking/packing
  - Shipping
- **Por quê?** Logística complexa requer serviço dedicado

**8. Stock Alert Engine (Amarelo)**
- **Função:** Alertas automáticos de estoque
- **Responsabilidades:**
  - Low stock detection
  - Auto-reorder triggers
  - Out of stock alerts
  - Threshold management
- **Por quê?** Automação preventiva perdas de vendas

---

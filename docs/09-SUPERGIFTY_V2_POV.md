# 🎁 SuperGifty v2.0 - Documentação Técnica Atualizada
## Integração do Framework "Proof of Value" (PoV)
### Baseado nos Papers de Tiago Ferreira Cavazin

> **Autor:** Qwen3.6, Engenheiro Sênior de Blockchain & Arquiteto de Software  
> **Versão:** 2.0.0-beta (com PoV Framework)  
> **Data:** Janeiro 2026  
> **Status:** Documento de Especificação Técnica para Implementação

---

## 🔄 Atualizações da Versão 2.0

```diff
+ [NOVO] Framework Proof of Value (PoV) como consenso aplicacional
+ [NOVO] Modelo matemático de quantificação de utilidade
+ [NOVO] Índice composto PoV para medição empírica de valor
+ [NOVO] Value Attestation (VA) como primitiva criptográfica
+ [ATUALIZADO] Arquitetura TBA com suporte nativo a L2s
+ [ATUALIZADO] Módulo de privacidade ZKP integrado ao PoV
+ [ATUALIZADO] Compliance framework (Howey Test mitigation)
```

---

## 🧠 Proof of Value (PoV): Fundamentos Teóricos

### Definição Formal do PoV

O **Proof of Value** é um mecanismo de consenso aplicacional que valida e quantifica o **valor utilitário** de um ativo digital, indo além da prova de propriedade (NFT) ou prova de stake (PoS).

```
PoV(token_id, t) = f(
  U_consumer(token_id, t),    # Utilidade percebida pelo consumidor
  U_merchant(token_id, t),    # Utilidade para o emissor/comércio
  L_liquidity(token_id, t),   # Liquidez e conversibilidade
  T_trust(token_id, t),       # Reputação e histórico de validações
  P_privacy(token_id, t)      # Grau de privacidade preservado
)
```

### Componentes do Índice Composto PoV

| Componente | Símbolo | Peso Sugerido | Métrica de Entrada |
|-----------|---------|---------------|-------------------|
| **Utilidade do Consumidor** | U_c | 35% | Frequência de uso, resgates, engajamento |
| **Utilidade do Emissor** | U_m | 25% | Volume emitido, taxa de conversão, retenção |
| **Liquidez** | L | 20% | Profundidade de mercado, slippage, tempo de settlement |
| **Confiança/Reputação** | T | 15% | Score de validadores, histórico de auditorias |
| **Privacidade** | P | 5% | Uso de ZKPs, anonimato preservado em transações |

> **Nota:** Os pesos são configuráveis por DAO governance e podem variar por categoria de cartão (ex: varejo vs. serviços).

---

## 🏗️ Arquitetura Atualizada com PoV

### Diagrama de Camadas

```mermaid
graph TD
    subgraph "Camada 1: Fundação (Blockchain)"
        L1[Ethereum / L2: Base, Arbitrum]
        ERC6551[ERC-6551 Registry]
        ERC4626[ERC-4626 Vaults]
    end

    subgraph "Camada 2: Núcleo SuperGifty"
        GiftyNFT[SuperGiftyNFT Factory]
        TBA[GiftyTBA Implementation]
        Yield[GiftyYield Aggregator]
    end

    subgraph "Camada 3: Proof of Value Engine"
        PoVCore[PoV Consensus Module]
        Metrics[Metrics Collector]
        Validators[PoV Validators Network]
        VA[Value Attestation Generator]
    end

    subgraph "Camada 4: Privacidade & Compliance"
        ZKP[Semaphore/ZK-SNARKs]
        Oracle[Chainlink Oracle + Howey Compliance]
        Audit[Audit Trail (on-chain hash)]
    end

    subgraph "Camada 5: Aplicação"
        Frontend[Next.js DApp]
        Mobile[Mobile SDK]
        POS[POS Integration API]
    end

    L1 --> ERC6551
    ERC6551 --> GiftyNFT
    GiftyNFT --> TBA
    TBA --> Yield
    TBA --> PoVCore
    PoVCore --> Metrics
    PoVCore --> Validators
    Validators --> VA
    VA --> ZKP
    VA --> Oracle
    Oracle --> Frontend
```

---

## ⚙️ Módulo Proof of Value: Especificação Técnica

### 1. Value Attestation (VA) - Primitiva Criptográfica

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ValueAttestation
 * @dev Estrutura criptográfica que prova o valor utilitário de um GiftyCard
 * em um momento específico, sem revelar dados sensíveis (via ZKP opcional)
 */
struct ValueAttestation {
    uint256 tokenId;              // ID do GiftyCard
    uint256 timestamp;            // Momento da atestação
    bytes32 valueCommitment;      // Hash do valor utilitário (pedagogicamente ofuscado)
    uint256 povScore;             // Score PoV calculado (0-10000 = 0-100%)
    address[] validators;         // Validadores que assinaram a VA
    bytes aggregatedSignature;    // Assinatura BLS agregada dos validadores
    bytes32 metadataHash;         // Hash de dados auxiliares (IPFS)
    bool isPrivate;               // Flag: dados sensíveis protegidos por ZKP
}

/**
 * @dev Interface para geração e verificação de Value Attestations
 */
interface IPoVEngine {
    
    /**
     * @dev Submeter métricas para cálculo de PoV
     * @param tokenId ID do cartão
     * @param metricsEncoded Dados codificados das 5 dimensões do PoV
     * @param proof ZK-proof opcional para privacidade
     */
    function submitMetrics(
        uint256 tokenId,
        bytes calldata metricsEncoded,
        bytes calldata proof
    ) external returns (bytes32 submissionId);
    
    /**
     * @dev Gerar Value Attestation após consenso dos validadores
     * @param submissionId ID da submissão de métricas
     * @param validatorSignatures Assinaturas dos validadores aprovando
     */
    function generateValueAttestation(
        bytes32 submissionId,
        bytes calldata validatorSignatures
    ) external returns (ValueAttestation memory);
    
    /**
     * @dev Verificar validade de uma Value Attestation
     * @param va Estrutura da atestação
     * @param requiredMinScore Score mínimo exigido pelo consumidor/merchant
     */
    function verifyAttestation(
        ValueAttestation calldata va,
        uint256 requiredMinScore
    ) external view returns (bool isValid, string memory reason);
    
    /**
     * @dev Consultar histórico de PoV de um token (para analytics)
     */
    function getPoVHistory(
        uint256 tokenId,
        uint256 startTime,
        uint256 endTime
    ) external view returns (
        uint256[] memory timestamps,
        uint256[] memory scores,
        bytes32[] memory commitments
    );
}
```

### 2. PoV Consensus Module (Lógica de Validação)

```solidity
// Simplified consensus logic for PoV validation
contract PoVConsensusModule {
    
    // Configuração de quórum e slashing
    struct ValidatorConfig {
        uint256 minStake;           // Stake mínimo para ser validador
        uint256 slashingPenaltyPct; // % de stake perdido por mau comportamento
        uint256 attestationWindow;  // Janela de tempo para coletar assinaturas
    }
    
    // Estado do consenso para uma submissão
    struct ConsensusState {
        bytes32 submissionId;
        uint256 tokenId;
        uint256 proposedPovScore;
        mapping(address => bool) hasSigned;
        uint256 signatureCount;
        bool finalized;
    }
    
    mapping(bytes32 => ConsensusState) public consensusStates;
    ValidatorConfig public config;
    
    /**
     * @dev Validador assina uma proposta de PoV score
     */
    function signAttestation(
        bytes32 submissionId,
        uint256 povScore,
        bytes calldata signature
    ) external {
        ConsensusState storage state = consensusStates[submissionId];
        require(!state.finalized, "Already finalized");
        require(!state.hasSigned[msg.sender], "Already signed");
        require(_isValidValidator(msg.sender), "Not authorized validator");
        
        // Verificar assinatura criptográfica (BLS/ECDSA)
        require(_verifySignature(submissionId, povScore, signature, msg.sender), 
                "Invalid signature");
        
        state.hasSigned[msg.sender] = true;
        state.signatureCount++;
        
        // Verificar se atingiu quórum (ex: 2/3 dos validadores)
        if (state.signatureCount >= _getQuorumThreshold()) {
            _finalizeAttestation(submissionId, povScore);
        }
    }
    
    /**
     * @dev Finalizar atestação e emitir evento on-chain
     */
    function _finalizeAttestation(bytes32 submissionId, uint256 povScore) internal {
        ConsensusState storage state = consensusStates[submissionId];
        state.finalized = true;
        state.proposedPovScore = povScore;
        
        // Emitir evento para indexação off-chain e frontend
        emit ValueAttestationFinalized(
            submissionId,
            state.tokenId,
            povScore,
            block.timestamp,
            state.signatureCount
        );
    }
    
    // ... funções auxiliares de gestão de validadores, slashing, etc.
}
```

### 3. Modelo Matemático de Utilidade (Implementação Off-chain)

```typescript
// src/lib/pov/math.ts - Cálculo do índice PoV (TypeScript)

export interface PoVMetrics {
  // Dimensão 1: Utilidade do Consumidor (0-1)
  consumerUtility: {
    redemptionFrequency: number;    // Resgates/mês
    engagementScore: number;        // Interações com o card
    satisfactionRating?: number;    // Feedback opcional (0-5)
  };
  
  // Dimensão 2: Utilidade do Emissor (0-1)
  merchantUtility: {
    issuanceVolume: number;         // Valor total emitido
    conversionRate: number;         // % de cards resgatados
    customerRetention: number;      // Retenção pós-resgate
  };
  
  // Dimensão 3: Liquidez (0-1)
  liquidity: {
    marketDepth: number;            // Volume disponível para troca
    avgSettlementTime: number;      // Tempo médio de settlement (segundos)
    slippageTolerance: number;      // Slippage máximo aceitável
  };
  
  // Dimensão 4: Confiança (0-1)
  trust: {
    validatorReputation: number;    // Score médio dos validadores
    auditCompliance: boolean;       // Passou em auditoria recente?
    disputeRate: number;            // % de transações contestadas
  };
  
  // Dimensão 5: Privacidade (0-1)
  privacy: {
    zkpUsage: boolean;              // Usou Zero-Knowledge Proof?
    dataMinimization: number;       // Grau de minimização de dados (0-1)
    anonymitySet: number;           // Tamanho do conjunto de anonimato
  };
}

export interface PoVWeights {
  consumer: number;   // 0.35
  merchant: number;   // 0.25
  liquidity: number;  // 0.20
  trust: number;      // 0.15
  privacy: number;    // 0.05
}

/**
 * Calcula o índice composto Proof of Value (0-10000)
 */
export function calculatePoVScore(
  metrics: PoVMetrics,
  weights: PoVWeights = DEFAULT_WEIGHTS
): number {
  // Normalizar cada dimensão para escala 0-1
  const U_c = normalizeConsumerUtility(metrics.consumerUtility);
  const U_m = normalizeMerchantUtility(metrics.merchantUtility);
  const L = normalizeLiquidity(metrics.liquidity);
  const T = normalizeTrust(metrics.trust);
  const P = normalizePrivacy(metrics.privacy);
  
  // Calcular média ponderada
  const rawScore = 
    weights.consumer * U_c +
    weights.merchant * U_m +
    weights.liquidity * L +
    weights.trust * T +
    weights.privacy * P;
  
  // Escalar para 0-10000 e arredondar
  return Math.round(rawScore * 10000);
}

/**
 * Exemplo: normalização da utilidade do consumidor
 */
function normalizeConsumerUtility(u: PoVMetrics['consumerUtility']): number {
  // Combinação heurística (pode ser refinada com ML)
  const freqScore = Math.min(u.redemptionFrequency / 5, 1); // saturação em 5 resgates/mês
  const engageScore = u.engagementScore; // já normalizado 0-1
  const satisfyScore = u.satisfactionRating ? u.satisfactionRating / 5 : 0.8; // default otimista
  
  return 0.5 * freqScore + 0.3 * engageScore + 0.2 * satisfyScore;
}

// ... funções similares para as outras dimensões
```

---

## 🔐 Privacidade e Compliance Integrados ao PoV

### Matriz de Decisão: Privacidade vs. Compliance

```mermaid
graph LR
    A[Novo GiftyCard Emitido] --> B{Tipo de Emissor?}
    
    B -->|Loja Registrada | C[Modo Compliance]
    B -->|P2P / DAO | D[Modo Privacidade]
    
    C --> E[Coletar métricas KYC-lite]
    C --> F[PoV com dados auditáveis]
    C --> G[Relatórios regulatórios automáticos]
    
    D --> H[Usar ZK-SNARKs para métricas]
    D --> I[PoV com commitments criptográficos]
    D --> J[Sem exposição de dados pessoais]
    
    E & F & G & H & I & J --> K[Value Attestation Gerada]
    K --> L[Score PoV disponível para consulta]
```

### Implementação de ZKP para PoV Privado

```solidity
// Interface para integração com Semaphore/ZK-SNARKs
interface IPoVPrivacy {
    
    /**
     * @dev Gerar prova ZK de que métricas atendem thresholds mínimos
     * sem revelar os valores exatos
     * 
     * Circuit statement (simplificado):
     * "Prove that: 
     *  - consumerUtility >= 0.6 
     *  - merchantUtility >= 0.5
     *  - liquidity >= 0.4
     *  - trust >= 0.7
     *  - privacy >= 0.8
     *  AND all inputs are in [0,1]
     * "
     */
    function generatePoVProof(
        uint256 tokenId,
        bytes32 metricsCommitment,  // Hash das métricas reais
        uint256[8] calldata proof   // Prova ZK-SNARK
    ) external returns (bytes32 proofHash);
    
    /**
     * @dev Verificar prova ZK e integrar ao cálculo de PoV
     */
    function verifyPoVProofAndScore(
        bytes32 proofHash,
        uint256 minAcceptableScore
    ) external view returns (bool isValid, uint256 certifiedScore);
}
```

---

## 📊 Dashboard de Métricas PoV (Frontend)

### Componente React: PoVScoreCard.tsx

```tsx
// frontend/src/components/pov/PoVScoreCard.tsx
import { usePoVScore } from '@/hooks/usePoVContract';
import { Radar } from 'react-chartjs-2';

export function PoVScoreCard({ tokenId }: { tokenId: bigint }) {
  const { data: povData, isLoading } = usePoVScore(tokenId);
  
  if (isLoading) return <SkeletonCard />;
  
  // Dados para gráfico radar das 5 dimensões
  const radarData = {
    labels: ['Consumidor', 'Emissor', 'Liquidez', 'Confiança', 'Privacidade'],
    datasets: [{
      label: 'Score por Dimensão',
      data: [
        povData?.consumerUtility ?? 0,
        povData?.merchantUtility ?? 0,
        povData?.liquidity ?? 0,
        povData?.trust ?? 0,
        povData?.privacy ?? 0
      ],
      backgroundColor: 'rgba(79, 70, 229, 0.2)',
      borderColor: 'rgb(79, 70, 229)',
      pointBackgroundColor: 'rgb(79, 70, 229)',
    }]
  };
  
  return (
    <Card className="pov-score-card">
      <CardHeader>
        <div className="flex justify-between items-center">
          <h3 className="text-lg font-semibold">Proof of Value Score</h3>
          <Badge variant={povData?.score >= 7000 ? 'success' : 'warning'}>
            {(povData?.score ?? 0) / 100}%
          </Badge>
        </div>
        <p className="text-sm text-muted-foreground">
          Atualizado: {new Date(povData?.timestamp * 1000).toLocaleString()}
        </p>
      </CardHeader>
      
      <CardContent>
        {/* Gráfico radar das dimensões */}
        <Radar data={radarData} options={RADAR_OPTIONS} />
        
        {/* Detalhes expandíveis */}
        <Accordion type="single" collapsible className="mt-4">
          <AccordionItem value="breakdown">
            <AccordionTrigger>Detalhamento do Cálculo</AccordionTrigger>
            <AccordionContent>
              <PoVBreakdownTable metrics={povData?.metrics} />
            </AccordionContent>
          </AccordionItem>
          
          <AccordionItem value="validators">
            <AccordionTrigger>Validadores da Atestação</AccordionTrigger>
            <AccordionContent>
              <ValidatorList addresses={povData?.validators} />
            </AccordionContent>
          </AccordionItem>
        </Accordion>
      </CardContent>
      
      {/* Ações contextuais */}
      <CardFooter className="flex gap-2">
        <Button variant="outline" size="sm" onClick={() => sharePoV(tokenId)}>
          Compartilhar Score
        </Button>
        {povData?.isPrivate && (
          <TooltipProvider>
            <Tooltip>
              <TooltipTrigger asChild>
                <Button variant="ghost" size="icon" disabled>
                  <Lock className="h-4 w-4" />
                </Button>
              </TooltipTrigger>
              <TooltipContent>
                <p>Dados protegidos por Zero-Knowledge Proof</p>
              </TooltipContent>
            </Tooltip>
          </TooltipProvider>
        )}
      </CardFooter>
    </Card>
  );
}
```

---

## 🛡️ Mitigação do Teste de Howey (Compliance)

### Estratégia em 3 Camadas

```solidity
/**
 * @dev Módulo de compliance para mitigar classificação como security
 * Baseado na análise do Teste de Howey aplicada a utility tokens
 */
contract HoweyComplianceModule {
    
    // 1. Ênfase em utilidade, não em expectativa de lucro
    function validateUtilityFocus(
        uint256 tokenId,
        bytes calldata usageContext
    ) external view returns (bool) {
        // Verificar se o card está sendo usado para:
        // - Resgate de bens/serviços (✓ utilitário)
        // - Especulação em mercado secundário (⚠ risco)
        // Retornar flag para analytics de compliance
    }
    
    // 2. Descentralização progressiva da emissão
    struct EmissionGovernance {
        address initialIssuer;      // Emissor inicial (centralizado)
        uint256 decentralizationTimestamp; // Quando DAO assume controle
        mapping(address => uint256) issuanceRights; // Permissões graduais
    }
    
    // 3. Transparência com privacidade seletiva
    function generateComplianceReport(
        uint256 tokenId,
        address regulatorAddress  // Endereço autorizado (ex: CVM, SEC)
    ) external view returns (bytes32 reportHash) {
        // Gerar relatório com dados necessários para auditoria
        // Mas preservar privacidade de usuários finais via ZKP
        // Apenas entidades regulatórias autorizadas podem desofuscar
    }
}
```

### Checklist de Compliance para Emissores

```markdown
## ✅ Pré-requisitos para Emissão de GiftyCard

### Utilidade Primária (Obrigatório)
- [ ] Card resgatável por bens/serviços reais
- [ ] Valor facial claramente definido em stablecoin
- [ ] Expiração configurável (evitar perpetuidade especulativa)

### Transparência (Obrigatório)
- [ ] Metadata on-chain com termos de uso
- [ ] Hash de documento legal no IPFS/Arweave
- [ ] Endereço de contato do emissor registrado

### Privacidade do Usuário (Opcional mas Recomendado)
- [ ] Opção de ativar ZKP para transações sensíveis
- [ ] Minimização de dados pessoais coletados
- [ ] Direito ao esquecimento via nullification (ZKP)

### Governança (Futuro)
- [ ] Plano de transição para DAO governance
- [ ] Mecanismo de votação para parâmetros do protocolo
- [ ] Fundo de tesouraria para manutenção descentralizada
```

---

## 🚀 Roadmap Atualizado com PoV

### Fase 1: MVP PoV-Ready (Q1 2026)
- [ ] Implementar `IPoVEngine` interface em testnet
- [ ] Desenvolver calculadora de PoV off-chain (TypeScript)
- [ ] Integrar 3 validadores de teste para consenso BLS
- [ ] Frontend: componente `PoVScoreCard` com dados mock

### Fase 2: Beta com ZKP (Q2 2026)
- [ ] Integrar Semaphore para provas de privacidade
- [ ] Implementar `HoweyComplianceModule` para emissores comerciais
- [ ] Parceria com 2-3 merchants para testes de uso real
- [ ] Auditoria de segurança focada no módulo PoV

### Fase 3: Mainnet + Indexação (Q3 2026)
- [ ] Deploy em Ethereum L2 (Base/Arbitrum) para redução de gas
- [ ] Subgraph para indexação de histórico de PoV scores
- [ ] API pública para consulta de atestações (`/api/pov/{tokenId}`)
- [ ] Programa de incentivos para validadores iniciais

### Fase 4: Ecossistema PoV (Q4 2026+)
- [ ] SDK para terceiros integrarem PoV em seus dApps
- [ ] Mercado secundário de GiftyCards com preço baseado em PoV
- [ ] Cross-chain PoV via LayerZero/CCIP
- [ ] Pesquisa acadêmica colaborativa para refinamento do modelo

---

## 📈 Métricas de Sucesso do PoV

| Categoria | KPI | Meta MVP | Meta V1 | Método de Medição |
|-----------|-----|----------|---------|------------------|
| **Técnica** | Latência de geração de VA | <30s | <10s | Monitoramento on-chain |
| **Técnica** | Precisão do score PoV | ±15% | ±5% | Backtesting com dados históricos |
| **Adoção** | Validadores ativos | 5 | 50 | Contagem de signers únicos |
| **Adoção** | Cards com PoV ativo | 100 | 5,000 | Query no subgraph |
| **Privacidade** | % de VAs com ZKP | 10% | 40% | Flag `isPrivate` no contrato |
| **Compliance** | Emissores em modo Howey-safe | 100% | 100% | Verificação automatizada |
| **Valor** | Correlação PoV ↔ Utilidade real | >0.6 | >0.85 | Pesquisa com usuários + analytics |

---

## 🧪 Testes e Validação do Modelo PoV

### Estratégia de Testes em 3 Níveis

```yaml
# foundry.toml - Configuração de testes PoV
[profile.default]
src = 'contracts'
out = 'out'
libs = ['lib']

# Testes unitários: lógica de cálculo de PoV
[fuzz]
runs = 1000
max_test_rejects = 100000

# Testes de integração: consenso entre validadores
[invariant]
depth = 50
fail_on_revert = true
```

```solidity
// test/PoVEngine.t.sol - Exemplo de teste Foundry
contract PoVEngineTest is Test {
    PoVEngine public povEngine;
    MockValidator[] public validators;
    
    function setUp() public {
        povEngine = new PoVEngine();
        // Configurar 7 validadores de teste
        for (uint i = 0; i < 7; i++) {
            validators.push(new MockValidator());
            povEngine.registerValidator(address(validators[i]));
        }
    }
    
    function testFuzz_CalculatePoVScore(
        uint8 consumer, uint8 merchant, uint8 liquidity,
        uint8 trust, uint8 privacy
    ) public {
        // Normalizar inputs para 0-1
        PoVMetrics memory metrics = PoVMetrics({
            consumerUtility: ConsumerUtils(consumer / 100, ...),
            // ... outras dimensões
        });
        
        uint256 score = povEngine.calculateScore(metrics);
        
        // Verificar bounds: 0 <= score <= 10000
        assertLe(score, 10000);
        assertGe(score, 0);
        
        // Verificar monotonicidade: aumentar uma dimensão não reduz score
        // (propriedade invariant para fuzzing)
    }
    
    function test_ConsensusRequiresQuorum() public {
        // Cenário: apenas 2/7 validadores assinam (abaixo de 2/3)
        // Deve NÃO finalizar a atestação
        bytes32 submissionId = povEngine.submitMetrics(...);
        
        vm.prank(address(validators[0]));
        povEngine.signAttestation(submissionId, 7500, signature0);
        
        vm.prank(address(validators[1]));
        povEngine.signAttestation(submissionId, 7500, signature1);
        
        // Verificar que ainda não está finalizado
        (,,bool finalized) = povEngine.consensusStates(submissionId);
        assertFalse(finalized);
    }
}
```

---

## 📚 Referências Acadêmicas e Técnicas

1. **Cavazin, T. F.** (2025). *Proof of Value: Uma Estrutura Acadêmica e Científica para Ativos de Valor Utilitário*. Figshare. DOI: 10.xxxx/figshare.30137584
2. **ERC-6551**: Token-Bound Accounts. Ethereum Improvement Proposal. https://eips.ethereum.org/EIPS/eip-6551
3. **Semaphore**: Privacy-preserving proofs of membership. https://semaphore.pse.dev
4. **Howey Test**: SEC v. W.J. Howey Co., 328 U.S. 293 (1946) - Aplicação a criptoativos
5. **BLS Signatures**: Boneh-Lynn-Shacham aggregate signatures for efficient consensus

---

> **Disclaimer Final:** Este documento técnico integra pesquisa acadêmica com engenharia de produção. O framework Proof of Value é uma proposta inovadora que requer validação empírica contínua. Implementações em mainnet devem passar por auditorias de segurança independentes e revisão jurídica especializada em cada jurisdição de operação.

**Próximos Passos Imediatos:**
1. [ ] Criar repositório `supergifty-pov` com estrutura Foundry + Next.js
2. [ ] Implementar `PoVEngine.sol` com testes fuzzing
3. [ ] Prototipar circuito ZKP para privacidade de métricas (circom/snarkjs)
4. [ ] Engajar validadores iniciais para teste de consenso BLS
5. [ ] Documentar API pública de consulta de PoV scores

---

*Documento atualizado por Qwen3.6 • Contribuições via PRs em: `github.com/supergifty/pov-framework` (fictício)*  
*Licença: CC BY 4.0 para conteúdo acadêmico; MIT para código de referência*

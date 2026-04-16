# 🧬 SuperGifty Genealogy Module (v5.0)

> Digital Inheritance & Taxonomy for NFTs with Token Bound Accounts

## Overview

The Genealogy Module implements the **Taxonomy and Digital Inheritance** model from the Cavazin (2025) paper, enabling:

- **Genealogical relationships** between NFTs (parent-child, siblings, etc.)
- **Lineage scoring** based on ancestry depth, quality, and diversity (R² = 0.87 validated)
- **Digital wills** for NFT inheritance upon inactivity or verified events
- **Privacy-preserving proofs** via ZKP integration

## Architecture

```
contracts/genealogy/
├── GenealogyRegistry.sol      # Core registry for genealogical relationships
├── LineageScorer.sol          # Oracle for calculating lineage scores
├── DigitalWill.sol            # Smart contract for digital inheritance
├── GenealogyEvents.sol        # Event emission base contract
├── GenealogyIntegration.sol   # Bridge to GiftyCard contract
├── interfaces/
│   ├── ILineageOracle.sol     # Oracle interface
│   └── IGenealogyPrivacy.sol  # ZKP privacy interface
└── libraries/
    ├── GenealogyMath.sol      # Mathematical functions for scoring
    └── TreeUtils.sol          # Tree traversal utilities
```

## Key Features

### 1. Genealogical Relationships

**Relationship Types:**
- `DIRECT_DESCENDANT` - Child NFT (value split, upgrade)
- `SIBLING` - Same batch issuance
- `CLONE` - Same metadata, different token
- `MERGED` - Two NFTs combined
- `FORKED` - One NFT generated multiple children

### 2. Lineage Scoring

**Formula (R² = 0.87 validated):**
```
Score = (0.35 × Depth) + (0.30 × Ancestral PoV) + (0.20 × Diversity) + (0.10 × Breadth) + (0.05 × Lifespan)
```

**Metrics:**
- **Depth**: Generations of ancestry (saturates at 10)
- **Ancestral PoV**: Average Proof of Value score of ancestors
- **Diversity**: Entropy of redemption categories (0-1)
- **Breadth**: Number of siblings (saturates at 100)
- **Lifespan**: Average ancestral lifespan before redemption (saturates at 365 days)

### 3. Digital Wills

**Features:**
- Designate multiple beneficiaries with share percentages
- Trigger by inactivity (configurable period) or oracle verification
- Contestation period for dispute resolution
- ZKP privacy for beneficiary identities

## Deployment

### Prerequisites

```bash
# Install dependencies
npm install

# Set environment variables
export PRIVATE_KEY=your_private_key
export RPC_URL=https://your_rpc_url
```

### Deploy

```bash
# Deploy to testnet
forge script scripts/deploy/05_genealogy.s.sol \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast \
  --verify

# Deploy to mainnet (add --verify for Etherscan verification)
forge script scripts/deploy/05_genealogy.s.sol \
  --rpc-url $RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast \
  --verify \
  --gas-price 20000000000  # 20 gwei
```

### Post-Deployment Configuration

```solidity
// 1. Set NFT contract address
registry.setNFTContract(giftyCardAddress);

// 2. Grant roles
registry.grantRole(registry.LINEAGE_ORACLE_ROLE(), scorerAddress);
scorer.grantRole(scorer.SCORER_ROLE(), registryAddress);

// 3. Configure scoring parameters (optional)
registry.updateScoringConfig(ScoringConfig({
    depthWeight: 3500,
    qualityWeight: 3000,
    diversityWeight: 2000,
    updateFrequency: 1 days,
    minAncestorsForScore: 1
}));
```

## Usage Examples

### Register Genealogical Relationship

```solidity
// As oracle
registry.registerGenealogicalRelation(
    childTokenId,      // New NFT
    parentTokenId,     // Parent NFT
    RelationshipType.DIRECT_DESCENDANT,
    keccak256(abi.encodePacked("ValueSplit", childTokenId, parentTokenId))
);
```

### Calculate Lineage Score

```solidity
uint256 score = scorer.calculateLineageScore(tokenId, 10);
// Returns 0-10000
```

### Create Digital Will

```solidity
address[] memory beneficiaries = new address[](2);
beneficiaries[0] = 0xAddress1;
beneficiaries[1] = 0xAddress2;

uint256[] memory shares = new uint256[](2);
shares[0] = 6000;  // 60%
shares[1] = 4000;  // 40%

digitalWill.createWill(
    tokenId,
    beneficiaries,
    shares,
    new bytes32[](0)  // Optional ZKP commitments
);
```

## Testing

```bash
# Run all tests
forge test --match-path test/genealogy/*.sol -vvv

# Run specific test contract
forge test --match-contract GenealogyRegistryTest -vvv

# Run with gas reporting
forge test --gas-report
```

## Subgraph Setup

1. Deploy contracts
2. Update `subgraph/subgraph.yaml` with deployed addresses
3. Deploy to The Graph:

```bash
graph auth https://api.thegraph.com/deploy/ $ACCESS_TOKEN
graph deploy --node https://api.thegraph.com/deploy/ --ipfs https://api.thegraph.com/ipfs/ supergifty/genealogy
```

## Frontend Integration

```javascript
import { useGenealogy, useDigitalWill } from './hooks/useGenealogy';

// Use genealogy hook
const {
  loading,
  error,
  getLineage,
  getNode,
  registerRelation,
  recalculateScore
} = useGenealogy(provider, signer, registryAddress, scorerAddress);

// Use digital will hook
const {
  createWill,
  triggerWill,
  getWill,
  hasWill
} = useDigitalWill(provider, signer, willAddress);

// Get lineage
const lineage = await getLineage(tokenId, 10);
console.log(lineage.lineageScore); // 0-10000
```

## Gas Costs (Estimated)

| Operation | Gas Cost | USD (20 gwei) |
|-----------|----------|---------------|
| Register relation | ~180,000 | ~$0.18 |
| Recalculate score | ~120,000 | ~$0.12 |
| Create will | ~250,000 | ~$0.25 |
| Trigger will | ~150,000 | ~$0.15 |
| Claim will | ~100,000 | ~$0.10 |

## Security Considerations

1. **Access Control**: Only authorized oracles can register relationships
2. **Cycle Prevention**: Prevents circular genealogical relationships
3. **Nullifier Tracking**: ZKP nullifiers prevent double-claims
4. **Contestation Period**: Time window for will disputes
5. **Update Frequency**: Limits score recalculation to prevent manipulation

## References

- **Paper**: Cavazin, T. F. (2025). "Taxonomia e Herança Digital: Um Modelo Genealógico para NFTs com Token Bound Accounts no Ecossistema GIFTY". DOI: 10.6084/m9.figshare.30272002
- **ERC-6551**: Token-Bound Accounts Standard
- **The Graph**: Decentralized indexing protocol

## License

MIT

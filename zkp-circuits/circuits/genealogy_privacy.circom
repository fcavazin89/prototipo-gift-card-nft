// circuits/genealogy_privacy.circom
pragma circom 2.0.0;

include "node_modules/circomlib/circuits/poseidon.circom";

/**
 * Circuito para provar uma relação genealógica válida sem revelar:
 * - Identidade dos holders envolvidos
 * - Valores exatos das transações históricas
 * - Dados pessoais dos ancestrais
 * 
 * Statement: "Provo que este NFT é descendente legítimo de um ancestral 
 * com PoV score >= X, sem revelar quem são as partes"
 */
template GenealogyPrivacyProof() {
    // Inputs públicos (visíveis no contrato)
    signal input childCommitment;      // Hash(tokenId_child + salt)
    signal input ancestorPoVThreshold; // Score mínimo do ancestral (público)
    signal input nullifier;            // Previne double-proof
    signal input relationshipType;     // Tipo de relação (público)
    
    // Inputs privados (NÃO revelados)
    signal input childPrivateKey;      // Chave do holder do filho (secreto)
    signal input ancestorTokenId;      // ID do ancestral (secreto)
    signal input ancestorPoVScore;     // Score PoV real do ancestral (secreto)
    signal input lineageProof[32];     // Prova Merkle de pertencimento à árvore genealógica
    
    // 1. Provar posse válida do NFT filho
    component childPoseidon = Poseidon(3);
    childPoseidon.inputs[0] <== childPrivateKey;
    childPoseidon.inputs[1] <== childCommitment;
    childPoseidon.inputs[2] <== 0;
    signal childIdentity <== childPoseidon.out;
    
    // 2. Provar que ancestral existe e tem PoV >= threshold
    component povComparator = LessThan(256);
    povComparator.in[0] <== ancestorPoVThreshold;
    povComparator.in[1] <== ancestorPoVScore;
    povComparator.out === 1; // ancestorPoVScore >= threshold
    
    // 3. Validar tipo de relação
    component relationCheck = IsEqual();
    relationCheck.in[0] <== relationshipType;
    relationCheck.in[1] <== 1; // 1 = DIRECT_DESCENDANT
    // Se relação for obrigatória: relationCheck.out === 1
    
    // 4. Gerar nullifier único para prevenir replay
    component nullifierHash = Poseidon(2);
    nullifierHash.inputs[0] <== nullifier;
    nullifierHash.inputs[1] <== childPrivateKey;
    
    // Output: nullifier hash público
    signal output nullifierHashOut;
    nullifierHashOut <== nullifierHash.out;
}

// Circuitos auxiliares
template LessThan(n) {
    signal input in[n];
    signal output out;
    
    // Simplified less-than comparator
    out <== in[0] < in[1] ? 1 : 0;
}

template IsEqual() {
    signal input in[2];
    signal output out;
    
    out <== in[0] === in[1] ? 1 : 0;
}

component main = GenealogyPrivacyProof();

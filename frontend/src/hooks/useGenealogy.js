import { useState, useEffect, useCallback } from 'react';
import { ethers } from 'ethers';

// Genealogy contract ABIs (simplified - use full ABIs in production)
const GENEALOGY_REGISTRY_ABI = [
  'function registerGenealogicalRelation(uint256 childTokenId, uint256 parentTokenId, uint8 relation, bytes32 eventSignature) external returns (bool)',
  'function recalculateLineageScore(uint256 tokenId) external',
  'function getFullLineage(uint256 tokenId, uint8 maxDepth) external view returns (tuple(uint256 rootTokenId, uint256[] ancestors, uint256 actualDepth, uint256 lineageScore, uint256 ancestralPoVAverage))',
  'function getChildren(uint256 tokenId) external view returns (uint256[])',
  'function getNode(uint256 tokenId) external view returns (uint256 parentTokenId, uint256 childrenCount, uint256 siblings_count, uint8 relation, uint256 lineageScore, uint256 bondStrength, bool isVerified, bytes32 metadataCID)',
  'function verifyNode(uint256 tokenId, bool isVerified) external',
  'event GenealogyNodeCreated(uint256 indexed tokenId, uint256 indexed parentTokenId, uint8 relation, bytes32 eventSignature, uint256 timestamp)',
  'event LineageScoreUpdated(uint256 indexed tokenId, uint256 newScore, uint256 previousScore, string reason)'
];

const LINEAGE_SCORER_ABI = [
  'function calculateLineageScore(uint256 tokenId, uint8 maxDepth) external view returns (uint256)',
  'function getAncestralPoVAverage(uint256 tokenId, uint8 maxDepth) external view returns (uint256)',
  'function getUsageDiversity(uint256 tokenId) external view returns (uint256)',
  'function updatePoVMetrics(uint256 tokenId, uint256 compositeScore, uint256 consumerUtility, uint256 merchantUtility, uint256 liquidity) external',
  'function recordRedemption(uint256 tokenId, uint256 amount, address merchant, uint8 category) external'
];

const DIGITAL_WILL_ABI = [
  'function createWill(uint256 tokenId, address[] beneficiaryAddresses, uint256[] sharePercentages, bytes32[] identityCommitments) external',
  'function triggerWillByInactivity(uint256 tokenId) external',
  'function triggerWillByOracle(uint256 tokenId, bytes oracleSignature, string reason) external',
  'function claimWill(uint256 tokenId, uint256 beneficiaryIndex, uint256 nullifier) external',
  'function cancelWill(uint256 tokenId) external',
  'function updateActivity(uint256 tokenId) external',
  'function getWill(uint256 tokenId) external view returns (tuple(uint256 tokenId, address testator, tuple(address beneficiaryAddress, uint256 sharePercentage, bool hasClaimed, uint256 claimTimestamp, bytes32 identityCommitment)[] beneficiaries, uint256 createdAt, uint256 lastActivity, uint8 status, uint256 totalShare, bytes32 eventSignature, address triggeredBy, uint256 executedAt, string executionReason))',
  'function hasWill(uint256 tokenId) external view returns (bool)',
  'event WillCreated(uint256 indexed tokenId, address indexed testator, uint256 beneficiaryCount, uint256 timestamp)',
  'event WillTriggered(uint256 indexed tokenId, address indexed testator, string reason, uint256 timestamp)'
];

export function useGenealogy(provider, signer, registryAddress, scorerAddress) {
  const [registryContract, setRegistryContract] = useState(null);
  const [scorerContract, setScorerContract] = useState(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  useEffect(() => {
    if (provider && registryAddress && scorerAddress) {
      const registry = new ethers.Contract(registryAddress, GENEALOGY_REGISTRY_ABI, signer || provider);
      const scorer = new ethers.Contract(scorerAddress, LINEAGE_SCORER_ABI, signer || provider);
      setRegistryContract(registry);
      setScorerContract(scorer);
    }
  }, [provider, signer, registryAddress, scorerAddress]);

  const registerRelation = useCallback(async (childTokenId, parentTokenId, relation, eventSignature) => {
    if (!registryContract || !signer) throw new Error('Contract not initialized');
    setLoading(true);
    try {
      const tx = await registryContract.registerGenealogicalRelation(
        childTokenId,
        parentTokenId,
        relation,
        eventSignature
      );
      const receipt = await tx.wait();
      return receipt;
    } catch (err) {
      setError(err);
      throw err;
    } finally {
      setLoading(false);
    }
  }, [registryContract, signer]);

  const getLineage = useCallback(async (tokenId, maxDepth = 10) => {
    if (!registryContract) throw new Error('Contract not initialized');
    setLoading(true);
    try {
      const lineage = await registryContract.getFullLineage(tokenId, maxDepth);
      return {
        rootTokenId: lineage.rootTokenId.toString(),
        ancestors: lineage.ancestors.map(a => a.toString()),
        actualDepth: lineage.actualDepth.toString(),
        lineageScore: lineage.lineageScore.toString(),
        ancestralPoVAverage: lineage.ancestralPoVAverage.toString()
      };
    } catch (err) {
      setError(err);
      throw err;
    } finally {
      setLoading(false);
    }
  }, [registryContract]);

  const getNode = useCallback(async (tokenId) => {
    if (!registryContract) throw new Error('Contract not initialized');
    try {
      const node = await registryContract.getNode(tokenId);
      return {
        parentTokenId: node.parentTokenId.toString(),
        childrenCount: node.childrenCount.toString(),
        siblingsCount: node.siblings_count.toString(),
        relation: node.relation,
        lineageScore: node.lineageScore.toString(),
        bondStrength: node.bondStrength.toString(),
        isVerified: node.isVerified,
        metadataCID: node.metadataCID
      };
    } catch (err) {
      setError(err);
      throw err;
    }
  }, [registryContract]);

  const getChildren = useCallback(async (tokenId) => {
    if (!registryContract) throw new Error('Contract not initialized');
    try {
      const children = await registryContract.getChildren(tokenId);
      return children.map(c => c.toString());
    } catch (err) {
      setError(err);
      throw err;
    }
  }, [registryContract]);

  const recalculateScore = useCallback(async (tokenId) => {
    if (!registryContract || !signer) throw new Error('Contract not initialized');
    setLoading(true);
    try {
      const tx = await registryContract.recalculateLineageScore(tokenId);
      const receipt = await tx.wait();
      return receipt;
    } catch (err) {
      setError(err);
      throw err;
    } finally {
      setLoading(false);
    }
  }, [registryContract, signer]);

  const calculateScore = useCallback(async (tokenId, maxDepth = 10) => {
    if (!scorerContract) throw new Error('Contract not initialized');
    try {
      const score = await scorerContract.calculateLineageScore(tokenId, maxDepth);
      return score.toString();
    } catch (err) {
      setError(err);
      throw err;
    }
  }, [scorerContract]);

  return {
    loading,
    error,
    registerRelation,
    getLineage,
    getNode,
    getChildren,
    recalculateScore,
    calculateScore
  };
}

export function useDigitalWill(provider, signer, willAddress) {
  const [willContract, setWillContract] = useState(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  useEffect(() => {
    if (provider && willAddress) {
      const will = new ethers.Contract(willAddress, DIGITAL_WILL_ABI, signer || provider);
      setWillContract(will);
    }
  }, [provider, signer, willAddress]);

  const createWill = useCallback(async (tokenId, beneficiaries, shares, commitments = []) => {
    if (!willContract || !signer) throw new Error('Contract not initialized');
    setLoading(true);
    try {
      const tx = await willContract.createWill(tokenId, beneficiaries, shares, commitments);
      const receipt = await tx.wait();
      return receipt;
    } catch (err) {
      setError(err);
      throw err;
    } finally {
      setLoading(false);
    }
  }, [willContract, signer]);

  const triggerWill = useCallback(async (tokenId) => {
    if (!willContract || !signer) throw new Error('Contract not initialized');
    setLoading(true);
    try {
      const tx = await willContract.triggerWillByInactivity(tokenId);
      const receipt = await tx.wait();
      return receipt;
    } catch (err) {
      setError(err);
      throw err;
    } finally {
      setLoading(false);
    }
  }, [willContract, signer]);

  const getWill = useCallback(async (tokenId) => {
    if (!willContract) throw new Error('Contract not initialized');
    try {
      const will = await willContract.getWill(tokenId);
      return {
        tokenId: will.tokenId.toString(),
        testator: will.testator,
        beneficiaries: will.beneficiaries,
        createdAt: will.createdAt.toString(),
        lastActivity: will.lastActivity.toString(),
        status: will.status,
        totalShare: will.totalShare.toString(),
        triggeredBy: will.triggeredBy,
        executedAt: will.executedAt.toString(),
        executionReason: will.executionReason
      };
    } catch (err) {
      setError(err);
      throw err;
    }
  }, [willContract]);

  const hasWill = useCallback(async (tokenId) => {
    if (!willContract) throw new Error('Contract not initialized');
    try {
      return await willContract.hasWill(tokenId);
    } catch (err) {
      setError(err);
      throw err;
    }
  }, [willContract]);

  const cancelWill = useCallback(async (tokenId) => {
    if (!willContract || !signer) throw new Error('Contract not initialized');
    setLoading(true);
    try {
      const tx = await willContract.cancelWill(tokenId);
      const receipt = await tx.wait();
      return receipt;
    } catch (err) {
      setError(err);
      throw err;
    } finally {
      setLoading(false);
    }
  }, [willContract, signer]);

  const updateActivity = useCallback(async (tokenId) => {
    if (!willContract || !signer) throw new Error('Contract not initialized');
    setLoading(true);
    try {
      const tx = await willContract.updateActivity(tokenId);
      const receipt = await tx.wait();
      return receipt;
    } catch (err) {
      setError(err);
      throw err;
    } finally {
      setLoading(false);
    }
  }, [willContract, signer]);

  return {
    loading,
    error,
    createWill,
    triggerWill,
    getWill,
    hasWill,
    cancelWill,
    updateActivity
  };
}

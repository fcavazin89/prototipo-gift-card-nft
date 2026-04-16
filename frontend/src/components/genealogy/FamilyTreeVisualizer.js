import React, { useState, useMemo } from 'react';
import '../../styles/GenealogyComponent.css';

const FamilyTreeVisualizer = ({ 
  rootTokenId, 
  lineageData, 
  onNodeClick,
  highlightPath 
}) => {
  const [expandedNodes, setExpandedNodes] = useState({});

  const treeNodes = useMemo(() => {
    if (!lineageData) return [];
    
    const nodes = [];
    
    // Root node
    nodes.push({
      id: rootTokenId?.toString() || '0',
      label: `Gifty #${rootTokenId || '?'}`,
      data: {
        score: lineageData.lineageScore || 0,
        type: 'root'
      },
      children: []
    });
    
    // Add ancestors
    if (lineageData.ancestors) {
      const ancestors = [...lineageData.ancestors].filter(a => a > 0);
      let currentParent = nodes[0];
      
      ancestors.forEach((ancestorId, index) => {
        const childNode = {
          id: ancestorId.toString(),
          label: `Ancestral #${ancestorId}`,
          data: {
            score: lineageData.ancestorScores?.[index] || 0,
            type: 'ancestor',
            depth: index + 1
          },
          children: []
        };
        
        currentParent.children.push(childNode);
        currentParent = childNode;
      });
    }
    
    // Add descendants
    if (lineageData.descendants) {
      lineageData.descendants.forEach(descId => {
        nodes[0].children.push({
          id: descId.toString(),
          label: `Descendant #${descId}`,
          data: {
            score: lineageData.descendantScores?.[descId] || 0,
            type: 'descendant'
          },
          children: []
        });
      });
    }
    
    return nodes;
  }, [lineageData, rootTokenId]);

  const toggleNode = (nodeId) => {
    setExpandedNodes(prev => ({
      ...prev,
      [nodeId]: !prev[nodeId]
    }));
  };

  const renderNode = (node, depth = 0) => {
    const isExpanded = expandedNodes[node.id] !== false;
    const isHighlighted = highlightPath?.includes(node.id.toString());
    
    return (
      <div key={node.id} className="tree-node" style={{ marginLeft: depth * 20 }}>
        <div 
          className={`
            genealogy-node 
            ${node.data.type === 'root' ? 'root-node' : ''}
            ${isHighlighted ? 'highlighted' : ''}
          `}
          onClick={() => onNodeClick?.(node.id)}
        >
          <div className="node-header">
            <button 
              className="expand-btn"
              onClick={(e) => {
                e.stopPropagation();
                toggleNode(node.id);
              }}
            >
              {isExpanded ? '▼' : '▶'}
            </button>
            <span className="node-label">{node.label}</span>
          </div>
          
          <div className="node-score">
            <div className="score-bar">
              <div 
                className="score-fill"
                style={{ width: `${(node.data.score / 10000) * 100}%` }}
              />
            </div>
            <span className="score-value">{node.data.score}/10000</span>
          </div>
        </div>
        
        {isExpanded && node.children.length > 0 && (
          <div className="node-children">
            {node.children.map(child => renderNode(child, depth + 1))}
          </div>
        )}
      </div>
    );
  };

  if (!lineageData) {
    return (
      <div className="family-tree-visualizer">
        <div className="empty-state">
          <p>No lineage data available</p>
          <p className="hint">Create genealogical relationships to see the family tree</p>
        </div>
      </div>
    );
  }

  return (
    <div className="family-tree-visualizer">
      <div className="tree-header">
        <h3>Digital Family Tree</h3>
        <div className="tree-stats">
          <span>Depth: {lineageData.actualDepth || 0} generations</span>
          <span>Score: {lineageData.lineageScore || 0}/10000</span>
        </div>
      </div>
      
      <div className="tree-content">
        {treeNodes.map(node => renderNode(node, 0))}
      </div>
      
      <div className="tree-legend">
        <div className="legend-item">
          <div className="legend-color root" />
          <span>Root NFT</span>
        </div>
        <div className="legend-item">
          <div className="legend-color ancestor" />
          <span>Ancestor</span>
        </div>
        <div className="legend-item">
          <div className="legend-color descendant" />
          <span>Descendant</span>
        </div>
      </div>
    </div>
  );
};

export default FamilyTreeVisualizer;

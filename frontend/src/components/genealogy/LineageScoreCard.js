import React from 'react';
import '../../styles/GenealogyComponent.css';

const LineageScoreCard = ({ tokenId, score, metrics, onRecalculate }) => {
  const getScoreLevel = (score) => {
    if (score >= 8000) return { label: 'Legendary', color: '#FFD700', emoji: '👑' };
    if (score >= 6000) return { label: 'Epic', color: '#9B59B6', emoji: '⭐' };
    if (score >= 4000) return { label: 'Rare', color: '#3498DB', emoji: '💎' };
    if (score >= 2000) return { label: 'Uncommon', color: '#2ECC71', emoji: '🌟' };
    return { label: 'Common', color: '#95A5A6', emoji: '📦' };
  };

  const level = getScoreLevel(score || 0);

  return (
    <div className="lineage-score-card">
      <div className="score-card-header">
        <div className="token-info">
          <span className="token-id">Token #{tokenId}</span>
          <span className="score-badge" style={{ backgroundColor: level.color }}>
            {level.emoji} {level.label}
          </span>
        </div>
      </div>

      <div className="score-display">
        <div className="score-circle">
          <svg viewBox="0 0 100 100" className="score-svg">
            <circle
              cx="50"
              cy="50"
              r="45"
              className="score-bg"
            />
            <circle
              cx="50"
              cy="50"
              r="45"
              className="score-progress"
              style={{ 
                strokeDasharray: `${(score / 10000) * 283} 283`,
                stroke: level.color
              }}
            />
          </svg>
          <div className="score-text">
            <span className="score-number">{score || 0}</span>
            <span className="score-max">/10000</span>
          </div>
        </div>
      </div>

      {metrics && (
        <div className="metrics-grid">
          <div className="metric-item">
            <div className="metric-label">Depth</div>
            <div className="metric-value">{metrics.depth || 0}</div>
          </div>
          <div className="metric-item">
            <div className="metric-label">Ancestral PoV</div>
            <div className="metric-value">{metrics.ancestralPoV || 0}</div>
          </div>
          <div className="metric-item">
            <div className="metric-label">Diversity</div>
            <div className="metric-value">{metrics.diversity || 0}</div>
          </div>
          <div className="metric-item">
            <div className="metric-label">Siblings</div>
            <div className="metric-value">{metrics.breadth || 0}</div>
          </div>
        </div>
      )}

      {onRecalculate && (
        <button className="recalculate-btn" onClick={onRecalculate}>
          🔄 Recalculate Score
        </button>
      )}
    </div>
  );
};

export default LineageScoreCard;

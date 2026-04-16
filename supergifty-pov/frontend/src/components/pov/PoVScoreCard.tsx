'use client'

import { Radar } from 'react-chartjs-2'
import {
  Chart as ChartJS,
  RadialLinearScale,
  PointElement,
  LineElement,
  Filler,
  Tooltip,
  Legend,
} from 'chart.js'

ChartJS.register(RadialLinearScale, PointElement, LineElement, Filler, Tooltip, Legend)

// ─── Dados mock enquanto não há integração contratual real ──────────────────
const MOCK_POV: PoVData = {
  score: 8150,
  timestamp: Date.now() / 1000,
  breakdown: { consumer: 0.88, merchant: 0.79, liquidity: 0.72, trust: 0.91, privacy: 0.65 },
  risk: 'LOW',
  fraudProbability: 0.04,
  validators: ['0xABCD...1234', '0xEF01...5678', '0x9900...ABCD'],
  isPrivate: false,
}

interface PoVData {
  score: number
  timestamp: number
  breakdown: { consumer: number; merchant: number; liquidity: number; trust: number; privacy: number }
  risk: 'LOW' | 'MEDIUM' | 'HIGH'
  fraudProbability: number
  validators: string[]
  isPrivate: boolean
}

const RISK_COLORS: Record<string, string> = {
  LOW: '#10b981',
  MEDIUM: '#f59e0b',
  HIGH: '#ef4444',
}

export function PoVScoreCard({ tokenId }: { tokenId: bigint }) {
  // TODO: substituir por hook useReadContract com ABI do PoVEngine
  const povData = MOCK_POV
  const isLoading = false

  if (isLoading) {
    return (
      <div style={cardStyle}>
        <p style={{ color: '#6b7280', textAlign: 'center' }}>Carregando score PoV...</p>
      </div>
    )
  }

  const radarData = {
    labels: ['Consumidor', 'Emissor', 'Liquidez', 'Confiança', 'Privacidade'],
    datasets: [
      {
        label: 'Score por Dimensão',
        data: [
          povData.breakdown.consumer * 100,
          povData.breakdown.merchant * 100,
          povData.breakdown.liquidity * 100,
          povData.breakdown.trust * 100,
          povData.breakdown.privacy * 100,
        ],
        backgroundColor: 'rgba(99, 102, 241, 0.15)',
        borderColor: '#6366f1',
        pointBackgroundColor: '#a78bfa',
        borderWidth: 2,
      },
    ],
  }

  const radarOptions = {
    scales: {
      r: {
        min: 0,
        max: 100,
        ticks: { color: '#6b7280', stepSize: 25 },
        grid: { color: '#1e1e35' },
        pointLabels: { color: '#d1d5db', font: { size: 12 } },
      },
    },
    plugins: { legend: { display: false } },
  }

  const riskColor = RISK_COLORS[povData.risk]
  const scoreDisplay = (povData.score / 100).toFixed(1)

  return (
    <div style={cardStyle}>
      {/* Header do card */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: '1rem' }}>
        <div>
          <p style={{ margin: 0, fontSize: '0.75rem', color: '#6b7280' }}>Token #{tokenId.toString()}</p>
          <h3 style={{ margin: '0.25rem 0 0', fontSize: '1rem', color: '#e5e7eb' }}>Proof of Value Score</h3>
        </div>
        <div style={{ textAlign: 'right' }}>
          <span style={{ fontSize: '1.75rem', fontWeight: 700, color: '#a78bfa' }}>{scoreDisplay}%</span>
          <div>
            <span style={{ fontSize: '0.7rem', padding: '2px 8px', borderRadius: '999px', background: riskColor + '22', color: riskColor, fontWeight: 600 }}>
              Risco: {povData.risk}
            </span>
          </div>
        </div>
      </div>

      {/* Gráfico Radar */}
      <Radar data={radarData} options={radarOptions} />

      {/* Probabilidade de Fraude */}
      <div style={{ marginTop: '1rem', padding: '0.75rem', background: '#1a1a2e', borderRadius: '8px' }}>
        <p style={{ margin: 0, fontSize: '0.75rem', color: '#9ca3af' }}>
          🔍 Probabilidade de Fraude Detectada
        </p>
        <div style={{ display: 'flex', alignItems: 'center', gap: '0.75rem', marginTop: '0.4rem' }}>
          <div style={{ flex: 1, height: '6px', background: '#2d2d4e', borderRadius: '999px' }}>
            <div style={{ width: `${povData.fraudProbability * 100}%`, height: '100%', background: riskColor, borderRadius: '999px', transition: 'width 0.5s' }} />
          </div>
          <span style={{ fontSize: '0.85rem', color: riskColor, fontWeight: 600 }}>
            {(povData.fraudProbability * 100).toFixed(1)}%
          </span>
        </div>
      </div>

      {/* Validadores */}
      <div style={{ marginTop: '1rem' }}>
        <p style={{ margin: '0 0 0.5rem', fontSize: '0.75rem', color: '#6b7280' }}>
          ✅ {povData.validators.length} Validadores aprovaram
        </p>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: '0.35rem' }}>
          {povData.validators.map((v, i) => (
            <span key={i} style={{ fontSize: '0.65rem', padding: '2px 6px', background: '#1e1e35', borderRadius: '4px', color: '#818cf8', fontFamily: 'monospace' }}>
              {v}
            </span>
          ))}
        </div>
      </div>

      {/* Rodapé */}
      <p style={{ marginTop: '1rem', marginBottom: 0, fontSize: '0.65rem', color: '#4b5563', textAlign: 'center' }}>
        Atualizado: {new Date(povData.timestamp * 1000).toLocaleString('pt-BR')}
      </p>
    </div>
  )
}

const cardStyle: React.CSSProperties = {
  background: '#13131f',
  border: '1px solid #1e1e35',
  borderRadius: '16px',
  padding: '1.5rem',
  boxShadow: '0 0 40px rgba(99,102,241,0.08)',
}

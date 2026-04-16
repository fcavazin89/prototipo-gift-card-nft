'use client'

import { ConnectButton } from '@rainbow-me/rainbowkit'
import { PoVScoreCard } from '@/components/pov/PoVScoreCard'

export default function HomePage() {
  // Token de demonstração (em produção, viria de seleção na carteira do usuário)
  const DEMO_TOKEN_ID = BigInt(1)

  return (
    <main style={{ minHeight: '100vh', background: '#0f0f1a', color: '#fff', fontFamily: 'Inter, sans-serif' }}>
      {/* Header */}
      <header style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '1.5rem 2rem', borderBottom: '1px solid #1e1e35' }}>
        <div>
          <h1 style={{ margin: 0, fontSize: '1.5rem', background: 'linear-gradient(90deg, #6366f1, #a78bfa)', WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent' }}>
            🎁 SuperGifty
          </h1>
          <p style={{ margin: 0, fontSize: '0.75rem', color: '#6b7280' }}>Proof of Value Protocol</p>
        </div>
        <ConnectButton />
      </header>

      {/* Hero */}
      <section style={{ textAlign: 'center', padding: '4rem 2rem 2rem' }}>
        <h2 style={{ fontSize: '2.5rem', marginBottom: '1rem' }}>
          Gift Cards como <span style={{ color: '#a78bfa' }}>Ativos Digitais</span>
        </h2>
        <p style={{ color: '#9ca3af', maxWidth: '560px', margin: '0 auto 2rem', lineHeight: '1.7' }}>
          Cada cartão-presente é um NFT com conta própria, rendimento automático
          e valor utilitário comprovado on-chain via <strong style={{ color: '#6366f1' }}>Proof of Value</strong>.
        </p>
      </section>

      {/* PoV Score Card de demonstração */}
      <section style={{ maxWidth: '480px', margin: '0 auto', padding: '0 1.5rem 4rem' }}>
        <PoVScoreCard tokenId={DEMO_TOKEN_ID} />
      </section>
    </main>
  )
}

import Link from 'next/link';

export default function HomePage() {
  return (
    <main style={{ minHeight: '100vh' }}>
      <header
        style={{
          backgroundColor: '#0F172A',
          color: '#F8F6F1',
          padding: '24px 28px',
          borderBottom: '1px solid rgba(248,246,241,0.1)',
        }}
      >
        <div
          style={{
            maxWidth: 960,
            margin: '0 auto',
            display: 'flex',
            justifyContent: 'space-between',
            alignItems: 'center',
            gap: 16,
            flexWrap: 'wrap',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
            <span
              style={{
                width: 34,
                height: 34,
                borderRadius: 10,
                backgroundColor: '#C84B31',
                display: 'inline-flex',
                alignItems: 'center',
                justifyContent: 'center',
                fontWeight: 800,
                fontSize: 16,
              }}
            >
              LS
            </span>
            <strong style={{ fontSize: 18, letterSpacing: '-0.02em' }}>LeaseSeal</strong>
          </div>
          <nav style={{ display: 'flex', gap: 20, fontSize: 14 }}>
            <Link href="/privacy" style={{ color: '#CBD5E1', textDecoration: 'none' }}>
              Privacy Policy
            </Link>
            <Link href="/terms" style={{ color: '#CBD5E1', textDecoration: 'none' }}>
              Terms
            </Link>
            <a href="/api/health" style={{ color: '#5EEAD4', textDecoration: 'none' }}>
              API Status
            </a>
          </nav>
        </div>
      </header>

      <section
        style={{
          backgroundColor: '#0F172A',
          color: '#F8F6F1',
          padding: '64px 28px 80px',
        }}
      >
        <div style={{ maxWidth: 960, margin: '0 auto' }}>
          <div
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              gap: 8,
              padding: '6px 14px',
              borderRadius: 999,
              backgroundColor: 'rgba(15,118,110,0.22)',
              border: '1px solid rgba(94,234,212,0.35)',
              color: '#5EEAD4',
              fontSize: 12,
              fontWeight: 700,
              letterSpacing: '0.06em',
              textTransform: 'uppercase',
              marginBottom: 22,
            }}
          >
            SHA-256 Cryptographic Evidence Vault
          </div>
          <h1
            style={{
              fontSize: 'clamp(34px, 5vw, 54px)',
              lineHeight: 1.08,
              letterSpacing: '-0.03em',
              margin: '0 0 20px',
              maxWidth: 740,
            }}
          >
            Never lose a security deposit to an unverified walkthrough again.
          </h1>
          <p
            style={{
              fontSize: 18,
              color: '#CBD5E1',
              maxWidth: 640,
              margin: '0 0 32px',
            }}
          >
            LeaseSeal guides tenants, landlords, and short-term hosts through room-by-room move-in
            and move-out inspections, anchors every photograph with a tamper-evident UTC server
            seal, and exports tribunal-ready PDF dossiers.
          </p>

          <form
            action="/verify/lookup"
            method="GET"
            style={{
              display: 'flex',
              gap: 10,
              flexWrap: 'wrap',
              maxWidth: 560,
            }}
          >
            <input
              name="id"
              placeholder="Verify a Seal ID (e.g. LS-2026-A1B2C3D4)"
              required
              style={{
                flex: '1 1 280px',
                padding: '14px 16px',
                borderRadius: 12,
                border: '1px solid rgba(255,255,255,0.2)',
                backgroundColor: 'rgba(255,255,255,0.06)',
                color: '#F8F6F1',
                fontSize: 15,
              }}
            />
            <button
              type="submit"
              style={{
                padding: '14px 24px',
                borderRadius: 12,
                border: 'none',
                backgroundColor: '#C84B31',
                color: '#FFFFFF',
                fontWeight: 700,
                fontSize: 15,
                cursor: 'pointer',
              }}
            >
              Verify Certificate
            </button>
          </form>
        </div>
      </section>

      <section style={{ maxWidth: 960, margin: '0 auto', padding: '56px 28px' }}>
        <div
          style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(auto-fit, minmax(250px, 1fr))',
            gap: 20,
          }}
        >
          {[
            {
              tag: '01 · CLOUD SEALED',
              title: 'Tamper-Evident UTC Proof',
              body: 'Every photograph and defect note is hashed with SHA-256 and signed with an authoritative server UTC timestamp that survives phone upgrades for years.',
            },
            {
              tag: '02 · AI CONDITION TRIAGE',
              title: 'Fair Wear vs. Damage Clarity',
              body: 'Instant AI-assisted objective descriptions calibrated to AU state RTA, California AB 2801, US state deposit laws, UK TDS, Canada, and NZ rules.',
            },
            {
              tag: '03 · ONE-TAP DOSSIER',
              title: 'Tribunal & Insurer PDF Pack',
              body: 'Export side-by-side Move-In vs Move-Out condition reports with embedded verification QR codes and jurisdiction-grounded demand or notice letters.',
            },
          ].map((card) => (
            <div
              key={card.tag}
              style={{
                backgroundColor: '#FFFFFF',
                border: '1px solid #E2DDD3',
                borderRadius: 16,
                padding: 24,
              }}
            >
              <div
                style={{
                  fontSize: 11,
                  fontWeight: 800,
                  letterSpacing: '0.08em',
                  color: '#C84B31',
                  marginBottom: 8,
                }}
              >
                {card.tag}
              </div>
              <h2 style={{ fontSize: 19, margin: '0 0 8px' }}>{card.title}</h2>
              <p style={{ margin: 0, color: '#475569', fontSize: 14.5 }}>{card.body}</p>
            </div>
          ))}
        </div>
      </section>

      <footer
        style={{
          borderTop: '1px solid #E2DDD3',
          padding: '28px',
          textAlign: 'center',
          fontSize: 13,
          color: '#64748B',
        }}
      >
        © {new Date().getFullYear()} LeaseSeal · Independent Rental Documentation Vault ·{' '}
        <Link href="/privacy" style={{ color: '#0F766E' }}>
          Privacy Policy
        </Link>{' '}
        ·{' '}
        <Link href="/terms" style={{ color: '#0F766E' }}>
          Terms of Service
        </Link>
      </footer>
    </main>
  );
}

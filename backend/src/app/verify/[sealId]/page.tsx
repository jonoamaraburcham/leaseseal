import Link from 'next/link';
import { redirect } from 'next/navigation';
import { verifySignature } from '@/lib/crypto';
import { getJsonObject } from '@/lib/storage';
import type { SealedCertificate } from '@/app/api/seal/route';

export const dynamic = 'force-dynamic';

export default async function VerifyCertificatePage({
  params,
  searchParams,
}: {
  params: Promise<{ sealId: string }>;
  searchParams: Promise<{ id?: string }>;
}) {
  const { sealId } = await params;
  const sp = await searchParams;

  if (sealId === 'lookup' && sp.id) {
    redirect(`/verify/${encodeURIComponent(sp.id.trim().toUpperCase())}`);
  }

  const cleanId = decodeURIComponent(sealId).trim().toUpperCase();
  const cert = await getJsonObject<SealedCertificate>(`certificates/${cleanId}.json`);
  const isValid = cert
    ? verifySignature(`${cert.sealId}:${cert.sealedAtUtc}:${cert.manifestHash}`, cert.serverSignature)
    : false;

  return (
    <main style={{ minHeight: '100vh', padding: '40px 20px' }}>
      <div style={{ maxWidth: 820, margin: '0 auto' }}>
        <div style={{ marginBottom: 24, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <Link href="/" style={{ textDecoration: 'none', color: '#0F172A', fontWeight: 800, fontSize: 18 }}>
            ← LeaseSeal Registry
          </Link>
          <span style={{ fontSize: 12, color: '#64748B', fontFamily: 'monospace' }}>{cleanId}</span>
        </div>

        {!cert ? (
          <div
            style={{
              backgroundColor: '#FFFFFF',
              border: '1px solid #E2DDD3',
              borderRadius: 20,
              padding: 36,
              textAlign: 'center',
            }}
          >
            <div style={{ fontSize: 13, fontWeight: 800, color: '#C84B31', letterSpacing: '0.08em' }}>
              RECORD NOT FOUND
            </div>
            <h1 style={{ margin: '10px 0 8px' }}>Certificate {cleanId} was not found</h1>
            <p style={{ color: '#475569', maxWidth: 480, margin: '0 auto 24px' }}>
              Check the Seal ID printed at the top right of your LeaseSeal PDF Condition Report and
              try again.
            </p>
            <Link
              href="/"
              style={{
                display: 'inline-block',
                padding: '12px 22px',
                borderRadius: 10,
                backgroundColor: '#0F172A',
                color: '#FFFFFF',
                textDecoration: 'none',
                fontWeight: 700,
              }}
            >
              Return to Lookup
            </Link>
          </div>
        ) : (
          <div
            style={{
              backgroundColor: '#FFFFFF',
              border: '1px solid #E2DDD3',
              borderRadius: 20,
              overflow: 'hidden',
              boxShadow: '0 12px 32px rgba(15, 23, 42, 0.06)',
            }}
          >
            <div
              style={{
                backgroundColor: '#0F172A',
                color: '#F8F6F1',
                padding: '28px 32px',
                display: 'flex',
                justifyContent: 'space-between',
                alignItems: 'center',
                flexWrap: 'wrap',
                gap: 16,
              }}
            >
              <div>
                <div
                  style={{
                    fontSize: 11,
                    fontWeight: 800,
                    letterSpacing: '0.1em',
                    color: isValid ? '#5EEAD4' : '#FCA5A5',
                    textTransform: 'uppercase',
                  }}
                >
                  {isValid ? '✓ CRYPTOGRAPHIC SIGNATURE VERIFIED' : '⚠ SIGNATURE MISMATCH'}
                </div>
                <h1 style={{ margin: '6px 0 4px', fontSize: 26 }}>{cert.propertyAddress}</h1>
                <div style={{ color: '#CBD5E1', fontSize: 14 }}>
                  {cert.phase.replace('_', ' ').toUpperCase()} CONDITION CERTIFICATE ·{' '}
                  {cert.jurisdictionLabel}
                </div>
              </div>
              <div
                style={{
                  backgroundColor: isValid ? '#0F766E' : '#C84B31',
                  padding: '10px 16px',
                  borderRadius: 12,
                  fontWeight: 800,
                  fontSize: 13,
                  letterSpacing: '0.04em',
                }}
              >
                {cert.sealId}
              </div>
            </div>

            <div style={{ padding: 32 }}>
              <div
                style={{
                  display: 'grid',
                  gridTemplateColumns: 'repeat(auto-fit, minmax(170px, 1fr))',
                  gap: 14,
                  marginBottom: 24,
                }}
              >
                {[
                  {
                    label: 'Sealed UTC Timestamp',
                    value: cert.sealedAtUtc.replace('T', ' ').replace(/\.\d+Z$/, ' UTC'),
                  },
                  { label: 'Inspector', value: `${cert.inspectorName} (${cert.inspectorRole})` },
                  { label: 'Protected Deposit', value: `${cert.currency} ${cert.depositAmount.toLocaleString()}` },
                  {
                    label: 'Evidence Logged',
                    value: `${cert.roomCount} ${cert.roomCount === 1 ? 'room' : 'rooms'} · ${cert.itemCount} ${cert.itemCount === 1 ? 'item' : 'items'} · ${cert.photoCount} ${cert.photoCount === 1 ? 'photo' : 'photos'}`,
                  },
                ].map((stat) => (
                  <div
                    key={stat.label}
                    style={{
                      backgroundColor: '#F8F6F1',
                      borderRadius: 12,
                      padding: 14,
                      border: '1px solid #EAE5DC',
                    }}
                  >
                    <div style={{ fontSize: 11, color: '#64748B', fontWeight: 700, textTransform: 'uppercase' }}>
                      {stat.label}
                    </div>
                    <div style={{ fontSize: 13.5, fontWeight: 700, marginTop: 4, overflowWrap: 'anywhere' }}>
                      {stat.value}
                    </div>
                  </div>
                ))}
              </div>

              <div
                style={{
                  backgroundColor: '#0F172A',
                  color: '#E2E8F0',
                  borderRadius: 12,
                  padding: 16,
                  fontFamily: 'monospace',
                  fontSize: 12,
                  marginBottom: 28,
                  overflowWrap: 'anywhere',
                  wordBreak: 'break-word',
                }}
              >
                <div style={{ overflowWrap: 'anywhere', wordBreak: 'break-all' }}>
                  <strong style={{ color: '#5EEAD4' }}>SHA-256 MANIFEST:</strong> {cert.manifestHash}
                </div>
                <div style={{ marginTop: 6, overflowWrap: 'anywhere', wordBreak: 'break-all' }}>
                  <strong style={{ color: '#5EEAD4' }}>HMAC-SHA256 SEAL:</strong> {cert.serverSignature}
                </div>
                <div style={{ marginTop: 6 }}>
                  <strong style={{ color: '#CBD5E1' }}>STATUTORY REF:</strong> {cert.statute}
                </div>
              </div>

              <h2 style={{ fontSize: 17, margin: '0 0 12px' }}>
                Sealed Item Register ({cert.itemDigests.length})
              </h2>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
                {cert.itemDigests.map((item, idx) => (
                  <div
                    key={`${item.room}-${item.item}-${idx}`}
                    style={{
                      border: '1px solid #E2DDD3',
                      borderRadius: 12,
                      padding: '12px 16px',
                      display: 'flex',
                      justifyContent: 'space-between',
                      alignItems: 'flex-start',
                      gap: 12,
                      flexWrap: 'wrap',
                    }}
                  >
                    <div style={{ flex: '1 1 360px' }}>
                      <div style={{ fontWeight: 700, fontSize: 14.5 }}>
                        {item.room} — {item.item}
                      </div>
                      <div style={{ fontSize: 13.5, color: '#475569', marginTop: 2 }}>
                        {item.notes || 'Documented in sealed inspection'}
                      </div>
                      {item.photoSha256 && (
                        <div style={{ fontSize: 11, fontFamily: 'monospace', color: '#0F766E', marginTop: 4 }}>
                          Photo SHA-256: {item.photoSha256.slice(0, 24)}…
                        </div>
                      )}
                    </div>
                    <span
                      style={{
                        fontSize: 11.5,
                        fontWeight: 800,
                        textTransform: 'uppercase',
                        padding: '4px 10px',
                        borderRadius: 999,
                        backgroundColor:
                          item.condition === 'damaged'
                            ? '#FEE2E2'
                            : item.condition === 'fair'
                            ? '#FEF3C7'
                            : '#DCFCE7',
                        color:
                          item.condition === 'damaged'
                            ? '#991B1B'
                            : item.condition === 'fair'
                            ? '#92400E'
                            : '#166534',
                      }}
                    >
                      {item.condition}
                    </span>
                  </div>
                ))}
              </div>
            </div>
          </div>
        )}
      </div>
    </main>
  );
}

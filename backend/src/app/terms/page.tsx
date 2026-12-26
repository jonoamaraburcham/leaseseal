import Link from 'next/link';

export default function TermsPage() {
  return (
    <main style={{ maxWidth: 780, margin: '0 auto', padding: '48px 24px' }}>
      <Link href="/" style={{ color: '#0F766E', textDecoration: 'none', fontWeight: 700 }}>
        ← Back to LeaseSeal
      </Link>
      <h1 style={{ fontSize: 34, marginTop: 18 }}>Terms of Service</h1>
      <p style={{ color: '#64748B' }}>Effective Date: December 26, 2026</p>

      <h2>1. Independent Documentation Tool</h2>
      <p>
        LeaseSeal is an independent property inspection and evidence-organization application. It
        is not affiliated with any government agency, court, or tenancy tribunal, and does not
        constitute legal advice. Statutory deadlines and fair-wear summaries are provided for
        general informational purposes; always verify current local statutes or consult a qualified
        legal advisor for legal disputes.
      </p>

      <h2>2. Subscriptions & Passes</h2>
      <p>
        LeaseSeal offers a free tier plus optional Pro subscriptions (Monthly / Annual) and
        one-time Lease Pass upgrades managed through Google Play. Subscriptions renew automatically
        unless canceled at least 24 hours before the end of the current period in Google Play
        Subscriptions.
      </p>

      <h2>3. Cryptographic Timestamp Certificates</h2>
      <p>
        Cryptographic certificates verify that a submitted inspection manifest matched its SHA-256
        hash at the recorded authoritative UTC server timestamp. Users are solely responsible for
        the accuracy and authenticity of photographs and notes they submit.
      </p>
    </main>
  );
}

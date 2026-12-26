import Link from 'next/link';

export default function PrivacyPage() {
  return (
    <main style={{ maxWidth: 780, margin: '0 auto', padding: '48px 24px' }}>
      <Link href="/" style={{ color: '#0F766E', textDecoration: 'none', fontWeight: 700 }}>
        ← Back to LeaseSeal
      </Link>
      <h1 style={{ fontSize: 34, marginTop: 18 }}>Privacy Policy</h1>
      <p style={{ color: '#64748B' }}>Effective Date: December 26, 2026</p>

      <h2>1. Data We Collect</h2>
      <p>
        LeaseSeal collects only the information necessary to preserve your rental property
        condition reports and cryptographic timestamp seals: your account email/display name (if
        you create an account), property metadata you enter, inspection notes, and photos you
        explicitly choose to capture or upload.
      </p>

      <h2>2. How Your Data Is Used</h2>
      <ul>
        <li>
          <strong>Offline-First Local Storage:</strong> All inspections work offline on your
          device and are saved locally.
        </li>
        <li>
          <strong>Cloud Vault Sync:</strong> When signed in, your vault syncs over HTTPS
          encryption so your move-in proof survives phone upgrades across multi-year leases.
        </li>
        <li>
          <strong>Cryptographic Sealing:</strong> When you tap &ldquo;Seal Report&rdquo;, a
          canonical SHA-256 digest and UTC timestamp certificate are created so you can share a
          verifiable proof link with landlords, property managers, or tribunals.
        </li>
        <li>
          <strong>Optional AI Condition Analysis:</strong> When you tap &ldquo;Analyze with
          AI&rdquo;, only that single inspection entry/photo is sent to generate an objective
          condition description and fair-wear summary. We never sell your photos or use them for
          advertising.
        </li>
      </ul>

      <h2>3. Payments & Subscriptions</h2>
      <p>
        Subscriptions and one-time Lease Passes on Android are processed securely by Google Play
        Billing via RevenueCat. LeaseSeal never sees or stores your credit card details.
      </p>

      <h2>4. Data Deletion & Export</h2>
      <p>
        You can export your complete condition dossier as a PDF or JSON archive at any time inside
        the app, or request permanent account and cloud vault deletion by emailing{' '}
        <a href="mailto:privacy@leaseseal.app" style={{ color: '#0F766E' }}>
          privacy@leaseseal.app
        </a>{' '}
        or using <strong>Settings → Delete Cloud Account</strong> in the app.
      </p>
    </main>
  );
}

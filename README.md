# LeaseSeal — Cryptographic Move-In & Security Deposit Vault

> **Never lose a security deposit to an unverified walkthrough again.**

LeaseSeal is a connected Android (Flutter) + Cloud API (Next.js + Vercel Blob) application designed for **Google Play Store monetization**. It solves a high-stakes, universally painful problem with a clear 100x ROI: helping **renters**, **small landlords (including California AB 2801 & Australian RTA compliance)**, and **short-term rental hosts (AirCover)** document property conditions room-by-room, cryptographically seal photos with an authoritative UTC server timestamp, and export tribunal-ready PDF dossiers with live QR verification certificates.

---

## Why This Niche Wins on Google Play (2026 Market Analysis)

1. **Immediate 100x ROI & Willingness to Pay**: Average security deposits/bonds are **\$2,000–\$4,000+**. Paying **\$14.99 once** (Single-Lease Pass) or **\$29.99/yr** (Pro) to protect a \$3,400 bond is an effortless impulse purchase.
2. **Regulatory Tailwinds**:
   - **California AB 2801** (effective July 2025 / 2026) legally mandates move-in, pre-repair move-out, and post-repair photographs to retain any deposit deduction — creating urgent demand from small landlords.
   - **Australian State Bond Rules** (NSW Fair Trading RBO, VIC RTBA, QLD RTA, WA Bond Administrator) give tenants strict 5–7 day entry report windows and 10–14 day return windows.
   - **UK Tenancy Deposit Schemes (TDS/DPS/MyDeposits)** & **Airbnb AirCover** require timestamped before/after photo proof.
3. **Why Connected Cloud Matters**: Leases last 1–3 years (and CA CCP §337 requires 4-year retention). Local-only camera-roll apps fail when users upgrade phones or when landlords accuse tenants of altering photo timestamps. LeaseSeal anchors every manifest with **server-side HMAC-SHA256 + authoritative UTC timestamps** and generates a **live public verification URL** embedded as a QR code inside every PDF.

---

## Monetization Architecture (RevenueCat + Google Play Billing)

| Plan | Play Store SKU | Price | Target Buyer |
|---|---|---|---|
| **Free Vault** | — | \$0 | 1 active property, 3 AI Condition Triage scans, offline walkthrough, watermarked PDF preview |
| **Single-Lease Pass** | `leaseseal_lease_pass` | **\$14.99 one-time** | Renters moving once who dislike subscriptions |
| **LeaseSeal Pro Annual** | `leaseseal_pro_annual` | **\$29.99 / yr** (7-day trial) | Multi-lease renters, landlords & property managers (Best Value) |
| **LeaseSeal Pro Monthly** | `leaseseal_pro_monthly` | **\$4.99 / mo** | Airbnb / STR hosts doing weekly turnovers |

---

## Live Production Endpoints

- **Cloud API & Certificate Portal**: `https://leaseseal-jono22.vercel.app`
- **Health Check**: `https://leaseseal-jono22.vercel.app/api/health`
- **Public Certificate Verification**: `https://leaseseal-jono22.vercel.app/verify/<SEAL_ID>`
- **Google Play Privacy Policy**: `https://leaseseal-jono22.vercel.app/privacy`
- **Terms of Service**: `https://leaseseal-jono22.vercel.app/terms`

---

## Repository Structure

```text
leaseseal/
├── app/                     # Flutter 3.50 Android (targetSdk 35) & Web app
│   ├── lib/
│   │   ├── data/            # 11-jurisdiction statutory deposit rules (AU/US/UK/CA/NZ)
│   │   ├── models/          # LeaseProperty, Room, EvidenceItem, SealedCertificateRecord
│   │   ├── screens/         # Onboarding, Vault, Room Walkthrough, Seal & PDF, Letters, Account, Paywall
│   │   ├── services/        # LeaseSealApiService, BillingService (RevenueCat), PdfReportService
│   │   ├── state/           # Offline-first VaultController with background cloud sync
│   │   └── theme/           # Warm Architectural Editorial Material 3 design system
│   └── test/                # Unit & widget test suite
├── backend/                 # Next.js 16 Cloud API + Public Verification Portal (Vercel + Vercel Blob)
├── store/                   # Play Store 512x512 icon, 1024x500 feature graphic, ASO listing copy
└── docs/                    # 10-minute Play Console & RevenueCat go-live guide
```

---

## Local Development & Building

```bash
# Run Flutter tests & static analysis
cd app
flutter pub get
flutter analyze
flutter test

# Build signed Play Store Android App Bundle (.aab)
flutter build appbundle --release \
  --dart-define=REVENUECAT_ANDROID_KEY=goog_YOUR_REVENUECAT_PUBLIC_KEY

# Build direct-install Android APK
flutter build apk --release
```

See [docs/PLAY_STORE_LAUNCH.md](docs/PLAY_STORE_LAUNCH.md) for the exact 10-minute Google Play Console + RevenueCat checklist.

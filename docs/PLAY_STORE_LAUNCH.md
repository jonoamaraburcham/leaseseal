# LeaseSeal — 10-Minute Google Play Console & RevenueCat Go-Live Guide

Everything is already built, tested, and wired to a live production backend (`https://leaseseal-jono22.vercel.app`). Complete these 5 quick steps to publish `com.leaseseal.app` to Google Play Production:

---

## Step 1: Generate Your Android Upload Keystore (1 minute)

```bash
cd app/android
keytool -genkey -v -keystore upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Create `app/android/key.properties` (already gitignored):

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=upload-keystore.jks
```

---

## Step 2: Create the App & Subscriptions in Google Play Console (3 minutes)

1. Open **Google Play Console → Create App**:
   - App name: `LeaseSeal: Deposit & Move-In`
   - Package ID: `com.leaseseal.app`
   - Privacy Policy URL: `https://leaseseal-jono22.vercel.app/privacy`
   - Upload graphics from `store/graphics/`:
     - App Icon: `store/graphics/play_store_icon_512.png`
     - Feature Graphic: `store/graphics/feature_graphic_1024x500.png`
   - Copy listing text & Data Safety answers from `store/PLAY_STORE_LISTING.md`.
2. Under **Monetize → Products**, create these 3 SKUs (matching `app/lib/services/billing_service.dart`):
   - **Subscription**: `leaseseal_pro_annual` — **\$29.99 / year** (add 7-day free trial offer)
   - **Subscription**: `leaseseal_pro_monthly` — **\$4.99 / month**
   - **One-time product**: `leaseseal_lease_pass` — **\$14.99**

---

## Step 3: Connect RevenueCat (2 minutes)

1. In **RevenueCat Dashboard**, create a new project **LeaseSeal** and add an **Android (Google Play)** app with package `com.leaseseal.app`.
2. Create Entitlement: `pro`
3. Attach products `leaseseal_pro_annual`, `leaseseal_pro_monthly`, and `leaseseal_lease_pass` to the `default` Offering and `pro` Entitlement.
4. Copy your **RevenueCat Android Public SDK Key** (`goog_...`).

---

## Step 4: (Optional) Enable Live Gemini 2.5 Flash Vision on Vercel (1 minute)

Your live Vercel backend (`leaseseal` project in team `Jono`) already runs a domain-calibrated fair-wear and statutory letter engine out-of-the-box. To upgrade `/api/analyze-condition` and `/api/generate-letter` to live **Gemini 2.5 Flash Multimodal Vision**:

1. Open **Vercel Dashboard → `leaseseal` → Settings → Environment Variables**.
2. Add `GEMINI_API_KEY` (your Google AI Studio key) for Production.
3. Click **Redeploy** — `/api/health` will immediately report `"geminiEnabled": true`.

---

## Step 5: Build & Upload the Signed Release AAB (2 minutes)

```bash
cd app
flutter build appbundle --release \
  --dart-define=REVENUECAT_ANDROID_KEY=goog_YOUR_PUBLIC_KEY
```

Upload `app/build/app/outputs/bundle/release/app-release.aab` to **Google Play Console → Testing → Internal Testing** (or Production)!

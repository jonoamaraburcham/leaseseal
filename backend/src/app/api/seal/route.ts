import { NextResponse } from 'next/server';
import {
  canonicalJson,
  extractBearerUser,
  generateSealId,
  sha256Hex,
  signPayload,
} from '@/lib/crypto';
import { getJurisdiction } from '@/lib/jurisdictions';
import { putJsonObject } from '@/lib/storage';

export interface SealedCertificate {
  sealId: string;
  sealedAtUtc: string;
  manifestHash: string;
  serverSignature: string;
  verifyUrl: string;
  propertyAddress: string;
  unitLabel?: string;
  phase: 'move_in' | 'move_out' | 'turnover';
  jurisdictionCode: string;
  jurisdictionLabel: string;
  statute: string;
  depositAmount: number;
  currency: string;
  inspectorName: string;
  inspectorRole: string;
  roomCount: number;
  itemCount: number;
  photoCount: number;
  flaggedDefectsCount: number;
  itemDigests: Array<{
    room: string;
    item: string;
    condition: string;
    notes: string;
    photoSha256?: string;
    capturedAtUtc: string;
  }>;
}

export async function OPTIONS() {
  return new NextResponse(null, { status: 204 });
}

export async function POST(request: Request) {
  try {
    const user = extractBearerUser(request);
    const body = await request.json();

    const propertyAddress = String(body.propertyAddress || '').trim();
    if (!propertyAddress) {
      return NextResponse.json({ error: 'propertyAddress is required' }, { status: 400 });
    }

    const rule = getJurisdiction(body.jurisdictionCode);
    const sealId = generateSealId();
    const sealedAtUtc = new Date().toISOString();

    const rawItems = Array.isArray(body.items) ? body.items : [];
    const itemDigests = rawItems.map((it: Record<string, unknown>) => ({
      room: String(it.room || 'General'),
      item: String(it.item || 'Surface'),
      condition: String(it.condition || 'good'),
      notes: String(it.notes || ''),
      photoSha256: it.photoSha256 ? String(it.photoSha256) : undefined,
      capturedAtUtc: String(it.capturedAtUtc || sealedAtUtc),
    }));

    const canonicalPayload = canonicalJson({
      sealId,
      sealedAtUtc,
      propertyAddress,
      unitLabel: body.unitLabel || '',
      phase: body.phase || 'move_in',
      jurisdictionCode: rule.code,
      depositAmount: Number(body.depositAmount || 0),
      inspectorUid: user?.uid || 'anonymous',
      inspectorName: String(body.inspectorName || user?.name || 'Inspector'),
      itemDigests,
    });

    const manifestHash = sha256Hex(canonicalPayload);
    const serverSignature = signPayload(`${sealId}:${sealedAtUtc}:${manifestHash}`);

    const origin =
      process.env.NEXT_PUBLIC_APP_URL ||
      (process.env.VERCEL_PROJECT_PRODUCTION_URL
        ? `https://${process.env.VERCEL_PROJECT_PRODUCTION_URL}`
        : 'https://leaseseal.vercel.app');

    const verifyUrl = `${origin}/verify/${sealId}`;

    const certificate: SealedCertificate = {
      sealId,
      sealedAtUtc,
      manifestHash,
      serverSignature,
      verifyUrl,
      propertyAddress,
      unitLabel: body.unitLabel ? String(body.unitLabel) : undefined,
      phase: body.phase || 'move_in',
      jurisdictionCode: rule.code,
      jurisdictionLabel: rule.label,
      statute: rule.statute,
      depositAmount: Number(body.depositAmount || 0),
      currency: rule.currency,
      inspectorName: String(body.inspectorName || user?.name || 'Tenant / Inspector'),
      inspectorRole: String(body.inspectorRole || 'Tenant'),
      roomCount: Number(body.roomCount || new Set(itemDigests.map((i: { room: string }) => i.room)).size),
      itemCount: itemDigests.length,
      photoCount: itemDigests.filter((i: { photoSha256?: string }) => Boolean(i.photoSha256)).length,
      flaggedDefectsCount: itemDigests.filter(
        (i: { condition: string }) => i.condition === 'damaged' || i.condition === 'fair'
      ).length,
      itemDigests,
    };

    await putJsonObject(`certificates/${sealId}.json`, certificate);

    return NextResponse.json({
      ok: true,
      certificate,
    });
  } catch (err) {
    return NextResponse.json(
      { error: 'Failed to create cryptographic seal', detail: err instanceof Error ? err.message : 'unknown' },
      { status: 500 }
    );
  }
}

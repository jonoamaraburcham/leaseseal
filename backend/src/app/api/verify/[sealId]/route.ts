import { NextResponse } from 'next/server';
import { verifySignature } from '@/lib/crypto';
import { getJsonObject } from '@/lib/storage';
import type { SealedCertificate } from '@/app/api/seal/route';

export async function OPTIONS() {
  return new NextResponse(null, { status: 204 });
}

export async function GET(
  _request: Request,
  context: { params: Promise<{ sealId: string }> }
) {
  const { sealId } = await context.params;
  const cleanId = sealId.trim().toUpperCase();
  const cert = await getJsonObject<SealedCertificate>(`certificates/${cleanId}.json`);
  if (!cert) {
    return NextResponse.json({ valid: false, error: 'Certificate not found' }, { status: 404 });
  }

  const signatureValid = verifySignature(
    `${cert.sealId}:${cert.sealedAtUtc}:${cert.manifestHash}`,
    cert.serverSignature
  );

  return NextResponse.json({
    valid: signatureValid,
    verifiedAtUtc: new Date().toISOString(),
    certificate: cert,
  });
}

import { NextResponse } from 'next/server';
import { generateStatutoryLetter } from '@/lib/gemini';

export async function OPTIONS() {
  return new NextResponse(null, { status: 204 });
}

export async function POST(request: Request) {
  try {
    const body = await request.json();
    const letter = await generateStatutoryLetter({
      letterType: body.letterType || 'tenant_demand',
      jurisdictionCode: String(body.jurisdictionCode || 'AU-NSW'),
      propertyAddress: String(body.propertyAddress || 'Rental Property'),
      tenantName: String(body.tenantName || 'Tenant'),
      landlordName: String(body.landlordName || 'Landlord / Property Manager'),
      depositAmount: Number(body.depositAmount || 0),
      claimedDeduction: body.claimedDeduction !== undefined ? Number(body.claimedDeduction) : undefined,
      leaseStartDate: String(body.leaseStartDate || new Date().toISOString().slice(0, 10)),
      leaseEndDate: body.leaseEndDate ? String(body.leaseEndDate) : undefined,
      sealId: body.sealId ? String(body.sealId) : undefined,
      manifestHash: body.manifestHash ? String(body.manifestHash) : undefined,
      verifyUrl: body.verifyUrl ? String(body.verifyUrl) : undefined,
      disputedItems: Array.isArray(body.disputedItems) ? body.disputedItems : [],
    });

    return NextResponse.json({ ok: true, letter });
  } catch (err) {
    return NextResponse.json(
      { error: 'Letter generation failed', detail: err instanceof Error ? err.message : 'unknown' },
      { status: 500 }
    );
  }
}

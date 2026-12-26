import { NextResponse } from 'next/server';
import crypto from 'crypto';
import { createSessionToken } from '@/lib/crypto';

export async function OPTIONS() {
  return new NextResponse(null, { status: 204 });
}

export async function POST(request: Request) {
  let name = 'Guest Inspector';
  try {
    const body = await request.json();
    if (body?.name && typeof body.name === 'string') {
      name = body.name.trim().slice(0, 60) || name;
    }
  } catch {
    // Allow empty body
  }

  const uid = `gst_${crypto.randomBytes(10).toString('hex')}`;
  const email = `${uid}@vault.leaseseal.app`;
  const token = createSessionToken({ uid, email, name, isGuest: true });

  return NextResponse.json({
    token,
    user: { uid, email, name, role: 'tenant', isGuest: true },
  });
}

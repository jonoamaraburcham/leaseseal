import { NextResponse } from 'next/server';
import { extractBearerUser } from '@/lib/crypto';
import { getJsonObject, putJsonObject } from '@/lib/storage';

export async function OPTIONS() {
  return new NextResponse(null, { status: 204 });
}

export async function GET(request: Request) {
  const user = extractBearerUser(request);
  if (!user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }

  const vaultKey = `vaults/${user.uid}.json`;
  const existing = await getJsonObject<Record<string, unknown>>(vaultKey);
  return NextResponse.json({
    syncedAtUtc: existing?.syncedAtUtc || null,
    vault: existing?.vault || null,
  });
}

export async function PUT(request: Request) {
  const user = extractBearerUser(request);
  if (!user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }

  try {
    const body = await request.json();
    const syncedAtUtc = new Date().toISOString();
    const vaultKey = `vaults/${user.uid}.json`;

    await putJsonObject(vaultKey, {
      uid: user.uid,
      syncedAtUtc,
      vault: body.vault ?? body,
    });

    return NextResponse.json({
      ok: true,
      syncedAtUtc,
    });
  } catch (err) {
    return NextResponse.json(
      { error: 'Vault sync failed', detail: err instanceof Error ? err.message : 'unknown' },
      { status: 500 }
    );
  }
}

import { NextResponse } from 'next/server';
import { extractBearerUser, sha256Hex } from '@/lib/crypto';
import { putBinaryPhoto } from '@/lib/storage';

export async function OPTIONS() {
  return new NextResponse(null, { status: 204 });
}

export async function POST(request: Request) {
  const user = extractBearerUser(request);
  if (!user) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }

  try {
    const body = await request.json();
    const rawBase64 = String(body.imageBase64 || '').replace(/^data:image\/\w+;base64,/, '');
    const mimeType = String(body.mimeType || 'image/jpeg');
    if (!rawBase64) {
      return NextResponse.json({ error: 'imageBase64 is required' }, { status: 400 });
    }

    const buffer = Buffer.from(rawBase64, 'base64');
    if (buffer.byteLength > 8 * 1024 * 1024) {
      return NextResponse.json({ error: 'Image exceeds 8MB limit' }, { status: 413 });
    }

    const photoHash = sha256Hex(buffer);
    const ext = mimeType.includes('png') ? 'png' : 'jpg';
    const pathname = `photos/${user.uid}/${photoHash}.${ext}`;
    const url = await putBinaryPhoto(pathname, buffer, mimeType);

    return NextResponse.json({
      ok: true,
      url,
      sha256: photoHash,
      bytes: buffer.byteLength,
      uploadedAtUtc: new Date().toISOString(),
    });
  } catch (err) {
    return NextResponse.json(
      { error: 'Photo upload failed', detail: err instanceof Error ? err.message : 'unknown' },
      { status: 500 }
    );
  }
}

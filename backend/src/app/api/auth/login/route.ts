import { NextResponse } from 'next/server';
import { createSessionToken, sha256Hex, verifyPassword } from '@/lib/crypto';
import { getJsonObject } from '@/lib/storage';

interface StoredUser {
  uid: string;
  email: string;
  name: string;
  role: string;
  salt: string;
  passwordHash: string;
  createdAt: string;
}

export async function OPTIONS() {
  return new NextResponse(null, { status: 204 });
}

export async function POST(request: Request) {
  try {
    const body = await request.json();
    const email = String(body.email || '').trim().toLowerCase();
    const password = String(body.password || '');

    if (!email || !password) {
      return NextResponse.json({ error: 'Email and password are required.' }, { status: 400 });
    }

    const emailKey = `users/${sha256Hex(email)}.json`;
    const user = await getJsonObject<StoredUser>(emailKey);
    if (!user || !verifyPassword(password, user.salt, user.passwordHash)) {
      return NextResponse.json({ error: 'Invalid email or password.' }, { status: 401 });
    }

    const token = createSessionToken({
      uid: user.uid,
      email: user.email,
      name: user.name,
      isGuest: false,
    });

    return NextResponse.json({
      token,
      user: {
        uid: user.uid,
        email: user.email,
        name: user.name,
        role: user.role,
        isGuest: false,
      },
    });
  } catch (err) {
    return NextResponse.json(
      { error: 'Sign in failed', detail: err instanceof Error ? err.message : 'unknown' },
      { status: 500 }
    );
  }
}

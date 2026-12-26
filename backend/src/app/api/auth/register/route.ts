import { NextResponse } from 'next/server';
import crypto from 'crypto';
import { createSessionToken, hashPassword, sha256Hex } from '@/lib/crypto';
import { getJsonObject, putJsonObject } from '@/lib/storage';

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
    const name = String(body.name || email.split('@')[0] || 'LeaseSeal User').trim();
    const role = String(body.role || 'tenant').trim();

    if (!email || !email.includes('@') || password.length < 6) {
      return NextResponse.json(
        { error: 'Please enter a valid email and a password of at least 6 characters.' },
        { status: 400 }
      );
    }

    const emailKey = `users/${sha256Hex(email)}.json`;
    const existing = await getJsonObject<StoredUser>(emailKey);
    if (existing) {
      return NextResponse.json({ error: 'An account with this email already exists.' }, { status: 409 });
    }

    const uid = `usr_${crypto.randomBytes(10).toString('hex')}`;
    const { salt, hash } = hashPassword(password);
    const user: StoredUser = {
      uid,
      email,
      name,
      role,
      salt,
      passwordHash: hash,
      createdAt: new Date().toISOString(),
    };

    await putJsonObject(emailKey, user);

    const token = createSessionToken({ uid, email, name, isGuest: false });
    return NextResponse.json({
      token,
      user: { uid, email, name, role, isGuest: false },
    });
  } catch (err) {
    return NextResponse.json(
      { error: 'Registration failed', detail: err instanceof Error ? err.message : 'unknown' },
      { status: 500 }
    );
  }
}

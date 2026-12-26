import { NextResponse } from 'next/server';
import { isBlobConfigured } from '@/lib/storage';

export async function GET() {
  return NextResponse.json({
    ok: true,
    service: 'leaseseal-cloud-api',
    version: '1.0.0',
    serverTimeUtc: new Date().toISOString(),
    blobStorageConnected: isBlobConfigured(),
    geminiEnabled: Boolean(process.env.GEMINI_API_KEY && !process.env.GEMINI_API_KEY.startsWith('PROXY_')),
  });
}

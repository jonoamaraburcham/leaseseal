import { put, list } from '@vercel/blob';

const memoryFallback = new Map<string, string>();

export function isBlobConfigured(): boolean {
  return Boolean(process.env.BLOB_READ_WRITE_TOKEN);
}

export async function putJsonObject(pathname: string, data: unknown): Promise<string> {
  const body = JSON.stringify(data);
  if (!isBlobConfigured()) {
    memoryFallback.set(pathname, body);
    return `memory://${pathname}`;
  }
  const result = await put(pathname, body, {
    access: 'public',
    addRandomSuffix: false,
    allowOverwrite: true,
    contentType: 'application/json',
  });
  return result.url;
}

export async function getJsonObject<T>(pathname: string): Promise<T | null> {
  if (!isBlobConfigured()) {
    const raw = memoryFallback.get(pathname);
    return raw ? (JSON.parse(raw) as T) : null;
  }
  const listed = await list({ prefix: pathname, limit: 10 });
  const exact = listed.blobs.find((b) => b.pathname === pathname);
  if (!exact) return null;
  const response = await fetch(exact.url, { cache: 'no-store' });
  if (!response.ok) return null;
  return (await response.json()) as T;
}

export async function putBinaryPhoto(
  pathname: string,
  buffer: Buffer,
  contentType = 'image/jpeg'
): Promise<string> {
  if (!isBlobConfigured()) {
    return `data:${contentType};base64,${buffer.toString('base64')}`;
  }
  const result = await put(pathname, buffer, {
    access: 'public',
    addRandomSuffix: false,
    allowOverwrite: true,
    contentType,
  });
  return result.url;
}

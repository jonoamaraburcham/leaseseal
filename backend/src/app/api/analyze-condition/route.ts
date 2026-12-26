import { NextResponse } from 'next/server';
import { analyzeCondition } from '@/lib/gemini';

export async function OPTIONS() {
  return new NextResponse(null, { status: 204 });
}

export async function POST(request: Request) {
  try {
    const body = await request.json();
    const result = await analyzeCondition({
      roomName: String(body.roomName || 'Living Room'),
      itemName: String(body.itemName || 'Walls & Paint'),
      userNotes: String(body.userNotes || ''),
      phase: body.phase === 'move_out' || body.phase === 'turnover' ? body.phase : 'move_in',
      jurisdictionCode: body.jurisdictionCode ? String(body.jurisdictionCode) : 'AU-NSW',
      imageBase64: body.imageBase64 ? String(body.imageBase64) : undefined,
      mimeType: body.mimeType ? String(body.mimeType) : 'image/jpeg',
    });

    return NextResponse.json({ ok: true, analysis: result });
  } catch (err) {
    return NextResponse.json(
      { error: 'Condition analysis failed', detail: err instanceof Error ? err.message : 'unknown' },
      { status: 500 }
    );
  }
}

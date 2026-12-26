import { getJurisdiction } from './jurisdictions';

export interface ConditionAnalysisInput {
  roomName: string;
  itemName: string;
  userNotes: string;
  phase: 'move_in' | 'move_out' | 'turnover';
  jurisdictionCode?: string;
  imageBase64?: string;
  mimeType?: string;
}

export interface ConditionAnalysisResult {
  engine: 'gemini-2.5-flash' | 'leaseseal-rules-v1';
  conditionRating: 'excellent' | 'good' | 'fair' | 'damaged';
  wearVsDamage: 'clean_pass' | 'normal_wear' | 'pre_existing_defect' | 'actionable_damage';
  severity: 'none' | 'low' | 'medium' | 'high';
  tribunalCaption: string;
  fairWearGuidance: string;
  recommendedAction: string;
  estimatedCostRange: string;
  detectedTags: string[];
}

export interface LetterGenerationInput {
  letterType: 'tenant_demand' | 'move_in_baseline' | 'landlord_itemized' | 'aircover_claim';
  jurisdictionCode: string;
  propertyAddress: string;
  tenantName: string;
  landlordName: string;
  depositAmount: number;
  claimedDeduction?: number;
  leaseStartDate: string;
  leaseEndDate?: string;
  sealId?: string;
  manifestHash?: string;
  verifyUrl?: string;
  disputedItems: Array<{
    room: string;
    item: string;
    moveInStatus: string;
    moveOutStatus: string;
    notes: string;
    estimatedCost?: number;
  }>;
}

export async function analyzeCondition(input: ConditionAnalysisInput): Promise<ConditionAnalysisResult> {
  const apiKey = process.env.GEMINI_API_KEY;
  const rule = getJurisdiction(input.jurisdictionCode);

  if (apiKey && !apiKey.startsWith('PROXY_')) {
    try {
      const prompt = `You are a neutral, certified residential property condition inspector and tenancy tribunal documentation specialist operating under ${rule.label} (${rule.statute}).
Analyze this ${input.phase.replace('_', '-')} inspection entry:
Room: ${input.roomName}
Fixture/Surface: ${input.itemName}
Inspector Notes: ${input.userNotes || 'No text note provided; inspect image carefully.'}

Return STRICT JSON only (no markdown fences) matching this exact schema:
{
  "conditionRating": "excellent" | "good" | "fair" | "damaged",
  "wearVsDamage": "clean_pass" | "normal_wear" | "pre_existing_defect" | "actionable_damage",
  "severity": "none" | "low" | "medium" | "high",
  "tribunalCaption": "Neutral, factual 1-2 sentence timestamped condition note suitable for an official Condition Report.",
  "fairWearGuidance": "1-2 sentences explaining how ${rule.label} fair-wear rules apply to this surface.",
  "recommendedAction": "Concrete next step for the user.",
  "estimatedCostRange": "e.g. $0 (Fair Wear) or $120 - $280",
  "detectedTags": ["tag1", "tag2", "tag3"]
}`;

      const parts: Array<Record<string, unknown>> = [{ text: prompt }];
      if (input.imageBase64) {
        parts.push({
          inlineData: {
            mimeType: input.mimeType || 'image/jpeg',
            data: input.imageBase64.replace(/^data:image\/\w+;base64,/, ''),
          },
        });
      }

      const resp = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${encodeURIComponent(apiKey)}`,
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            contents: [{ role: 'user', parts }],
            generationConfig: {
              temperature: 0.2,
              responseMimeType: 'application/json',
            },
          }),
        }
      );

      if (resp.ok) {
        const json = await resp.json();
        const rawText = json?.candidates?.[0]?.content?.parts?.[0]?.text;
        if (rawText) {
          const parsed = JSON.parse(rawText);
          return {
            engine: 'gemini-2.5-flash',
            conditionRating: parsed.conditionRating || 'fair',
            wearVsDamage: parsed.wearVsDamage || 'pre_existing_defect',
            severity: parsed.severity || 'low',
            tribunalCaption: parsed.tribunalCaption || input.userNotes,
            fairWearGuidance: parsed.fairWearGuidance || rule.fairWearRule,
            recommendedAction: parsed.recommendedAction || 'Retain close-up and wide-angle photos in sealed report.',
            estimatedCostRange: parsed.estimatedCostRange || '$0 - $150',
            detectedTags: Array.isArray(parsed.detectedTags) ? parsed.detectedTags.slice(0, 5) : [input.roomName],
          };
        }
      }
    } catch {
      // Fall through to deterministic domain engine
    }
  }

  return deterministicAnalyze(input);
}

function deterministicAnalyze(input: ConditionAnalysisInput): ConditionAnalysisResult {
  const rule = getJurisdiction(input.jurisdictionCode);
  const text = `${input.itemName} ${input.userNotes}`.toLowerCase();

  const severeKeywords = ['crack', 'broken', 'shatter', 'hole', 'burn', 'mold', 'mould', 'flood', 'leak', 'missing', 'gouge', 'water damage', 'bent', 'detached'];
  const wearKeywords = ['scuff', 'fade', 'hairline', 'minor mark', 'light scratch', 'wear', 'discolor', 'nail hole', 'picture hook', 'traffic'];
  const cleanKeywords = ['clean', 'intact', 'immaculate', 'good', 'no damage', 'working', 'new', 'fresh', 'spotless'];

  const hasSevere = severeKeywords.some((k) => text.includes(k));
  const hasWear = wearKeywords.some((k) => text.includes(k));
  const hasClean = cleanKeywords.some((k) => text.includes(k)) && !hasSevere && !hasWear;

  const phaseLabel =
    input.phase === 'move_in'
      ? 'Move-In Entry'
      : input.phase === 'move_out'
      ? 'Move-Out Exit'
      : 'Turnover';

  if (hasSevere) {
    const isMoveIn = input.phase === 'move_in';
    return {
      engine: 'leaseseal-rules-v1',
      conditionRating: 'damaged',
      wearVsDamage: isMoveIn ? 'pre_existing_defect' : 'actionable_damage',
      severity: 'high',
      tribunalCaption: `${phaseLabel} observation (${input.roomName} — ${input.itemName}): Visible structural or functional defect recorded (${input.userNotes.trim() || 'photo documented'}). Wide-angle context and close-up evidence sealed to establish exact baseline state.`,
      fairWearGuidance: isMoveIn
        ? `Because this defect is documented at Move-In under ${rule.statute}, the tenant is shielded from end-of-lease liability once sealed and transmitted.`
        : `Under ${rule.statute}, repair claims beyond fair wear must be substantiated by dated before/after evidence and depreciated by surface age.`,
      recommendedAction: isMoveIn
        ? 'Capture one wide-angle shot showing room position plus one close-up with a coin/key for scale, then email the sealed baseline report within 7 days.'
        : 'Compare directly against the Move-In sealed photo and attach an itemized contractor quote before deducting.',
      estimatedCostRange: '$180 – $650 (verify depreciation)',
      detectedTags: [input.roomName, input.itemName, isMoveIn ? 'Pre-Existing Defect' : 'Actionable Damage', 'Scale Photo Needed'],
    };
  }

  if (hasWear) {
    return {
      engine: 'leaseseal-rules-v1',
      conditionRating: 'fair',
      wearVsDamage: input.phase === 'move_in' ? 'pre_existing_defect' : 'normal_wear',
      severity: 'low',
      tribunalCaption: `${phaseLabel} observation (${input.roomName} — ${input.itemName}): Minor cosmetic surface wear noted (${input.userNotes.trim() || 'light marks consistent with ordinary use'}). Recorded to prevent future dispute.`,
      fairWearGuidance: `${rule.fairWearRule} Light scuffs, minor fading, and ordinary traffic wear are generally non-deductible at ${rule.tribunalName}.`,
      recommendedAction: 'Log with clear natural lighting. No repair action required; retain in sealed baseline certificate.',
      estimatedCostRange: '$0 (Likely Fair Wear & Tear)',
      detectedTags: [input.roomName, 'Cosmetic Wear', 'Fair Wear Protected'],
    };
  }

  if (hasClean || !input.userNotes.trim()) {
    return {
      engine: 'leaseseal-rules-v1',
      conditionRating: 'excellent',
      wearVsDamage: 'clean_pass',
      severity: 'none',
      tribunalCaption: `${phaseLabel} observation (${input.roomName} — ${input.itemName}): Surface and fixture verified clean, intact, and in good working order at time of cryptographic seal.`,
      fairWearGuidance: `Clean baseline verified under ${rule.label} standards. Keeping clean-state proof is just as valuable as defect photos when refuting cleaning fee claims.`,
      recommendedAction: 'Mark fixture verified and proceed to next room item.',
      estimatedCostRange: '$0',
      detectedTags: [input.roomName, 'Verified Clean', 'Baseline Intact'],
    };
  }

  return {
    engine: 'leaseseal-rules-v1',
    conditionRating: 'good',
    wearVsDamage: 'pre_existing_defect',
    severity: 'low',
    tribunalCaption: `${phaseLabel} observation (${input.roomName} — ${input.itemName}): ${input.userNotes.trim()}. Condition photographed and hash-anchored for tenancy continuity.`,
    fairWearGuidance: rule.fairWearRule,
    recommendedAction: 'Ensure both wide and close-up angles are attached before sealing the report.',
    estimatedCostRange: '$0 – $120',
    detectedTags: [input.roomName, input.itemName, 'Documented'],
  };
}

export async function generateStatutoryLetter(input: LetterGenerationInput): Promise<{
  engine: 'gemini-2.5-flash' | 'leaseseal-rules-v1';
  subject: string;
  body: string;
  statuteCitation: string;
  deadlineSummary: string;
}> {
  const rule = getJurisdiction(input.jurisdictionCode);
  const today = new Date().toISOString().slice(0, 10);
  const itemsText =
    input.disputedItems.length > 0
      ? input.disputedItems
          .map(
            (d, i) =>
              `${i + 1}. ${d.room} — ${d.item}: Move-In [${d.moveInStatus}] vs Move-Out [${d.moveOutStatus}]. Notes: ${d.notes}${
                d.estimatedCost ? ` (Claimed: ${rule.currency} ${d.estimatedCost.toFixed(2)})` : ''
              }`
          )
          .join('\n')
      : 'All inspected rooms and fixtures were documented as clean and consistent with fair wear and tear.';

  const sealBlock = input.sealId
    ? `\nCRYPTOGRAPHIC VERIFICATION RECORD\n• LeaseSeal Certificate ID: ${input.sealId}\n• SHA-256 Manifest Digest: ${input.manifestHash || 'Attached in PDF'}\n• Independent Verification URL: ${input.verifyUrl || `https://leaseseal.vercel.app/verify/${input.sealId}`}\n`
    : '';

  const apiKey = process.env.GEMINI_API_KEY;
  if (apiKey && !apiKey.startsWith('PROXY_')) {
    try {
      const prompt = `Draft a crisp, firm, polite, legally grounded ${input.letterType} letter for ${rule.label} referencing ${rule.statute} (${rule.tribunalName}, ${rule.returnDeadlineDays}-day return deadline).
Property: ${input.propertyAddress}
Tenant: ${input.tenantName}
Landlord/Agent: ${input.landlordName}
Deposit/Bond: ${rule.currency} ${input.depositAmount}
Claimed Deduction: ${input.claimedDeduction ?? 0}
Lease Start: ${input.leaseStartDate}
Lease End: ${input.leaseEndDate || 'Current'}
Items:\n${itemsText}
${sealBlock}
Return STRICT JSON: {"subject": "...", "body": "..."}. Plain text body only, professional formatting, include a brief non-legal-advice footer note is NOT needed inside the letter itself.`;

      const resp = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${encodeURIComponent(apiKey)}`,
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            contents: [{ role: 'user', parts: [{ text: prompt }] }],
            generationConfig: { temperature: 0.25, responseMimeType: 'application/json' },
          }),
        }
      );
      if (resp.ok) {
        const json = await resp.json();
        const rawText = json?.candidates?.[0]?.content?.parts?.[0]?.text;
        if (rawText) {
          const parsed = JSON.parse(rawText);
          return {
            engine: 'gemini-2.5-flash',
            subject: parsed.subject,
            body: parsed.body,
            statuteCitation: rule.statute,
            deadlineSummary: `${rule.returnDeadlineDays} days under ${rule.statute}`,
          };
        }
      }
    } catch {
      // Fallback to template
    }
  }

  if (input.letterType === 'move_in_baseline') {
    return {
      engine: 'leaseseal-rules-v1',
      subject: `Entry Condition Report & Timestamped Photo Baseline — ${input.propertyAddress}`,
      statuteCitation: rule.statute,
      deadlineSummary: rule.photoRequirementNote,
      body: `Date: ${today}
To: ${input.landlordName}
From: ${input.tenantName}
Property: ${input.propertyAddress}
Lease Commencement: ${input.leaseStartDate}

Dear ${input.landlordName},

In accordance with ${rule.statute}, please find attached my completed Entry Condition Report and cryptographically timestamped photograph baseline for ${input.propertyAddress}.

Every room, fixture, and pre-existing cosmetic mark observed at handover has been documented in detail so both parties share a clear, objective record from Day 1 of the tenancy.

SUMMARY OF DOCUMENTED PRE-EXISTING ITEMS
${itemsText}
${sealBlock}
Please confirm receipt of this report by reply email so we both retain a mutually acknowledged copy for the duration of the tenancy.

Kind regards,
${input.tenantName}`,
    };
  }

  if (input.letterType === 'landlord_itemized') {
    const deduction = input.claimedDeduction ?? 0;
    const refund = Math.max(0, input.depositAmount - deduction);
    return {
      engine: 'leaseseal-rules-v1',
      subject: `Itemized Security Deposit Disposition & Photographic Record — ${input.propertyAddress}`,
      statuteCitation: rule.statute,
      deadlineSummary: `Must be delivered within ${rule.returnDeadlineDays} days under ${rule.statute}`,
      body: `Date: ${today}
To: ${input.tenantName}
From: ${input.landlordName}
Property: ${input.propertyAddress}
Tenancy Period: ${input.leaseStartDate} to ${input.leaseEndDate || today}

Dear ${input.tenantName},

Pursuant to ${rule.statute}, enclosed is the itemized security deposit accounting and comparative Move-In / Move-Out photographic documentation for ${input.propertyAddress}.

FINANCIAL SUMMARY
• Security Deposit / Bond Held: ${rule.currency} ${input.depositAmount.toFixed(2)}
• Itemized Deductions (Beyond Fair Wear & Tear): ${rule.currency} ${deduction.toFixed(2)}
• Net Deposit Refund Payable: ${rule.currency} ${refund.toFixed(2)}

ITEMIZED CONDITION COMPARISON
${itemsText}
${sealBlock}
All original, unedited photographs and supporting invoices are preserved in the linked LeaseSeal verification record in compliance with statutory documentation requirements (${rule.photoRequirementNote}).

Sincerely,
${input.landlordName}`,
    };
  }

  if (input.letterType === 'aircover_claim') {
    return {
      engine: 'leaseseal-rules-v1',
      subject: `Short-Term Rental Damage Evidence Packet — ${input.propertyAddress}`,
      statuteCitation: 'Host Damage Protection / AirCover Evidence Standard',
      deadlineSummary: 'Submit within 14 days of guest checkout (and prior to next check-in when possible)',
      body: `Date: ${today}
Host / Manager: ${input.landlordName}
Property: ${input.propertyAddress}
Stay Checkout Date: ${input.leaseEndDate || today}
Claimed Repair / Replacement Estimate: ${rule.currency} ${(input.claimedDeduction ?? 0).toFixed(2)}

To Claims Resolution Team,

Please find attached our cryptographically sealed Pre-Arrival vs Post-Checkout photographic evidence packet documenting damage sustained during the recent stay at ${input.propertyAddress}.

DOCUMENTED DAMAGE ITEMS
${itemsText}
${sealBlock}
Every photograph was hash-anchored with an authoritative UTC timestamp immediately prior to guest arrival and upon turnover inspection.

Regards,
${input.landlordName}`,
    };
  }

  // Default: Tenant Security Deposit Return Demand Letter
  const disputed = input.claimedDeduction ?? input.depositAmount;
  return {
    engine: 'leaseseal-rules-v1',
    subject: `Formal Request for Return of Security Deposit / Bond — ${input.propertyAddress}`,
    statuteCitation: rule.statute,
    deadlineSummary: `${rule.returnDeadlineDays}-day statutory return window (${rule.tribunalName})`,
    body: `Date: ${today}
To: ${input.landlordName}
From: ${input.tenantName}
Property: ${input.propertyAddress}
Tenancy Dates: ${input.leaseStartDate} to ${input.leaseEndDate || today}
Security Deposit / Bond Held: ${rule.currency} ${input.depositAmount.toFixed(2)}

Dear ${input.landlordName},

I am writing regarding the return of my security deposit / rental bond of ${rule.currency} ${input.depositAmount.toFixed(2)} for ${input.propertyAddress}.

Under ${rule.statute}, landlords and agents are required to return the bond or provide a fully substantiated, itemized accounting within ${rule.returnDeadlineDays} days of tenancy termination, and may not deduct for fair wear and tear or pre-existing conditions.

I respectfully dispute the proposed retention of ${rule.currency} ${disputed.toFixed(2)} based on my cryptographically sealed Move-In and Move-Out Condition Reports:

EVIDENCE SUMMARY
${itemsText}
${sealBlock}
As reflected in the verified side-by-side photographic timeline above, the property was returned in clean condition consistent with its documented Move-In baseline and normal wear and tear (${rule.fairWearRule}).

Please confirm release of the full balance of ${rule.currency} ${input.depositAmount.toFixed(2)} within 5 business days. Should we be unable to resolve this amicably, I am prepared to submit this sealed photographic dossier and timestamp certificate to ${rule.tribunalName}.

Thank you for your prompt attention to this matter.

Sincerely,
${input.tenantName}`,
  };
}

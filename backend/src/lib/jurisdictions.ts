export interface JurisdictionRule {
  code: string;
  label: string;
  country: string;
  currency: string;
  returnDeadlineDays: number;
  maxDepositRule: string;
  statute: string;
  tribunalName: string;
  photoRequirementNote: string;
  fairWearRule: string;
}

export const JURISDICTIONS: Record<string, JurisdictionRule> = {
  'AU-NSW': {
    code: 'AU-NSW',
    label: 'New South Wales, Australia',
    country: 'Australia',
    currency: 'AUD',
    returnDeadlineDays: 14,
    maxDepositRule: 'Maximum 4 weeks rent (lodged with NSW Fair Trading Rental Bonds Online)',
    statute: 'Residential Tenancies Act 2010 (NSW) s.163-166',
    tribunalName: 'NCAT (NSW Civil and Administrative Tribunal)',
    photoRequirementNote: 'Landlord/agent must provide 2 copies of the ingoing condition report; tenant has 7 days to return annotated report.',
    fairWearRule: 'Tenants are not liable for fair wear and tear. Paint useful life is typically 5-7 years; carpet 8-10 years under ATO depreciation guidelines.',
  },
  'AU-VIC': {
    code: 'AU-VIC',
    label: 'Victoria, Australia',
    country: 'Australia',
    currency: 'AUD',
    returnDeadlineDays: 10,
    maxDepositRule: 'Maximum 1 month rent for properties under $900/week (lodged with RTBA)',
    statute: 'Residential Tenancies Act 1997 (VIC) s.411-419',
    tribunalName: 'VCAT (Victorian Civil and Administrative Tribunal)',
    photoRequirementNote: 'Tenant has 5 business days after move-in to review and return the Condition Report with dated photo evidence.',
    fairWearRule: 'Fair wear and tear cannot be deducted from bond. Renters can claim their bond directly with RTBA on lease end.',
  },
  'AU-QLD': {
    code: 'AU-QLD',
    label: 'Queensland, Australia',
    country: 'Australia',
    currency: 'AUD',
    returnDeadlineDays: 14,
    maxDepositRule: 'Maximum 4 weeks rent (lodged with RTA Queensland)',
    statute: 'Residential Tenancies and Rooming Accommodation Act 2008 (QLD)',
    tribunalName: 'QCAT (Queensland Civil and Administrative Tribunal)',
    photoRequirementNote: 'Form 1a Entry Condition Report must be completed and returned within 7 days of moving in.',
    fairWearRule: 'Tenants are responsible only for damage beyond fair wear and tear; lessor must substantiate claims with quotes or invoices.',
  },
  'AU-WA': {
    code: 'AU-WA',
    label: 'Western Australia',
    country: 'Australia',
    currency: 'AUD',
    returnDeadlineDays: 14,
    maxDepositRule: 'Maximum 4 weeks rent plus pet bond if applicable (lodged with Bond Administrator)',
    statute: 'Residential Tenancies Act 1987 (WA) s.27C & Schedule 1',
    tribunalName: 'Magistrates Court of Western Australia',
    photoRequirementNote: 'Property Condition Report (Form 1) must be provided within 7 days; tenant has 7 days to note disagreements.',
    fairWearRule: 'Reasonable wear and tear is excluded from tenant liability.',
  },
  'US-CA': {
    code: 'US-CA',
    label: 'California, USA (AB 2801)',
    country: 'United States',
    currency: 'USD',
    returnDeadlineDays: 21,
    maxDepositRule: 'Maximum 1 month rent (AB 12 effective July 2024; 2 months for qualifying small landlords)',
    statute: 'California Civil Code § 1950.5 & AB 2801 (2025/2026 Photo Mandate)',
    tribunalName: 'California Small Claims Court',
    photoRequirementNote: 'MANDATORY under AB 2801: Landlords must take move-in photos (tenancies starting on/after July 1, 2025), pre-repair move-out photos, and post-repair photos to legally retain any deduction.',
    fairWearRule: 'Ordinary wear and tear cannot be deducted. Bad-faith retention exposes landlord to up to 2x statutory damages plus actual deposit.',
  },
  'US-NY': {
    code: 'US-NY',
    label: 'New York, USA',
    country: 'United States',
    currency: 'USD',
    returnDeadlineDays: 14,
    maxDepositRule: 'Maximum 1 month rent (HSTPA 2019)',
    statute: 'New York General Obligations Law § 7-108',
    tribunalName: 'New York Small Claims Court',
    photoRequirementNote: 'Landlord must offer an initial walkthrough inspection and provide an itemized statement within 14 days or forfeit ALL right to retain any portion of the deposit.',
    fairWearRule: 'Normal wear and tear is strictly excluded; willful non-compliance carries up to 2x punitive damages.',
  },
  'US-TX': {
    code: 'US-TX',
    label: 'Texas, USA',
    country: 'United States',
    currency: 'USD',
    returnDeadlineDays: 30,
    maxDepositRule: 'No statutory cap; refund clock starts once tenant provides forwarding address in writing',
    statute: 'Texas Property Code §§ 92.103-92.109',
    tribunalName: 'Texas Justice Court (Small Claims)',
    photoRequirementNote: 'Keep timestamped move-in and move-out photos alongside written proof of forwarding address delivery.',
    fairWearRule: 'Normal wear and tear cannot be deducted. Bad-faith retention carries $100 + 3x wrongfully withheld portion + attorney fees.',
  },
  'US-WA': {
    code: 'US-WA',
    label: 'Washington, USA',
    country: 'United States',
    currency: 'USD',
    returnDeadlineDays: 30,
    maxDepositRule: 'Requires written move-in checklist signed by both parties to collect any deposit',
    statute: 'RCW 59.18.260 & RCW 59.18.280',
    tribunalName: 'Washington Small Claims Court',
    photoRequirementNote: 'A written checklist describing exact unit condition at move-in is legally required to withhold deposit funds.',
    fairWearRule: 'Landlords must provide itemized invoices/estimates within 30 days and cannot deduct for ordinary wear resulting from ordinary use.',
  },
  'UK-EW': {
    code: 'UK-EW',
    label: 'England & Wales, UK',
    country: 'United Kingdom',
    currency: 'GBP',
    returnDeadlineDays: 10,
    maxDepositRule: 'Maximum 5 weeks rent (protected in DPS, MyDeposits, or TDS within 30 days)',
    statute: 'Housing Act 2004 & Tenant Fees Act 2019',
    tribunalName: 'TDS / DPS / MyDeposits Alternative Dispute Resolution (ADR)',
    photoRequirementNote: 'Check-in and check-out inventories with dated, high-resolution photos are the primary evidence accepted by ADR adjudicators.',
    fairWearRule: 'Betterment is prohibited; landlords cannot charge new-for-old replacement and must apportion for age and fair wear and tear.',
  },
  'CA-ON': {
    code: 'CA-ON',
    label: 'Ontario, Canada',
    country: 'Canada',
    currency: 'CAD',
    returnDeadlineDays: 14,
    maxDepositRule: 'Damage deposits are illegal in Ontario; only Last Month Rent (LMR) and refundable key deposit allowed',
    statute: 'Residential Tenancies Act, 2006 (Ontario)',
    tribunalName: 'Landlord and Tenant Board (LTB)',
    photoRequirementNote: 'Timestamped move-in/out photos protect tenants against post-tenancy L10 damage claims at the LTB.',
    fairWearRule: 'Tenants are only liable for wilful or negligent undue damage, never ordinary wear and tear.',
  },
  'NZ-ALL': {
    code: 'NZ-ALL',
    label: 'New Zealand',
    country: 'New Zealand',
    currency: 'NZD',
    returnDeadlineDays: 10,
    maxDepositRule: 'Maximum 4 weeks rent (lodged with Tenancy Services within 23 working days)',
    statute: 'Residential Tenancies Act 1986 (NZ)',
    tribunalName: 'Tenancy Tribunal (New Zealand)',
    photoRequirementNote: 'Property Inspection Report with dated photographs at tenancy start and end is strongly weighted by the Tenancy Tribunal.',
    fairWearRule: 'Tenants are not responsible for fair wear and tear or accidental damage beyond the statutory excess limit.',
  },
};

export function getJurisdiction(code?: string): JurisdictionRule {
  if (code && JURISDICTIONS[code]) {
    return JURISDICTIONS[code];
  }
  return JURISDICTIONS['AU-NSW'];
}

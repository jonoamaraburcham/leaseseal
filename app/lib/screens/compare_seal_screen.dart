import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../data/jurisdictions.dart';
import '../models/lease_models.dart';
import '../services/pdf_report_service.dart';
import '../state/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'paywall_sheet.dart';

class CompareSealScreen extends StatefulWidget {
  final VaultController controller;
  const CompareSealScreen({super.key, required this.controller});

  @override
  State<CompareSealScreen> createState() => _CompareSealScreenState();
}

class _CompareSealScreenState extends State<CompareSealScreen> {
  bool _sealing = false;
  bool _exportingPdf = false;

  Future<void> _applySeal() async {
    setState(() => _sealing = true);
    try {
      final cert = await widget.controller.sealActiveProperty();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: LeaseSealColors.emerald,
            behavior: SnackBarBehavior.floating,
            content: Text(
              cert.isServerVerified
                  ? 'Cryptographic UTC Seal Issued: ${cert.sealId}'
                  : 'Offline Seal Created (${cert.sealId}) — will verify on sync',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Seal error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _sealing = false);
    }
  }

  Future<void> _exportPdf(LeaseProperty prop) async {
    setState(() => _exportingPdf = true);
    try {
      final bytes = await PdfReportService.buildConditionReportPdf(
        property: prop,
        certificate: prop.latestCertificate,
        isPro: widget.controller.billing.isPro,
      );
      final safeName = prop.address.replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_');
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'LeaseSeal_${safeName}_Report.pdf',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF generation error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exportingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prop = widget.controller.activeProperty;
    if (prop == null) return const Center(child: Text('No active property'));

    final rule = jurisdictionByCode(prop.jurisdictionCode);
    final latestCert = prop.latestCertificate;
    final utcFmt = DateFormat('d MMM yyyy · HH:mm UTC');

    final allItems = prop.rooms
        .expand((r) => r.items.map((i) => (room: r.name, item: i)))
        .toList();
    final disputedTotal = allItems.fold<double>(
      0,
      (sum, entry) => sum + (entry.item.claimedDeduction ?? 0),
    );

    return CustomScrollView(
      slivers: [
        const SliverAppBar(
          floating: true,
          titleSpacing: 20,
          title: Text('Seal & Compare'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 100),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Cryptographic Seal Hero Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: LeaseSealColors.obsidian,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        WaxSealBadge(size: 50, verified: latestCert != null),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                latestCert != null
                                    ? 'CLOUD SEAL ACTIVE · ${latestCert.sealId}'
                                    : 'READY TO SEAL EVIDENCE',
                                style: LeaseSealTheme.mono(
                                  size: 11,
                                  color: latestCert != null
                                      ? const Color(0xFF5EEAD4)
                                      : const Color(0xFFFBBF24),
                                  weight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                latestCert != null
                                    ? utcFmt.format(latestCert.sealedAtUtc.toUtc())
                                    : 'Anchor your walkthrough with an authoritative UTC timestamp.',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (latestCert != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: LeaseSealColors.midnight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SHA-256: ${latestCert.manifestHash}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: LeaseSealTheme.mono(
                                size: 10.5,
                                color: const Color(0xFF5EEAD4),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Verify: ${latestCert.verifyUrl}',
                              style: LeaseSealTheme.mono(
                                size: 10.5,
                                color: const Color(0xFFCBD5E1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: LeaseSealColors.waxRed,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: _sealing ? null : _applySeal,
                            icon: _sealing
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.verified_user_rounded, size: 18),
                            label: Text(_sealing ? 'Sealing…' : 'Apply UTC Seal'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: LeaseSealColors.emerald,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: _exportingPdf ? null : () => _exportPdf(prop),
                            icon: _exportingPdf
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.picture_as_pdf_rounded, size: 18),
                            label: Text(_exportingPdf ? 'Building…' : 'Export PDF'),
                          ),
                        ),
                      ],
                    ),
                    if (latestCert != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                              ),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: latestCert.verifyUrl));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Verification link copied to clipboard.'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.copy_rounded, size: 16),
                              label: const Text('Copy Proof Link'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                              ),
                              onPressed: () {
                                Share.share(
                                  'LeaseSeal Cryptographic Condition Certificate (${latestCert.sealId}) '
                                  'for ${prop.address}:\n${latestCert.verifyUrl}',
                                );
                              },
                              icon: const Icon(Icons.share_rounded, size: 16),
                              label: const Text('Share Seal'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (!widget.controller.billing.isPro)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Card(
                    color: LeaseSealColors.waxRedLight,
                    child: ListTile(
                      leading: const Icon(Icons.workspace_premium_rounded,
                          color: LeaseSealColors.waxRed),
                      title: const Text(
                        'Remove PDF Watermark & Unlock 5-Year Cloud Archive',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                      ),
                      subtitle: const Text(
                        r'LeaseSeal Pro or $14.99 Single-Lease Pass protects your deposit for less than 1% of its value.',
                        style: TextStyle(fontSize: 12),
                      ),
                      trailing: TextButton(
                        onPressed: () => showPaywallSheet(context, billing: widget.controller.billing),
                        child: const Text('Upgrade', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ),
                ),

              // Deposit Dispute Exposure Summary
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'DISPUTED DEDUCTIONS DEFENDED',
                              style: LeaseSealTheme.mono(
                                size: 10.5,
                                color: LeaseSealColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${rule.currencySymbol}${disputedTotal.toStringAsFixed(0)} of ${rule.currencySymbol}${prop.depositAmount.toStringAsFixed(0)} bond',
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Pre-existing move-in evidence neutralizes unjustified deductions.',
                              style: TextStyle(fontSize: 12.5, color: LeaseSealColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                'Move-In vs Move-Out Matrix',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 10),

              for (final entry in allItems)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${entry.room} · ${entry.item.name}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              if ((entry.item.claimedDeduction ?? 0) > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: LeaseSealColors.crimsonLight,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'Claim: ${rule.currencySymbol}${entry.item.claimedDeduction!.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      color: LeaseSealColors.crimson,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'MOVE-IN',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: LeaseSealColors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    ConditionPill(rating: entry.item.moveInRating, compact: true),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_rounded,
                                  size: 16, color: LeaseSealColors.textMuted),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'MOVE-OUT',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: LeaseSealColors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    if (entry.item.moveOutRating != null)
                                      ConditionPill(
                                        rating: entry.item.moveOutRating!,
                                        compact: true,
                                      )
                                    else
                                      const Text(
                                        'Pending exit walk',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: LeaseSealColors.textMuted,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (entry.item.moveInNotes.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Entry: ${entry.item.moveInNotes}',
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

              if (prop.certificates.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Issued Seal History (${prop.certificates.length})',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                for (final cert in prop.certificates)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        leading: WaxSealBadge(size: 36, verified: cert.isServerVerified),
                        title: Text(
                          '${cert.sealId} · ${cert.phase.label}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                        ),
                        subtitle: Text(
                          '${utcFmt.format(cert.sealedAtUtc.toUtc())} · ${cert.itemCount} items',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: cert.verifyUrl));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Verification link copied.')),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

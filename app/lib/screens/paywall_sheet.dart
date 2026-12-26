import 'package:flutter/material.dart';
import '../services/billing_service.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

Future<void> showPaywallSheet(
  BuildContext context, {
  required BillingService billing,
  String? triggerReason,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: LeaseSealColors.alabaster,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => _PaywallContent(
      billing: billing,
      triggerReason: triggerReason,
    ),
  );
}

class _PaywallContent extends StatefulWidget {
  final BillingService billing;
  final String? triggerReason;

  const _PaywallContent({required this.billing, this.triggerReason});

  @override
  State<_PaywallContent> createState() => _PaywallContentState();
}

class _PaywallContentState extends State<_PaywallContent> {
  String _selectedProductId = BillingService.productAnnual;

  Future<void> _buy() async {
    final result = await widget.billing.purchasePlan(_selectedProductId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: result.success ? LeaseSealColors.emerald : LeaseSealColors.crimson,
        behavior: SnackBarBehavior.floating,
      ),
    );
    if (result.success) Navigator.of(context).pop();
  }

  Future<void> _restore() async {
    final res = await widget.billing.restorePurchases();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res.message), behavior: SnackBarBehavior.floating),
    );
    if (res.restored) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.billing,
      builder: (context, _) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.88,
          maxChildSize: 0.94,
          minChildSize: 0.65,
          builder: (ctx, scrollController) => SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: LeaseSealColors.sandBorder,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const WaxSealBadge(size: 46),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LEASESEAL PRO',
                            style: LeaseSealTheme.mono(
                              size: 11,
                              color: LeaseSealColors.waxRed,
                              weight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Protect a \$3,000+ deposit for pennies a day.',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (widget.triggerReason != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: LeaseSealColors.amberLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.triggerReason!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: LeaseSealColors.amber,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),

                _benefitRow('Unlimited properties, rooms & high-res SHA-256 photo vault'),
                _benefitRow('5-year encrypted cloud backup (survives phone upgrades)'),
                _benefitRow('Unlimited AI Condition & Fair-Wear Triage scans'),
                _benefitRow('Clean, watermark-free tribunal PDF dossiers with live QR seal'),
                _benefitRow('Jurisdiction-specific Demand & AB 2801 Notice Letter Studio'),
                const SizedBox(height: 18),

                for (final plan in widget.billing.plans)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () => setState(() => _selectedProductId = plan.productId),
                      borderRadius: BorderRadius.circular(16),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _selectedProductId == plan.productId
                              ? LeaseSealColors.obsidian
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _selectedProductId == plan.productId
                                ? LeaseSealColors.waxRed
                                : LeaseSealColors.sandBorder,
                            width: _selectedProductId == plan.productId ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (plan.badge != null)
                                    Container(
                                      margin: const EdgeInsets.only(bottom: 6),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: LeaseSealColors.waxRed,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        plan.badge!,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                    ),
                                  Text(
                                    plan.title,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                      color: _selectedProductId == plan.productId
                                          ? Colors.white
                                          : LeaseSealColors.obsidian,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    plan.subtitle,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: _selectedProductId == plan.productId
                                          ? const Color(0xFFCBD5E1)
                                          : LeaseSealColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  plan.priceLabel,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: _selectedProductId == plan.productId
                                        ? const Color(0xFF5EEAD4)
                                        : LeaseSealColors.obsidian,
                                  ),
                                ),
                                Text(
                                  plan.periodLabel,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: _selectedProductId == plan.productId
                                        ? const Color(0xFF94A3B8)
                                        : LeaseSealColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: LeaseSealColors.waxRed,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: widget.billing.isBusy ? null : _buy,
                    child: widget.billing.isBusy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Continue & Unlock LeaseSeal Pro'),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: TextButton(
                    onPressed: widget.billing.isBusy ? null : _restore,
                    child: const Text('Restore Google Play Purchases'),
                  ),
                ),
                const Text(
                  'Processed securely via Google Play Billing & RevenueCat. Cancel subscriptions anytime in Google Play Store settings at least 24 hours before renewal.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: LeaseSealColors.textMuted),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _benefitRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_rounded, color: LeaseSealColors.emerald, size: 18),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

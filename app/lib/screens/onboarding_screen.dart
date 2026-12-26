import 'package:flutter/material.dart';
import '../data/jurisdictions.dart';
import '../state/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  final VaultController controller;
  const OnboardingScreen({super.key, required this.controller});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String _selectedRole = 'tenant';
  String _selectedJurisdiction = 'AU-NSW';
  final _nameCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    setState(() => _submitting = true);
    await widget.controller.completeOnboarding(
      name: _nameCtrl.text.trim(),
      role: _selectedRole,
      jurisdictionCode: _selectedJurisdiction,
    );
    if (mounted) setState(() => _submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    final rule = jurisdictionByCode(_selectedJurisdiction);

    return Scaffold(
      backgroundColor: LeaseSealColors.obsidian,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const WaxSealBadge(size: 46),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'LeaseSeal',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      Text(
                        'CRYPTOGRAPHIC CONDITION VAULT',
                        style: LeaseSealTheme.mono(
                          size: 10,
                          color: const Color(0xFF5EEAD4),
                          weight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                'Protect your bond from Day 1.',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: LeaseSealColors.alabaster,
                      fontSize: 32,
                      height: 1.12,
                    ),
              ),
              const SizedBox(height: 12),
              Text(
                'Walk through room by room, anchor every photo with a tamper-evident SHA-256 UTC cloud seal, and export tribunal-ready PDF proof when your lease ends.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFFCBD5E1),
                      fontSize: 14.5,
                    ),
              ),
              const SizedBox(height: 28),

              // Setup Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: LeaseSealColors.alabaster,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WHO ARE YOU PROTECTING?',
                      style: LeaseSealTheme.mono(
                        size: 11,
                        color: LeaseSealColors.waxRed,
                        weight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _roleTile(
                      id: 'tenant',
                      icon: Icons.key_rounded,
                      title: 'Tenant / Renter',
                      subtitle: 'Document pre-existing defects so you get 100% of your bond back.',
                    ),
                    const SizedBox(height: 8),
                    _roleTile(
                      id: 'landlord',
                      icon: Icons.apartment_rounded,
                      title: 'Landlord / Property Manager',
                      subtitle: 'Compliant move-in/move-out photo records (incl. CA AB 2801 & AU RTA).',
                    ),
                    const SizedBox(height: 8),
                    _roleTile(
                      id: 'host',
                      icon: Icons.luggage_rounded,
                      title: 'Airbnb / Short-Term Host',
                      subtitle: 'Fast pre-arrival vs checkout photo proof for AirCover damage claims.',
                    ),
                    const SizedBox(height: 18),

                    Text(
                      'YOUR JURISDICTION',
                      style: LeaseSealTheme.mono(
                        size: 11,
                        color: LeaseSealColors.textMuted,
                        weight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedJurisdiction,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.gavel_rounded, size: 20),
                      ),
                      items: kJurisdictions
                          .map((j) => DropdownMenuItem(
                                value: j.code,
                                child: Text(j.label, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedJurisdiction = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: LeaseSealColors.emeraldLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.verified_outlined,
                              color: LeaseSealColors.emerald, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${rule.returnDeadlineDays}-day return rule · ${rule.statute}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: LeaseSealColors.emerald,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Your Full Name',
                        hintText: 'e.g. Alex Mercer',
                        helperText: 'Printed on your sealed Condition Reports',
                        prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: LeaseSealColors.waxRed,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: _submitting ? null : _finish,
                        icon: _submitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.lock_open_rounded),
                        label: Text(
                          _submitting ? 'Opening Your Vault…' : 'Open My Deposit Vault',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Text(
                  'Works 100% offline in empty apartments · Syncs automatically to cloud',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleTile({
    required String id,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final selected = _selectedRole == id;
    return InkWell(
      onTap: () => setState(() => _selectedRole = id),
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? Colors.white : LeaseSealColors.subtleBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? LeaseSealColors.waxRed : LeaseSealColors.sandBorder,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: selected ? LeaseSealColors.waxRedLight : Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: selected ? LeaseSealColors.waxRed : LeaseSealColors.textSecondary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: LeaseSealColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: LeaseSealColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? LeaseSealColors.waxRed : LeaseSealColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

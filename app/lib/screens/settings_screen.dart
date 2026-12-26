import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../state/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'paywall_sheet.dart';

class SettingsScreen extends StatefulWidget {
  final VaultController controller;
  const SettingsScreen({super.key, required this.controller});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _openAuthSheet({required bool isRegister}) async {
    final nameCtrl = TextEditingController(text: widget.controller.user?.name ?? '');
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    bool busy = false;
    String? error;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LeaseSealColors.alabaster,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isRegister ? 'Create Cloud Vault Account' : 'Sign In to Cloud Vault',
                style: Theme.of(ctx).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              const Text(
                'Keep your move-in photos safely synced for 1–5 years across phone upgrades.',
                style: TextStyle(fontSize: 13, color: LeaseSealColors.textSecondary),
              ),
              const SizedBox(height: 14),
              if (isRegister) ...[
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 10),
              ],
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email Address'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password (min 6 chars)'),
              ),
              if (error != null) ...[
                const SizedBox(height: 10),
                Text(error!, style: const TextStyle(color: LeaseSealColors.crimson, fontSize: 12.5)),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: LeaseSealColors.waxRed),
                  onPressed: busy
                      ? null
                      : () async {
                          setModalState(() {
                            busy = true;
                            error = null;
                          });
                          try {
                            if (isRegister) {
                              await widget.controller.registerWithEmail(
                                nameCtrl.text.trim(),
                                emailCtrl.text.trim(),
                                passCtrl.text,
                              );
                            } else {
                              await widget.controller.signInWithEmail(
                                emailCtrl.text.trim(),
                                passCtrl.text,
                              );
                            }
                            if (ctx.mounted) Navigator.pop(ctx);
                          } catch (e) {
                            setModalState(() {
                              error = e.toString().replaceFirst('Exception: ', '');
                              busy = false;
                            });
                          }
                        },
                  child: Text(
                    busy
                        ? 'Connecting…'
                        : isRegister
                            ? 'Save & Encrypt Cloud Account'
                            : 'Sign In & Restore Vault',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.controller.user;
    final billing = widget.controller.billing;
    final health = widget.controller.cloudHealth;
    final timeFmt = DateFormat('d MMM · HH:mm UTC');

    return CustomScrollView(
      slivers: [
        const SliverAppBar(
          floating: true,
          titleSpacing: 20,
          title: Text('Account & Pro'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 100),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Pro Membership Banner
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: LeaseSealColors.obsidian,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    WaxSealBadge(size: 48, verified: billing.isPro),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            billing.isPro ? 'LEASESEAL PRO ACTIVE' : 'FREE VAULT TIER',
                            style: LeaseSealTheme.mono(
                              size: 11,
                              color: billing.isPro
                                  ? const Color(0xFF5EEAD4)
                                  : const Color(0xFFFBBF24),
                              weight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            billing.isPro
                                ? 'Unlimited properties, AI scans & watermark-free PDFs unlocked.'
                                : '${billing.remainingFreeAiScans} free AI triage scans remaining · 1 property limit',
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            billing.isPro ? LeaseSealColors.emerald : LeaseSealColors.waxRed,
                      ),
                      onPressed: () => showPaywallSheet(context, billing: billing),
                      child: Text(billing.isPro ? 'Plans' : 'Upgrade'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Cloud Vault Account Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.cloud_done_rounded, color: LeaseSealColors.emerald),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.isGuest == false
                                      ? user!.email
                                      : 'Anonymous Cloud Session',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  widget.controller.lastSyncedUtc != null
                                      ? 'Last synced ${timeFmt.format(widget.controller.lastSyncedUtc!.toUtc())}'
                                      : 'Waiting to sync with Sydney Cloud Vault',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: LeaseSealColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          CloudSyncPill(
                            status: widget.controller.syncStatus,
                            onTap: () => widget.controller.syncNow(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              onPressed: () => _openAuthSheet(isRegister: true),
                              child: const Text('Save with Email'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _openAuthSheet(isRegister: false),
                              child: const Text('Sign In'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Connected Backend Status Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CONNECTED CLOUD INFRASTRUCTURE',
                        style: LeaseSealTheme.mono(
                          size: 10.5,
                          color: LeaseSealColors.textMuted,
                          weight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _statusRow('Cloud API', LeaseSealApiService.baseUrl),
                      _statusRow(
                        'Blob Vault Storage',
                        health?.blobStorageConnected == true ? 'Connected (Sydney)' : 'Standby',
                      ),
                      _statusRow(
                        'Play Billing (RevenueCat)',
                        billing.isSdkConfigured ? 'Live Play Store SDK' : 'Sandbox Preview Ready',
                      ),
                      _statusRow('Privacy Policy', '${LeaseSealApiService.baseUrl}/privacy'),
                      _statusRow('Terms of Service', '${LeaseSealApiService.baseUrl}/terms'),
                    ],
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _statusRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: LeaseSealColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: LeaseSealTheme.mono(size: 11.5, color: LeaseSealColors.obsidian),
            ),
          ),
        ],
      ),
    );
  }
}

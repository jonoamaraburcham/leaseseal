import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../data/jurisdictions.dart';
import '../models/lease_models.dart';
import '../state/vault_controller.dart';
import '../theme/app_theme.dart';

class LetterStudioScreen extends StatefulWidget {
  final VaultController controller;
  const LetterStudioScreen({super.key, required this.controller});

  @override
  State<LetterStudioScreen> createState() => _LetterStudioScreenState();
}

class _LetterStudioScreenState extends State<LetterStudioScreen> {
  String _selectedType = 'tenant_demand';
  bool _loading = false;
  GeneratedLetter? _generated;
  final _subjectCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    setState(() => _loading = true);
    try {
      final result = await widget.controller.generateDisputeLetter(
        letterType: _selectedType,
      );
      setState(() {
        _generated = result;
        _subjectCtrl.text = result.subject;
        _bodyCtrl.text = result.body;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not generate letter: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prop = widget.controller.activeProperty;
    if (prop == null) return const Center(child: Text('No active property'));
    final rule = jurisdictionByCode(prop.jurisdictionCode);

    return CustomScrollView(
      slivers: [
        const SliverAppBar(
          floating: true,
          titleSpacing: 20,
          title: Text('Dispute & Notice Studio'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 100),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Card(
                color: LeaseSealColors.obsidian,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'STATUTORY LETTER ENGINE · ${rule.shortLabel}',
                        style: LeaseSealTheme.mono(
                          size: 10.5,
                          color: const Color(0xFF5EEAD4),
                          weight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Draft law-referenced correspondence backed by your sealed evidence.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Automatically cites ${rule.statute}, embeds your Seal ID & SHA-256 digest, and lists pre-existing baseline items.',
                        style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _typeChip('tenant_demand', 'Deposit Return Demand', Icons.shield_rounded),
                  _typeChip('move_in_baseline', 'Day-1 Move-In Email', Icons.mark_email_read_rounded),
                  _typeChip('landlord_itemized', 'Landlord Itemized Notice', Icons.receipt_long_rounded),
                  _typeChip('aircover_claim', 'AirCover / STR Claim', Icons.luggage_rounded),
                ],
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: LeaseSealColors.waxRed,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onPressed: _loading ? null : _generate,
                  icon: _loading
                      ? const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.auto_awesome_rounded, size: 19),
                  label: Text(
                    _loading
                        ? 'Drafting with ${rule.shortLabel} Statutes…'
                        : 'Generate Jurisdiction Letter',
                  ),
                ),
              ),

              if (_generated != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: LeaseSealColors.emeraldLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.gavel_rounded, size: 18, color: LeaseSealColors.emerald),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${_generated!.statuteCitation}\n${_generated!.deadlineSummary}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: LeaseSealColors.emerald,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _subjectCtrl,
                  decoration: const InputDecoration(labelText: 'Email / Letter Subject'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _bodyCtrl,
                  maxLines: 16,
                  style: const TextStyle(fontSize: 13.5, height: 1.5),
                  decoration: const InputDecoration(labelText: 'Editable Draft'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: '${_subjectCtrl.text}\n\n${_bodyCtrl.text}'),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Full letter copied to clipboard.'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: const Text('Copy Text'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Share.share(
                            _bodyCtrl.text,
                            subject: _subjectCtrl.text,
                          );
                        },
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: const Text('Send / Share'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Disclaimer: LeaseSeal provides documentation tools and statutory summaries for general informational use and does not constitute formal legal advice.',
                  style: TextStyle(fontSize: 11.5, color: LeaseSealColors.textMuted),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }

  Widget _typeChip(String id, String label, IconData icon) {
    final selected = _selectedType == id;
    return ChoiceChip(
      avatar: Icon(
        icon,
        size: 16,
        color: selected ? Colors.white : LeaseSealColors.obsidian,
      ),
      label: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12.5,
          color: selected ? Colors.white : LeaseSealColors.obsidian,
        ),
      ),
      selected: selected,
      selectedColor: LeaseSealColors.obsidian,
      backgroundColor: Colors.white,
      side: const BorderSide(color: LeaseSealColors.sandBorder),
      onSelected: (_) => setState(() => _selectedType = id),
    );
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/lease_models.dart';
import '../state/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'paywall_sheet.dart';

class RoomInspectionScreen extends StatefulWidget {
  final VaultController controller;
  final String roomId;

  const RoomInspectionScreen({
    super.key,
    required this.controller,
    required this.roomId,
  });

  @override
  State<RoomInspectionScreen> createState() => _RoomInspectionScreenState();
}

class _RoomInspectionScreenState extends State<RoomInspectionScreen> {
  final _picker = ImagePicker();
  String? _analyzingItemId;

  InspectionRoom? _currentRoom() {
    final prop = widget.controller.activeProperty;
    if (prop == null) return null;
    for (final r in prop.rooms) {
      if (r.id == widget.roomId) return r;
    }
    return null;
  }

  Future<void> _capturePhoto(EvidenceItem item, ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1440,
        imageQuality: 82,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      await widget.controller.attachPhotoBytes(
        roomId: widget.roomId,
        item: item,
        bytes: bytes,
        phase: widget.controller.activePhase,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo SHA-256 hash anchored & backed up to cloud vault.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not access photo: $e')),
        );
      }
    }
  }

  Future<void> _runAiTriage(InspectionRoom room, EvidenceItem item) async {
    if (!widget.controller.billing.canUseAiScan()) {
      await showPaywallSheet(
        context,
        billing: widget.controller.billing,
        triggerReason:
            'You have used all 3 free AI Condition Triage scans. Upgrade to LeaseSeal Pro for unlimited AI defect analysis.',
      );
      if (!widget.controller.billing.canUseAiScan()) return;
    }

    setState(() => _analyzingItemId = item.id);
    try {
      final analysis = await widget.controller.runAiConditionAnalysis(
        roomId: room.id,
        roomName: room.name,
        item: item,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('AI Triage complete (${analysis.estimatedCostRange})'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('AI Triage error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _analyzingItemId = null);
    }
  }

  Future<void> _openEditItemSheet(EvidenceItem item) async {
    final isMoveOut = widget.controller.activePhase == InspectionPhase.moveOut;
    final notesCtrl = TextEditingController(
      text: isMoveOut ? item.moveOutNotes : item.moveInNotes,
    );
    final deductionCtrl = TextEditingController(
      text: item.claimedDeduction != null ? item.claimedDeduction!.toStringAsFixed(0) : '',
    );
    ConditionRating rating =
        isMoveOut ? (item.moveOutRating ?? item.moveInRating) : item.moveInRating;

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
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(item.name, style: Theme.of(ctx).textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  isMoveOut ? 'Move-Out Exit Condition' : 'Move-In Entry Baseline',
                  style: const TextStyle(color: LeaseSealColors.textMuted, fontSize: 13),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ConditionRating.values.map((r) {
                    final selected = r == rating;
                    return ChoiceChip(
                      label: Text(r.label),
                      selected: selected,
                      selectedColor: LeaseSealColors.obsidian,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : LeaseSealColors.obsidian,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) => setModalState(() => rating = r),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: notesCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Objective Condition Note',
                    hintText: 'e.g. 2cm scuff on lower-left cabinet panel; hinge intact.',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: deductionCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Disputed / Claimed Repair Cost (Optional)',
                    prefixText: r'$ ',
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: LeaseSealColors.waxRed),
                    onPressed: () async {
                      final parsedDeduction = double.tryParse(deductionCtrl.text.trim());
                      final updated = isMoveOut
                          ? item.copyWith(
                              moveOutRating: rating,
                              moveOutNotes: notesCtrl.text.trim(),
                              moveOutCapturedAtUtc: DateTime.now().toUtc(),
                              claimedDeduction: parsedDeduction,
                            )
                          : item.copyWith(
                              moveInRating: rating,
                              moveInNotes: notesCtrl.text.trim(),
                              capturedAtUtc: DateTime.now().toUtc(),
                              claimedDeduction: parsedDeduction,
                            );
                      await widget.controller.updateEvidenceItem(
                        roomId: widget.roomId,
                        updatedItem: updated,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Save & Timestamp Entry'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _addCheckpoint() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Surface or Fixture'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Checkpoint Name',
            hintText: 'e.g. Dishwasher Door, Air Conditioner Remote',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add')),
        ],
      ),
    );
    if (ok == true && ctrl.text.trim().isNotEmpty) {
      await widget.controller.addItemToRoom(widget.roomId, ctrl.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final room = _currentRoom();
        if (room == null) {
          return const Scaffold(body: Center(child: Text('Room not found')));
        }
        final isMoveOut = widget.controller.activePhase == InspectionPhase.moveOut;

        return Scaffold(
          appBar: AppBar(
            title: Text(room.name),
            actions: [
              TextButton.icon(
                onPressed: _addCheckpoint,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Fixture'),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: isMoveOut ? LeaseSealColors.waxRedLight : LeaseSealColors.emeraldLight,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      widget.controller.activePhase.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isMoveOut ? LeaseSealColors.waxRed : LeaseSealColors.emerald,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
            itemCount: room.items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final item = room.items[index];
              final activeRating =
                  isMoveOut ? (item.moveOutRating ?? item.moveInRating) : item.moveInRating;
              final activeNotes = isMoveOut ? item.moveOutNotes : item.moveInNotes;
              final activeSha = isMoveOut ? item.moveOutPhotoSha256 : item.moveInPhotoSha256;
              final activePhotoB64 = isMoveOut ? item.moveOutPhotoBase64 : item.moveInPhotoBase64;
              final isAnalyzing = _analyzingItemId == item.id;

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ConditionPill(rating: activeRating),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        activeNotes.isNotEmpty
                            ? activeNotes
                            : 'Tap "Edit Note" or run AI Triage to document this checkpoint.',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: activeNotes.isNotEmpty
                              ? LeaseSealColors.textSecondary
                              : LeaseSealColors.textMuted,
                          fontStyle: activeNotes.isEmpty ? FontStyle.italic : FontStyle.normal,
                        ),
                      ),

                      if (activePhotoB64 != null && activePhotoB64.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            base64Decode(activePhotoB64),
                            height: 140,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],

                      if (activeSha != null && activeSha.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: LeaseSealColors.emeraldLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.fingerprint_rounded,
                                  size: 15, color: LeaseSealColors.emerald),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'SHA-256: ${activeSha.substring(0, activeSha.length.clamp(0, 22))}…',
                                  style: LeaseSealTheme.mono(
                                    size: 11,
                                    color: LeaseSealColors.emerald,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      if (item.aiAnalysis != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: LeaseSealColors.subtleBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: LeaseSealColors.sandBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 1),
                                    child: Icon(Icons.auto_awesome_rounded,
                                        size: 15, color: LeaseSealColors.waxRed),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'AI FAIR-WEAR ASSESSMENT · ${item.aiAnalysis!.estimatedCostRange}',
                                      style: LeaseSealTheme.mono(
                                        size: 10.5,
                                        color: LeaseSealColors.waxRed,
                                        weight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.aiAnalysis!.fairWearGuidance,
                                style: const TextStyle(fontSize: 12.5, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _openEditItemSheet(item),
                            icon: const Icon(Icons.edit_note_rounded, size: 17),
                            label: const Text('Edit Note'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _capturePhoto(item, ImageSource.camera),
                            icon: const Icon(Icons.photo_camera_outlined, size: 17),
                            label: const Text('Camera'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _capturePhoto(item, ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined, size: 17),
                            label: const Text('Gallery'),
                          ),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: LeaseSealColors.obsidian,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                            ),
                            onPressed: isAnalyzing ? null : () => _runAiTriage(room, item),
                            icon: isAnalyzing
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.auto_awesome_rounded, size: 16),
                            label: Text(isAnalyzing ? 'Analyzing…' : 'AI Triage'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

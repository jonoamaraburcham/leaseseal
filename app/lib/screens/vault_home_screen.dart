import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/jurisdictions.dart';
import '../models/lease_models.dart';
import '../services/billing_service.dart';
import '../state/vault_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'paywall_sheet.dart';
import 'room_inspection_screen.dart';

class VaultHomeScreen extends StatelessWidget {
  final VaultController controller;
  final VoidCallback onOpenSealTab;

  const VaultHomeScreen({
    super.key,
    required this.controller,
    required this.onOpenSealTab,
  });

  @override
  Widget build(BuildContext context) {
    final prop = controller.activeProperty;
    if (prop == null) {
      return const Center(child: Text('No properties in vault.'));
    }

    final rule = jurisdictionByCode(prop.jurisdictionCode);
    final daysLeft = prop.leaseEndDate.difference(DateTime.now()).inDays;
    final moneyFmt = NumberFormat('#,##0');

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          backgroundColor: LeaseSealColors.alabaster,
          titleSpacing: 20,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              WaxSealBadge(size: 30),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'LeaseSeal',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          actions: [
            CloudSyncPill(
              status: controller.syncStatus,
              onTap: () => controller.syncNow(),
            ),
            const SizedBox(width: 12),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Property Switcher Strip
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (var i = 0; i < controller.properties.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            controller.properties[i].address.split(',').first,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                              color: i == controller.activePropertyIndex
                                  ? Colors.white
                                  : LeaseSealColors.obsidian,
                            ),
                          ),
                          selected: i == controller.activePropertyIndex,
                          selectedColor: LeaseSealColors.obsidian,
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: LeaseSealColors.sandBorder),
                          onSelected: (_) => controller.selectProperty(i),
                        ),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.add_rounded, size: 17),
                      label: const Text(
                        'New Property',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                      ),
                      backgroundColor: LeaseSealColors.subtleBg,
                      side: const BorderSide(color: LeaseSealColors.sandBorder),
                      onPressed: () => _openAddPropertySheet(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Obsidian Hero Deposit Shield Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: LeaseSealColors.obsidian,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: LeaseSealColors.obsidian.withValues(alpha: 0.16),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${rule.shortLabel} · ${prop.unitLabel.isNotEmpty ? prop.unitLabel : prop.role.toUpperCase()}',
                                  style: LeaseSealTheme.mono(
                                    size: 10.5,
                                    color: const Color(0xFF5EEAD4),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${rule.currencySymbol}${moneyFmt.format(prop.depositAmount)}',
                                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                      color: Colors.white,
                                      fontSize: 34,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Security Bond Protected · ${prop.address}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        _ScoreRing(score: prop.protectionScore),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Inspection Phase Switcher
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: LeaseSealColors.midnight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: InspectionPhase.values.map((phase) {
                          final selected = controller.activePhase == phase;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => controller.setActivePhase(phase),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(vertical: 9),
                                decoration: BoxDecoration(
                                  color: selected ? LeaseSealColors.waxRed : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  phase == InspectionPhase.moveIn
                                      ? 'Move-In'
                                      : phase == InspectionPhase.moveOut
                                          ? 'Move-Out'
                                          : 'Turnover',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: selected ? Colors.white : const Color(0xFF94A3B8),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Metrics Row + Seal CTA (responsive wrap for narrow phones)
                    Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _heroMetric('${prop.documentedItems}/${prop.totalItems}', 'Logged'),
                            const SizedBox(width: 14),
                            _heroMetric('${prop.photoCount}', 'Photos'),
                            const SizedBox(width: 14),
                            _heroMetric('${prop.totalDefects}', 'Marks'),
                          ],
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: prop.latestCertificate != null
                                ? LeaseSealColors.emerald
                                : LeaseSealColors.waxRed,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          ),
                          onPressed: onOpenSealTab,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                prop.latestCertificate != null
                                    ? Icons.verified_rounded
                                    : Icons.workspace_premium_rounded,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                prop.latestCertificate != null ? 'Sealed' : 'Seal Now',
                                style: const TextStyle(fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Statutory Jurisdiction Radar Banner
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: LeaseSealColors.emeraldLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.gavel_rounded,
                              color: LeaseSealColors.emerald,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${rule.label} Statutory Shield',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  rule.statute,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: LeaseSealColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: daysLeft <= 30
                                  ? LeaseSealColors.amberLight
                                  : LeaseSealColors.subtleBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              daysLeft > 0 ? '${daysLeft}d left' : 'Lease ended',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 11.5,
                                color: daysLeft <= 30
                                    ? LeaseSealColors.amber
                                    : LeaseSealColors.obsidian,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '• Return Deadline: ${rule.returnDeadlineDays} days (${rule.tribunalName})\n'
                        '• Photo Mandate: ${rule.photoMandate}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: LeaseSealColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // Rooms Section Header
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Room Walkthrough',
                      style: Theme.of(context).textTheme.headlineSmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _openAddRoomDialog(context),
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                    label: const Text('Add Room'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Room Cards
              for (final room in prop.rooms)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _RoomCard(
                    room: room,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => RoomInspectionScreen(
                            controller: controller,
                            roomId: room.id,
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _heroMetric(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Future<void> _openAddRoomDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    String selectedIcon = 'balcony';
    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Inspection Room'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                decoration: const InputDecoration(
                  labelText: 'Room or Area Name',
                  hintText: 'e.g. Balcony, Laundry, Garage',
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: ['balcony', 'laundry', 'garage', 'bed', 'bath', 'kitchen']
                    .map((k) => ChoiceChip(
                          label: Icon(iconForRoomKey(k), size: 18),
                          selected: selectedIcon == k,
                          onSelected: (_) => setState(() => selectedIcon = k),
                        ))
                    .toList(),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Add Room'),
            ),
          ],
        ),
      ),
    );
    if (created == true && ctrl.text.trim().isNotEmpty) {
      await controller.addRoomToActiveProperty(ctrl.text.trim(), selectedIcon);
    }
  }

  Future<void> _openAddPropertySheet(BuildContext context) async {
    if (!controller.billing.isPro &&
        controller.properties.length >= BillingService.freePropertyLimit) {
      await showPaywallSheet(
        context,
        billing: controller.billing,
        triggerReason: 'Unlock unlimited properties & multi-lease cloud vaults with LeaseSeal Pro.',
      );
      if (!controller.billing.isPro) return;
    }

    if (!context.mounted) return;
    final addrCtrl = TextEditingController();
    final unitCtrl = TextEditingController();
    final depositCtrl = TextEditingController(text: '2800');
    final landlordCtrl = TextEditingController(text: 'Ray White Property Management');
    final tenantCtrl = TextEditingController(text: controller.user?.name ?? 'Alex Mercer');
    String jurisdiction = controller.activeProperty?.jurisdictionCode ?? 'AU-NSW';
    String role = controller.activeProperty?.role ?? 'tenant';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LeaseSealColors.alabaster,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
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
                Text('Add Rental Property', style: Theme.of(ctx).textTheme.headlineSmall),
                const SizedBox(height: 14),
                TextField(
                  controller: addrCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Street Address *',
                    hintText: 'e.g. 42 Ocean View Rd, Bondi',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: unitCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Unit / Apt',
                          hintText: 'Apt 3A',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: depositCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Bond / Deposit',
                          prefixText: r'$ ',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: jurisdiction,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Jurisdiction'),
                  items: kJurisdictions
                      .map((j) => DropdownMenuItem(value: j.code, child: Text(j.label)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => jurisdiction = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: landlordCtrl,
                  decoration: const InputDecoration(labelText: 'Landlord / Property Manager'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tenantCtrl,
                  decoration: const InputDecoration(labelText: 'Tenant / Inspector Name'),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: LeaseSealColors.waxRed),
                    onPressed: () async {
                      if (addrCtrl.text.trim().isEmpty) return;
                      await controller.addProperty(
                        address: addrCtrl.text,
                        unitLabel: unitCtrl.text,
                        role: role,
                        jurisdictionCode: jurisdiction,
                        depositAmount: double.tryParse(depositCtrl.text) ?? 2500,
                        leaseStart: DateTime.now(),
                        leaseEnd: DateTime.now().add(const Duration(days: 365)),
                        landlordName: landlordCtrl.text,
                        tenantName: tenantCtrl.text,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Create Protected Property Vault'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreRing extends StatelessWidget {
  final int score;
  const _ScoreRing({required this.score});

  @override
  Widget build(BuildContext context) {
    final color = score >= 80
        ? const Color(0xFF5EEAD4)
        : score >= 50
            ? const Color(0xFFFBBF24)
            : const Color(0xFFF87171);

    return SizedBox(
      width: 68,
      height: 68,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 68,
            height: 68,
            child: CircularProgressIndicator(
              value: (score / 100).clamp(0.0, 1.0),
              strokeWidth: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              color: color,
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$score%',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const Text(
                'SHIELD',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  final InspectionRoom room;
  final VoidCallback onTap;

  const _RoomCard({required this.room, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ratio = room.completionRatio;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: LeaseSealColors.subtleBg,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  iconForRoomKey(room.iconKey),
                  color: LeaseSealColors.obsidian,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            room.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15.5,
                            ),
                          ),
                        ),
                        if (room.defectCount > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: LeaseSealColors.amberLight,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${room.defectCount} noted',
                              style: const TextStyle(
                                color: LeaseSealColors.amber,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 6,
                        backgroundColor: LeaseSealColors.subtleBg,
                        color: ratio >= 1.0 ? LeaseSealColors.emerald : LeaseSealColors.waxRed,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${room.documentedCount} of ${room.items.length} checkpoints logged',
                      style: const TextStyle(
                        fontSize: 12,
                        color: LeaseSealColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: LeaseSealColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

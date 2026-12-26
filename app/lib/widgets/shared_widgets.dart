import 'package:flutter/material.dart';
import '../models/lease_models.dart';
import '../state/vault_controller.dart';
import '../theme/app_theme.dart';

class WaxSealBadge extends StatelessWidget {
  final double size;
  final bool verified;

  const WaxSealBadge({
    super.key,
    this.size = 44,
    this.verified = true,
  });

  @override
  Widget build(BuildContext context) {
    final bg = verified ? LeaseSealColors.waxRed : LeaseSealColors.textMuted;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            verified ? const Color(0xFFDF5C3E) : const Color(0xFF94A3B8),
            bg,
            verified ? const Color(0xFF9B331E) : const Color(0xFF475569),
          ],
          stops: const [0.0, 0.72, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: bg.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: size * 0.78,
          height: size * 0.78,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFF3DCA9).withValues(alpha: 0.85),
              width: 1.5,
            ),
          ),
          child: Icon(
            verified ? Icons.verified_user_rounded : Icons.shield_outlined,
            color: const Color(0xFFFFF4DC),
            size: size * 0.42,
          ),
        ),
      ),
    );
  }
}

class ConditionPill extends StatelessWidget {
  final ConditionRating rating;
  final bool compact;

  const ConditionPill({
    super.key,
    required this.rating,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (rating) {
      ConditionRating.excellent => (
          LeaseSealColors.emeraldLight,
          LeaseSealColors.emerald,
          Icons.check_circle_rounded,
        ),
      ConditionRating.good => (
          const Color(0xFFE0F2FE),
          const Color(0xFF0369A1),
          Icons.thumb_up_alt_rounded,
        ),
      ConditionRating.fair => (
          LeaseSealColors.amberLight,
          LeaseSealColors.amber,
          Icons.info_rounded,
        ),
      ConditionRating.damaged => (
          LeaseSealColors.crimsonLight,
          LeaseSealColors.crimson,
          Icons.warning_rounded,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 12 : 14, color: fg),
          const SizedBox(width: 4),
          Text(
            rating.label,
            style: TextStyle(
              color: fg,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class CloudSyncPill extends StatelessWidget {
  final SyncStatus status;
  final VoidCallback? onTap;

  const CloudSyncPill({super.key, required this.status, this.onTap});

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (status) {
      SyncStatus.synced => ('Cloud Synced', LeaseSealColors.emerald, Icons.cloud_done_rounded),
      SyncStatus.syncing => ('Syncing…', LeaseSealColors.amber, Icons.sync_rounded),
      SyncStatus.offline => ('Offline Vault', LeaseSealColors.textMuted, Icons.cloud_off_rounded),
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData iconForRoomKey(String key) {
  return switch (key) {
    'kitchen' => Icons.countertops_rounded,
    'living' => Icons.weekend_rounded,
    'bath' => Icons.bathtub_outlined,
    'bed' => Icons.bed_rounded,
    'key' => Icons.vpn_key_rounded,
    'balcony' => Icons.balcony_rounded,
    'garage' => Icons.garage_rounded,
    'laundry' => Icons.local_laundry_service_rounded,
    _ => Icons.meeting_room_rounded,
  };
}

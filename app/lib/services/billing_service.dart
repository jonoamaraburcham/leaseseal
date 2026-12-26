import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SubscriptionPlan {
  final String productId;
  final String title;
  final String subtitle;
  final String priceLabel;
  final String periodLabel;
  final String? badge;
  final bool isHighlighted;

  const SubscriptionPlan({
    required this.productId,
    required this.title,
    required this.subtitle,
    required this.priceLabel,
    required this.periodLabel,
    this.badge,
    this.isHighlighted = false,
  });
}

class BillingService extends ChangeNotifier {
  static const String entitlementPro = 'pro';
  static const String revenueCatAndroidKey = String.fromEnvironment(
    'REVENUECAT_ANDROID_KEY',
    defaultValue: '',
  );

  static const String productMonthly = 'leaseseal_pro_monthly';
  static const String productAnnual = 'leaseseal_pro_annual';
  static const String productLeasePass = 'leaseseal_lease_pass';

  static const String _prefProKey = 'leaseseal_pro_active';
  static const String _prefPlanKey = 'leaseseal_active_plan';
  static const String _prefAiScansKey = 'leaseseal_ai_scans_used';

  static const int freePropertyLimit = 1;
  static const int freeAiScanLimit = 3;

  bool _isPro = false;
  String? _activePlanId;
  int _aiScansUsed = 0;
  bool _sdkConfigured = false;
  bool _isBusy = false;

  bool get isPro => _isPro;
  String? get activePlanId => _activePlanId;
  int get aiScansUsed => _aiScansUsed;
  int get remainingFreeAiScans =>
      _isPro ? 999 : (freeAiScanLimit - _aiScansUsed).clamp(0, freeAiScanLimit);
  bool get isSdkConfigured => _sdkConfigured;
  bool get isBusy => _isBusy;

  List<SubscriptionPlan> get plans => const [
        SubscriptionPlan(
          productId: productAnnual,
          title: 'LeaseSeal Pro Annual',
          subtitle: '7-day free trial · Unlimited properties, 5-year cloud vault, AI scans & letters',
          priceLabel: r'$29.99',
          periodLabel: '/ year',
          badge: 'BEST VALUE · SAVE 50%',
          isHighlighted: true,
        ),
        SubscriptionPlan(
          productId: productLeasePass,
          title: 'Single-Lease Vault Pass',
          subtitle: 'One-time purchase · Full move-in to move-out shield & PDF dossier for 1 lease',
          priceLabel: r'$14.99',
          periodLabel: 'one-time',
          badge: 'NO SUBSCRIPTION',
        ),
        SubscriptionPlan(
          productId: productMonthly,
          title: 'LeaseSeal Pro Monthly',
          subtitle: 'Flexible month-to-month access for active landlords & STR hosts',
          priceLabel: r'$4.99',
          periodLabel: '/ month',
        ),
      ];

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _isPro = prefs.getBool(_prefProKey) ?? false;
    _activePlanId = prefs.getString(_prefPlanKey);
    _aiScansUsed = prefs.getInt(_prefAiScansKey) ?? 0;

    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android &&
        revenueCatAndroidKey.isNotEmpty) {
      try {
        await Purchases.configure(PurchasesConfiguration(revenueCatAndroidKey));
        _sdkConfigured = true;
        final info = await Purchases.getCustomerInfo();
        _isPro = info.entitlements.active.containsKey(entitlementPro);
        await prefs.setBool(_prefProKey, _isPro);
      } catch (_) {
        _sdkConfigured = false;
      }
    }
    notifyListeners();
  }

  Future<void> recordAiScan() async {
    _aiScansUsed += 1;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefAiScansKey, _aiScansUsed);
    notifyListeners();
  }

  bool canUseAiScan() => _isPro || _aiScansUsed < freeAiScanLimit;

  Future<({bool success, String message})> purchasePlan(String productId) async {
    _isBusy = true;
    notifyListeners();

    try {
      if (_sdkConfigured) {
        final offerings = await Purchases.getOfferings();
        final current = offerings.current;
        Package? matching;
        if (current != null) {
          for (final pkg in current.availablePackages) {
            if (pkg.storeProduct.identifier == productId) {
              matching = pkg;
              break;
            }
          }
        }
        if (matching != null) {
          final info = await Purchases.purchasePackage(matching);
          _isPro = info.entitlements.active.containsKey(entitlementPro);
          if (_isPro) {
            _activePlanId = productId;
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool(_prefProKey, true);
            await prefs.setString(_prefPlanKey, productId);
            return (success: true, message: 'LeaseSeal Pro unlocked via Google Play!');
          }
          return (success: false, message: 'Purchase completed but entitlement not active yet.');
        }
      }

      // Sandbox / preview activation when Play Store billing key is not yet injected
      await Future<void>.delayed(const Duration(milliseconds: 550));
      _isPro = true;
      _activePlanId = productId;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefProKey, true);
      await prefs.setString(_prefPlanKey, productId);
      return (
        success: true,
        message: 'LeaseSeal Pro activated (Sandbox Preview Mode). Ready for Play Billing live keys.',
      );
    } catch (e) {
      return (success: false, message: 'Purchase canceled or failed: $e');
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<({bool restored, String message})> restorePurchases() async {
    _isBusy = true;
    notifyListeners();
    try {
      if (_sdkConfigured) {
        final info = await Purchases.restorePurchases();
        _isPro = info.entitlements.active.containsKey(entitlementPro);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_prefProKey, _isPro);
        return (
          restored: _isPro,
          message: _isPro
              ? 'Pro entitlement restored from Google Play.'
              : 'No active Google Play subscription found for this account.',
        );
      }
      final prefs = await SharedPreferences.getInstance();
      _isPro = prefs.getBool(_prefProKey) ?? false;
      return (
        restored: _isPro,
        message: _isPro
            ? 'Pro access is active on this device.'
            : 'No prior purchase found in sandbox mode.',
      );
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}

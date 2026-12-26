import 'package:flutter/material.dart';
import 'screens/compare_seal_screen.dart';
import 'screens/letter_studio_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/vault_home_screen.dart';
import 'services/api_service.dart';
import 'services/billing_service.dart';
import 'state/vault_controller.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LeaseSealApp());
}

class LeaseSealApp extends StatefulWidget {
  final VaultController? controllerOverride;

  const LeaseSealApp({super.key, this.controllerOverride});

  @override
  State<LeaseSealApp> createState() => _LeaseSealAppState();
}

class _LeaseSealAppState extends State<LeaseSealApp> {
  late final VaultController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controllerOverride ??
        VaultController(
          api: LeaseSealApiService(),
          billing: BillingService(),
        );
    if (widget.controllerOverride == null) {
      _controller.initialize();
    }
  }

  @override
  void dispose() {
    if (widget.controllerOverride == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LeaseSeal',
      debugShowCheckedModeBanner: false,
      theme: LeaseSealTheme.build(),
      home: AnimatedBuilder(
        animation: Listenable.merge([_controller, _controller.billing]),
        builder: (context, _) {
          if (_controller.isLoading) {
            return const Scaffold(
              backgroundColor: LeaseSealColors.obsidian,
              body: Center(
                child: CircularProgressIndicator(color: LeaseSealColors.waxRed),
              ),
            );
          }

          if (!_controller.hasCompletedOnboarding) {
            return OnboardingScreen(controller: _controller);
          }

          return _MainShell(controller: _controller);
        },
      ),
    );
  }
}

class _MainShell extends StatefulWidget {
  final VaultController controller;
  const _MainShell({required this.controller});

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      VaultHomeScreen(
        controller: widget.controller,
        onOpenSealTab: () => setState(() => _tabIndex = 1),
      ),
      CompareSealScreen(controller: widget.controller),
      LetterStudioScreen(controller: widget.controller),
      SettingsScreen(controller: widget.controller),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _tabIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: LeaseSealColors.sandBorder)),
        ),
        child: NavigationBar(
          selectedIndex: _tabIndex,
          onDestinationSelected: (i) => setState(() => _tabIndex = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.shield_outlined),
              selectedIcon: Icon(Icons.shield_rounded),
              label: 'Vault',
            ),
            NavigationDestination(
              icon: Icon(Icons.verified_outlined),
              selectedIcon: Icon(Icons.verified_rounded),
              label: 'Seal & PDF',
            ),
            NavigationDestination(
              icon: Icon(Icons.gavel_outlined),
              selectedIcon: Icon(Icons.gavel_rounded),
              label: 'Letters',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Account',
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/features/onboarding/onboarding_screen.dart';
import 'package:rec_po_rec/features/shell/home_tabs.dart';

/// Entry of the interface: the plain background while the data loads, the
/// onboarding until it is done, then the bottom navigation.
class AppShell extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    if (!store.isReady) return const _Background();
    if (!store.settings.onboardingCompleted) return const OnboardingScreen();

    return const HomeTabs();
  }
}

/// The screen background without content: loading takes a fraction of a
/// second, so there is no spinner.
class _Background extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface,
      child: const SizedBox.expand(),
    );
  }
}

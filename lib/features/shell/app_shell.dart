import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/rec_po_rec_app.dart';

/// Entry of the interface: onboarding until it is done, then the bottom
/// navigation. Placeholder until task 06 replaces it; keep the constructor.
class AppShell extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);

    return Scaffold(
      body: Center(
        child: store.isReady
            ? const Text(RecPoRecApp.title)
            : const SizedBox.shrink(),
      ),
    );
  }
}

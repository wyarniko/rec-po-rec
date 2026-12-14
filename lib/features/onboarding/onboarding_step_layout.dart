import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/widgets/scroll_edge_fade.dart';

/// Page of one onboarding step: an optional [lead], a heading, an
/// explanation, the step's [children] and the main button at the bottom.
class OnboardingStepLayout extends StatelessWidget {
  const new({
    required this.title,
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
    required this.children,
    this.lead,
    super.key,
  });

  final String title;

  final String message;

  final String buttonLabel;

  /// `null` disables the button.
  final VoidCallback? onPressed;

  final List<Widget> children;

  /// Shown over the heading, such as what the app is on the first step.
  final Widget? lead;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ScrollEdgeFade(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                if (lead case final lead?) ...[
                  lead,
                  const SizedBox(height: 24),
                ],
                _Intro(title: title, message: message),
                for (final child in children) ...[
                  const SizedBox(height: 20),
                  child,
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: onPressed, child: Text(buttonLabel)),
          ),
        ),
      ],
    );
  }
}

class _Intro extends StatelessWidget {
  const new({required this.title, required this.message});

  final String title;

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.headlineSmall),
        ),
        Text(
          message,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

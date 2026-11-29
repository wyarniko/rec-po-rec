import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/widgets/progress_segments.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/onboarding/categories_step.dart';
import 'package:rec_po_rec/features/onboarding/goal_step.dart';
import 'package:rec_po_rec/features/onboarding/script_step.dart';

/// First launch in three steps: script → categories → daily goal
/// (ADR 0001, «Онбординг»). The choices are saved together at «Начать»;
/// the notification permission is not asked here.
class OnboardingScreen extends StatefulWidget {
  const new({super.key});

  static const stepCount = 3;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  var _step = 0;
  ScriptMode _script = ScriptMode.both;
  var _categoryIds = <String>{};
  int _goal = const AppSettings().dailyGoal;

  @override
  void initState() {
    super.initState();
    final store = AppStoreScope.read(context);
    final settings = store.settings;
    _script = settings.script;
    _goal = settings.dailyGoal;
    _categoryIds = {
      for (final id in settings.selectedCategoryIds)
        if (store.catalog.categoryById(id) != null) id,
    };
  }

  @override
  Widget build(BuildContext context) {
    return _Frame(
      step: _step,
      onBack: _back,
      child: switch (_step) {
        0 => ScriptStep(
          selected: _script,
          onChanged: _setScript,
          onNext: _next,
        ),
        1 => CategoriesStep(
          selected: _categoryIds,
          onToggle: _toggleCategory,
          onNext: _next,
        ),
        _ => GoalStep(selected: _goal, onChanged: _setGoal, onStart: _finish),
      },
    );
  }

  void _setScript(ScriptMode script) => setState(() => _script = script);

  void _toggleCategory(String id) {
    setState(() {
      _categoryIds = _categoryIds.contains(id)
          ? ({..._categoryIds}..remove(id))
          : {..._categoryIds, id};
    });
  }

  void _setGoal(int goal) => setState(() => _goal = goal);

  void _next() => setState(() => _step += 1);

  void _back() => setState(() => _step -= 1);

  Future<void> _finish() async {
    final store = AppStoreScope.read(context);
    await store.updateSettings(
      store.settings.copyWith(
        script: _script,
        selectedCategoryIds: _categoryIds,
        dailyGoal: _goal,
        onboardingCompleted: true,
      ),
    );
  }
}

/// The step indicator over the [child] step. System back on the second
/// and third steps goes one step back.
class _Frame extends StatelessWidget {
  const new({required this.step, required this.onBack, required this.child});

  /// Zero-based step.
  final int step;

  final VoidCallback onBack;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: step == 0,
      onPopInvokedWithResult: _onPop,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              _Header(step: step + 1, onBack: step == 0 ? null : onBack),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }

  void _onPop(bool didPop, Object? result) {
    if (!didPop) onBack();
  }
}

/// «Назад» from the second step on, and the step indicator «N из 3».
class _Header extends StatelessWidget {
  const new({required this.step, required this.onBack});

  final int step;

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final back = onBack;

    return SizedBox(
      height: 64,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: back == null ? 20 : 8,
          end: 20,
        ),
        child: Row(
          spacing: 8,
          children: [
            if (back != null)
              IconButton(
                onPressed: back,
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Назад',
              ),
            Expanded(child: _StepIndicator(step)),
          ],
        ),
      ),
    );
  }
}

/// Filled segments and «N из 3».
class _StepIndicator extends StatelessWidget {
  const new(this.step);

  final int step;

  @override
  Widget build(BuildContext context) {
    const total = OnboardingScreen.stepCount;

    return Semantics(
      container: true,
      label: 'Шаг $step из $total',
      child: ProgressSegments(done: step, total: total),
    );
  }
}

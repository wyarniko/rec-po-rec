import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// Color of a word state in the statistics bar and legend: the state's
/// own token ([WordStateColors]), not a swipe color.
Color wordStateColor(BuildContext context, LearningState state) =>
    WordStateColors.of(context).foregroundOf(state);

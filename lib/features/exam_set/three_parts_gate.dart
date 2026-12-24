import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/exam_set.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/empty_state.dart';

/// Shows [child], or for a "3 phần" set why the screen cannot be used yet:
/// such a set can be shuffled (US-59) but not graded or regraded before
/// US-62. The repositories refuse too; this only says so before any work.
class ThreePartsGate extends ConsumerWidget {
  const ThreePartsGate({
    super.key,
    required this.examSetId,
    this.answerFix = false,
    required this.child,
  });

  final String examSetId;

  /// The screen changes answers rather than grades sheets.
  final bool answerFix;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kind = ref.watch(examSetProvider(examSetId)).value?.kind;
    if (kind != ExamSetKind.threeParts) return child;
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: EmptyState(
          key: const Key('threePartsGate'),
          icon: Icons.hourglass_empty,
          title: answerFix
              ? l10n.threePartsNotFixedTitle
              : l10n.threePartsNotYetTitle,
          message: answerFix
              ? l10n.threePartsNotFixedMessage
              : l10n.threePartsNotYetMessage,
        ),
      ),
    );
  }
}

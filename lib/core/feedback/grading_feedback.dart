import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Sound and vibration when a sheet is graded (US-25). A sheet that needs
/// review gets a different sound and a stronger buzz.
abstract interface class GradingFeedback {
  Future<void> play({
    required bool sound,
    required bool vibration,
    required bool needsReview,
  });
}

/// The platform's own sounds and haptics; no extra package, nothing leaves
/// the phone.
class SystemGradingFeedback implements GradingFeedback {
  const SystemGradingFeedback();

  @override
  Future<void> play({
    required bool sound,
    required bool vibration,
    required bool needsReview,
  }) async {
    if (sound) {
      await SystemSound.play(
        needsReview ? SystemSoundType.alert : SystemSoundType.click,
      );
    }
    if (vibration) {
      await (needsReview
          ? HapticFeedback.heavyImpact()
          : HapticFeedback.lightImpact());
    }
  }
}

/// Feedback of the grading camera (tests override it).
final gradingFeedbackProvider = Provider<GradingFeedback>(
  (ref) => const SystemGradingFeedback(),
);

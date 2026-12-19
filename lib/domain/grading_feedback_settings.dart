/// Feedback when a sheet is graded (Cài đặt › Chấm bài, US-25-AC4).
class GradingFeedbackSettings {
  const GradingFeedbackSettings({this.sound = true, this.vibration = true});

  /// "Âm báo khi chấm xong".
  final bool sound;

  /// "Rung".
  final bool vibration;

  GradingFeedbackSettings copyWith({bool? sound, bool? vibration}) =>
      GradingFeedbackSettings(
        sound: sound ?? this.sound,
        vibration: vibration ?? this.vibration,
      );

  @override
  bool operator ==(Object other) =>
      other is GradingFeedbackSettings &&
      other.sound == sound &&
      other.vibration == vibration;

  @override
  int get hashCode => Object.hash(sound, vibration);

  @override
  String toString() =>
      'GradingFeedbackSettings(sound: $sound, vibration: $vibration)';
}

/// What happens when a sheet is graded (Cài đặt › Chấm bài, US-25-AC4,
/// US-34).
class GradingFeedbackSettings {
  const GradingFeedbackSettings({
    this.sound = true,
    this.vibration = true,
    this.autoAdvance = true,
  });

  /// "Âm báo khi chấm xong".
  final bool sound;

  /// "Rung".
  final bool vibration;

  /// "Tự chuyển phiếu tiếp sau 2 giây": the result card closes by itself;
  /// off, it stays until "Tiếp tục".
  final bool autoAdvance;

  GradingFeedbackSettings copyWith({
    bool? sound,
    bool? vibration,
    bool? autoAdvance,
  }) => GradingFeedbackSettings(
    sound: sound ?? this.sound,
    vibration: vibration ?? this.vibration,
    autoAdvance: autoAdvance ?? this.autoAdvance,
  );

  @override
  bool operator ==(Object other) =>
      other is GradingFeedbackSettings &&
      other.sound == sound &&
      other.vibration == vibration &&
      other.autoAdvance == autoAdvance;

  @override
  int get hashCode => Object.hash(sound, vibration, autoAdvance);

  @override
  String toString() =>
      'GradingFeedbackSettings(sound: $sound, vibration: $vibration, '
      'autoAdvance: $autoAdvance)';
}

import '../../l10n/app_localizations.dart';

/// When an exam set was last edited, as the card says it: "vừa xong",
/// "5 phút trước", "2 giờ trước" (same day), "hôm qua", else "08/12"
/// ("08/12/2025" in another year). Compares local calendar days.
String formatEditedAgo(
  AppLocalizations l10n,
  DateTime updatedAt,
  DateTime now,
) {
  final updated = updatedAt.toLocal();
  final current = now.toLocal();
  final elapsed = current.difference(updated);
  final day = DateTime(updated.year, updated.month, updated.day);
  final today = DateTime(current.year, current.month, current.day);
  final daysAgo = today.difference(day).inHours ~/ 24;
  if (elapsed.inMinutes < 1) return l10n.timeJustNow;
  if (elapsed.inHours < 1) return l10n.timeMinutesAgo(elapsed.inMinutes);
  if (daysAgo == 0) return l10n.timeHoursAgo(elapsed.inHours);
  if (daysAgo == 1) return l10n.timeYesterday;
  String two(int n) => n.toString().padLeft(2, '0');
  final date = '${two(updated.day)}/${two(updated.month)}';
  return updated.year == current.year ? date : '$date/${updated.year}';
}

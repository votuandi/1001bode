import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/undo_snack_bar.dart';

/// The three intro screens (O01, US-33): "Soạn và trộn đề", "In đề kèm
/// phiếu trả lời", "Chấm bằng camera". Open by themselves once, on a fresh
/// install (see `main.dart`), and again from Cài đặt › "Xem hướng dẫn".
/// Leaving them any way marks them seen (US-33-AC1).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  static const pageCount = 3;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pages = PageController();
  var _page = 0;
  var _busy = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  bool get _last => _page == OnboardingScreen.pageCount - 1;

  Future<void> _markDone() async {
    try {
      await ref.read(settingsRepositoryProvider).markOnboardingDone();
    } catch (_) {
      // Seeing the intro once more next time is harmless.
    }
  }

  /// "Bỏ qua": back where the guide was opened from, else the exam sets.
  Future<void> _skip() async {
    await _markDone();
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.examSets);
    }
  }

  Future<void> _trySample() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      await ref
          .read(sampleExamSetRepositoryProvider)
          .ensureSampleExamSet(title: l10n.sampleExamSetTitle);
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        showInfoSnackBar(context, l10n.onboardingSampleFailed);
      }
      return;
    }
    await _markDone();
    if (mounted) context.go(AppRoutes.examSets);
  }

  Future<void> _createOwn() async {
    await _markDone();
    if (mounted) context.go(AppRoutes.examSetNew);
  }

  void _next() => _pages.nextPage(
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final pages = [
      (
        Icons.edit_note_outlined,
        l10n.onboardingComposeTitle,
        l10n.onboardingComposeBody,
      ),
      (
        Icons.print_outlined,
        l10n.onboardingPrintTitle,
        l10n.onboardingPrintBody,
      ),
      (
        Icons.document_scanner_outlined,
        l10n.onboardingGradeTitle,
        l10n.onboardingGradeBody,
      ),
    ];

    return Scaffold(
      backgroundColor: tokens.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                spacing.lg - spacing.xxs,
                spacing.xs,
                spacing.sm,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.onboardingProgress(
                        _page + 1,
                        OnboardingScreen.pageCount,
                      ),
                      key: const Key('onboardingProgress'),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: tokens.textMuted,
                      ),
                    ),
                  ),
                  TextButton(
                    key: const Key('onboardingSkip'),
                    onPressed: _busy ? null : _skip,
                    child: Text(l10n.onboardingSkip),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                key: const Key('onboardingPages'),
                controller: _pages,
                onPageChanged: (page) => setState(() => _page = page),
                children: [
                  for (final (icon, title, body) in pages)
                    _IntroPage(icon: icon, title: title, body: body),
                ],
              ),
            ),
            _Dots(count: OnboardingScreen.pageCount, current: _page),
            Padding(
              padding: EdgeInsets.fromLTRB(
                spacing.lg - spacing.xxs,
                spacing.md,
                spacing.lg - spacing.xxs,
                spacing.lg,
              ),
              child: _last
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppButton(
                          key: const Key('onboardingTrySample'),
                          label: l10n.onboardingTrySample,
                          icon: Icons.star_outline,
                          variant: AppButtonVariant.accent,
                          large: true,
                          loading: _busy,
                          onPressed: _busy ? null : _trySample,
                        ),
                        SizedBox(height: spacing.sm - spacing.xxs / 2),
                        AppButton(
                          key: const Key('onboardingCreateOwn'),
                          label: l10n.onboardingCreateOwn,
                          variant: AppButtonVariant.secondary,
                          large: true,
                          onPressed: _busy ? null : _createOwn,
                        ),
                      ],
                    )
                  : AppButton(
                      key: const Key('onboardingNext'),
                      label: l10n.onboardingNext,
                      large: true,
                      onPressed: _next,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroPage extends StatelessWidget {
  const _IntroPage({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: spacing.lg + spacing.xxs),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExcludeSemantics(
                child: Container(
                  // The illustration gives way to the text on short screens.
                  width: (constraints.maxHeight * 0.45).clamp(96, 216),
                  height: (constraints.maxHeight * 0.45).clamp(96, 216),
                  decoration: BoxDecoration(
                    color: tokens.primaryTint,
                    shape: BoxShape.circle,
                  ),
                  child: FractionallySizedBox(
                    widthFactor: 0.45,
                    heightFactor: 0.45,
                    child: FittedBox(child: Icon(icon, color: tokens.primary)),
                  ),
                ),
              ),
              SizedBox(height: spacing.lg + spacing.xxs),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              SizedBox(height: spacing.sm),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: tokens.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Page dots: the current one is a wider bar.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            Container(
              width: i == current ? spacing.lg : spacing.xs,
              height: spacing.xs,
              margin: EdgeInsets.symmetric(horizontal: spacing.xxs),
              decoration: BoxDecoration(
                color: i == current ? tokens.primary : tokens.inputBorder,
                borderRadius: BorderRadius.circular(spacing.xxs),
              ),
            ),
        ],
      ),
    );
  }
}

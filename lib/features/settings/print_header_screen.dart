import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/exam_header.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/empty_state.dart';
import '../../ui/labeled_text_field.dart';
import '../../ui/undo_snack_bar.dart';
import 'exam_header_preview.dart';

/// "Thông tin in trên đề" (T02, US-19): the school details printed at the top
/// of every exam, with a preview that follows each keystroke.
class PrintHeaderScreen extends ConsumerStatefulWidget {
  const PrintHeaderScreen({super.key});

  /// Exam values of the preview; real ones come from each exam set.
  static const sampleGrade = 10;
  static const sampleDuration = 15;
  static const sampleVariantCode = 101;

  @override
  ConsumerState<PrintHeaderScreen> createState() => _PrintHeaderScreenState();
}

class _PrintHeaderScreenState extends ConsumerState<PrintHeaderScreen> {
  final _department = TextEditingController();
  final _school = TextEditingController();
  final _group = TextEditingController();
  final _schoolYear = TextEditingController();

  var _loading = true;
  var _loadFailed = false;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final header = await ref
          .read(settingsRepositoryProvider)
          .getPrintHeader();
      if (!mounted) return;
      _department.text = header.department ?? '';
      _school.text = header.school ?? '';
      _group.text = header.group ?? '';
      _schoolYear.text = header.schoolYear ?? '';
      setState(() => _loading = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  @override
  void dispose() {
    _department.dispose();
    _school.dispose();
    _group.dispose();
    _schoolYear.dispose();
    super.dispose();
  }

  PrintHeader get _header => PrintHeader(
    department: _department.text,
    school: _school.text,
    group: _group.text,
    schoolYear: _schoolYear.text,
  );

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _saving = true);
    try {
      await ref.read(settingsRepositoryProvider).savePrintHeader(_header);
      if (!mounted) return;
      showInfoSnackBar(context, l10n.printHeaderSaved);
    } catch (_) {
      if (!mounted) return;
      showInfoSnackBar(context, l10n.printHeaderSaveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: buildAppBar(context, title: l10n.printHeaderTitle),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _loadFailed
            ? EmptyState(
                icon: Icons.error_outline,
                title: l10n.printHeaderLoadFailed,
                message: l10n.printHeaderLoadFailedMessage,
              )
            : _form(context, l10n),
      ),
      bottomNavigationBar: _loading || _loadFailed ? null : _saveBar(l10n),
    );
  }

  Widget _form(BuildContext context, AppLocalizations l10n) {
    final spacing = BodeSpacing.of(context);
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    void changed(String _) => setState(() {});

    final group = LabeledTextField(
      key: const Key('printHeaderGroupField'),
      label: l10n.printHeaderFieldGroup,
      controller: _group,
      hintText: l10n.printHeaderFieldGroupHint,
      maxLines: null,
      textInputAction: TextInputAction.next,
      onChanged: changed,
    );
    final schoolYear = LabeledTextField(
      key: const Key('printHeaderSchoolYearField'),
      label: l10n.printHeaderFieldSchoolYear,
      controller: _schoolYear,
      hintText: l10n.printHeaderFieldSchoolYearHint,
      textInputAction: TextInputAction.done,
      onChanged: changed,
    );

    return ListView(
      key: const Key('printHeaderForm'),
      padding: EdgeInsets.all(spacing.screenPaddingX),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        FieldLabel(label: l10n.printHeaderPreviewLabel),
        SizedBox(height: spacing.xs),
        _SamplePreview(header: _header),
        SizedBox(height: spacing.md),
        LabeledTextField(
          key: const Key('printHeaderDepartmentField'),
          label: l10n.printHeaderFieldDepartment,
          controller: _department,
          hintText: l10n.printHeaderFieldDepartmentHint,
          maxLines: null,
          textInputAction: TextInputAction.next,
          onChanged: changed,
        ),
        SizedBox(height: spacing.md),
        LabeledTextField(
          key: const Key('printHeaderSchoolField'),
          label: l10n.printHeaderFieldSchool,
          controller: _school,
          hintText: l10n.printHeaderFieldSchoolHint,
          maxLines: null,
          textInputAction: TextInputAction.next,
          onChanged: changed,
        ),
        SizedBox(height: spacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(1);
            // Side by side on a phone; stacked on a narrow screen or with
            // large system text, so labels are never cut.
            if (constraints.maxWidth / scale < 340) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  group,
                  SizedBox(height: spacing.md),
                  schoolYear,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: group),
                SizedBox(width: spacing.sm),
                Expanded(child: schoolYear),
              ],
            );
          },
        ),
        SizedBox(height: spacing.sm),
        Text(
          l10n.printHeaderNote,
          style: theme.textTheme.bodySmall!.copyWith(color: tokens.textMuted),
        ),
      ],
    );
  }

  Widget _saveBar(AppLocalizations l10n) {
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    return Material(
      color: tokens.surface,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: tokens.border)),
          ),
          padding: EdgeInsets.fromLTRB(
            spacing.screenPaddingX,
            spacing.sm,
            spacing.screenPaddingX,
            spacing.md,
          ),
          child: AppButton(
            key: const Key('printHeaderSave'),
            label: l10n.actionSave,
            expand: true,
            loading: _saving,
            onPressed: _save,
          ),
        ),
      ),
    );
  }
}

/// [ExamHeaderPreview] of [header] with the sample exam of T02.
class _SamplePreview extends StatelessWidget {
  const _SamplePreview({required this.header});

  final PrintHeader header;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ExamHeaderPreview(
      header: buildExamHeader(
        header,
        examPeriod: l10n.printHeaderSampleExamPeriod,
        subject: l10n.printHeaderSampleSubject,
        grade: PrintHeaderScreen.sampleGrade,
        durationMin: PrintHeaderScreen.sampleDuration,
      ),
      variantCode: PrintHeaderScreen.sampleVariantCode,
    );
  }
}

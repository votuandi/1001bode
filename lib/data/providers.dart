import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/exam_set.dart';
import 'database.dart';
import 'repositories/dev_data_repository.dart';
import 'repositories/exam_set_repository.dart';
import 'repositories/question_bank_repository.dart';
import 'repositories/submission_repository.dart';
import 'repositories/tag_repository.dart';
import 'repositories/variant_repository.dart';

/// The one database connection of the app. Tests override it with an
/// in-memory database. Only lib/data/ may read it; screens use repositories.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final examSetRepositoryProvider = Provider<ExamSetRepository>(
  (ref) => ExamSetRepository(ref.watch(appDatabaseProvider)),
);

final variantRepositoryProvider = Provider<VariantRepository>(
  (ref) => VariantRepository(ref.watch(appDatabaseProvider)),
);

final submissionRepositoryProvider = Provider<SubmissionRepository>(
  (ref) => SubmissionRepository(ref.watch(appDatabaseProvider)),
);

final questionBankRepositoryProvider = Provider<QuestionBankRepository>(
  (ref) => QuestionBankRepository(ref.watch(appDatabaseProvider)),
);

final tagRepositoryProvider = Provider<TagRepository>(
  (ref) => TagRepository(ref.watch(appDatabaseProvider)),
);

final devDataRepositoryProvider = Provider<DevDataRepository>(
  (ref) => DevDataRepository(ref.watch(appDatabaseProvider)),
);

/// All exam sets, newest first; updates on every change.
final examSetsProvider = StreamProvider<List<ExamSet>>(
  (ref) => ref.watch(examSetRepositoryProvider).watchExamSets(),
);

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../repositories/board_repository.dart';
import '../../repositories/checklist_repository.dart';
import '../../repositories/column_repository.dart';
import '../../repositories/comment_repository.dart';
import '../../repositories/daily_task_repository.dart';
import '../../repositories/label_repository.dart';
import '../../repositories/task_repository.dart';
import '../../services/api_client.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final boardRepositoryProvider =
    Provider<BoardRepository>((ref) => BoardRepository(ref.watch(apiClientProvider)));

final columnRepositoryProvider =
    Provider<ColumnRepository>((ref) => ColumnRepository(ref.watch(apiClientProvider)));

final taskRepositoryProvider =
    Provider<TaskRepository>((ref) => TaskRepository(ref.watch(apiClientProvider)));

final dailyTaskRepositoryProvider =
    Provider<DailyTaskRepository>((ref) => DailyTaskRepository(ref.watch(apiClientProvider)));

final labelRepositoryProvider =
    Provider<LabelRepository>((ref) => LabelRepository(ref.watch(apiClientProvider)));

final checklistRepositoryProvider =
    Provider<ChecklistRepository>((ref) => ChecklistRepository(ref.watch(apiClientProvider)));

final commentRepositoryProvider =
    Provider<CommentRepository>((ref) => CommentRepository(ref.watch(apiClientProvider)));

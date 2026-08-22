import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/auth/auth_providers.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/board_member_repository.dart';
import '../../repositories/board_repository.dart';
import '../../repositories/checklist_repository.dart';
import '../../repositories/column_repository.dart';
import '../../repositories/comment_repository.dart';
import '../../repositories/daily_task_repository.dart';
import '../../repositories/invite_repository.dart';
import '../../repositories/label_repository.dart';
import '../../repositories/task_repository.dart';
import '../../services/api_client.dart';

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) => const FlutterSecureStorage());

// `getAccessToken`/`onUnauthorized` só leem `authNotifierProvider` dentro de
// closures — avaliadas em tempo de requisição, não durante a construção
// deste provider — então isso não cria um ciclo com
// `authRepositoryProvider` (que depende deste provider normalmente).
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    getAccessToken: () => ref.read(authNotifierProvider).valueOrNull?.accessToken,
    onUnauthorized: () => ref.read(authNotifierProvider.notifier).silentRefresh(),
  );
});

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider), ref.watch(secureStorageProvider)),
);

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

final boardMemberRepositoryProvider =
    Provider<BoardMemberRepository>((ref) => BoardMemberRepository(ref.watch(apiClientProvider)));

final inviteRepositoryProvider =
    Provider<InviteRepository>((ref) => InviteRepository(ref.watch(apiClientProvider)));

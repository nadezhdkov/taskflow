import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/providers.dart';
import '../../models/board_invite.dart';
import '../../models/board_member.dart';

final boardMembersProvider = FutureProvider.family<List<BoardMember>, String>((ref, boardId) {
  return ref.watch(boardMemberRepositoryProvider).getMembers(boardId);
});

final myInvitesProvider = FutureProvider<List<BoardInvite>>((ref) {
  return ref.watch(inviteRepositoryProvider).getMyInvites();
});

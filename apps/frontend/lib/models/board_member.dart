import 'user_profile.dart';

class BoardMember {
  final String id;
  final String boardId;
  final UserProfile user;
  final String role; // viewer | editor | owner

  BoardMember({required this.id, required this.boardId, required this.user, required this.role});

  bool get isOwner => role == 'owner';

  factory BoardMember.fromJson(Map<String, dynamic> json) => BoardMember(
        id: json['id'] as String,
        boardId: json['board_id'] as String,
        user: UserProfile.fromJson(json['user'] as Map<String, dynamic>),
        role: json['role'] as String,
      );
}

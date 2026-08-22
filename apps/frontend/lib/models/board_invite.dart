import 'board.dart';
import 'user_profile.dart';

class BoardInvite {
  final String id;
  final Board board;
  final UserProfile invitedBy;
  final String role;
  final String status;

  BoardInvite({
    required this.id,
    required this.board,
    required this.invitedBy,
    required this.role,
    required this.status,
  });

  factory BoardInvite.fromJson(Map<String, dynamic> json) => BoardInvite(
        id: json['id'] as String,
        board: Board.fromJson(json['board'] as Map<String, dynamic>),
        invitedBy: UserProfile.fromJson(json['invited_by'] as Map<String, dynamic>),
        role: json['role'] as String,
        status: json['status'] as String,
      );
}

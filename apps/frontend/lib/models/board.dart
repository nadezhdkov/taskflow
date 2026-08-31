class Board {
  final String id;
  final String name;
  final String? description;
  final String ownerId;
  final String? parentBoardId;
  final String? color;
  final String? imageUrl;

  Board({
    required this.id,
    required this.name,
    this.description,
    required this.ownerId,
    this.parentBoardId,
    this.color,
    this.imageUrl,
  });

  factory Board.fromJson(Map<String, dynamic> json) => Board(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String?,
        ownerId: json['owner_id'] as String,
        parentBoardId: json['parent_board_id'] as String?,
        color: json['color'] as String?,
        imageUrl: json['image_url'] as String?,
      );

  Map<String, dynamic> toCreateJson() => {
        'name': name,
        if (description != null) 'description': description,
        if (parentBoardId != null) 'parent_board_id': parentBoardId,
        if (color != null) 'color': color,
      };
}

class Board {
  final String id;
  final String name;
  final String? description;
  final String ownerId;

  Board({required this.id, required this.name, this.description, required this.ownerId});

  factory Board.fromJson(Map<String, dynamic> json) => Board(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String?,
        ownerId: json['owner_id'] as String,
      );

  Map<String, dynamic> toCreateJson() => {
        'name': name,
        if (description != null) 'description': description,
      };
}

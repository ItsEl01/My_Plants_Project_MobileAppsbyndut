class Plant {
  final int? id;
  final int userId;
  final String name;
  final String type;
  final int age;
  final double height;
  final String location;
  final String? description;
  final String? imageUrl;

  Plant({
    this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.age,
    required this.height,
    required this.location,
    this.description,
    this.imageUrl,
  });

  // Mengubah object Plant menjadi Map agar bisa disimpan ke SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'type': type,
      'age': age,
      'height': height,
      'location': location,
      'description': description,
      'image_url': imageUrl,
    };
  }
}
class GrowthRecord {
  final int? id;
  final int plantId;
  final DateTime date;
  final double height;
  final int leafCount;
  final String? note;
  final String? imageUrl;

  GrowthRecord({
    this.id,
    required this.plantId,
    required this.date,
    required this.height,
    required this.leafCount,
    this.note,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'plant_id': plantId,
      'date': date.toIso8601String(),
      'height': height,
      'leaf_count': leafCount,
      'note': note,
      'image_url': imageUrl,
    };
  }

  factory GrowthRecord.fromMap(Map<String, dynamic> map) {
    return GrowthRecord(
      id: map['id'] as int?,
      plantId: map['plant_id'] as int,
      date: DateTime.parse(map['date'] as String),
      height: (map['height'] as num).toDouble(),
      leafCount: map['leaf_count'] as int,
      note: map['note'] as String?,
      imageUrl: map['image_url'] as String?,
    );
  }
}

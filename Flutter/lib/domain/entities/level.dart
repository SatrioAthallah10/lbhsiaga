class Level {
  final String id;
  final String code;
  final String name;
  final int rank;
  final String? parentLevelId;
  final String geographyScope;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Level({
    required this.id,
    required this.code,
    required this.name,
    required this.rank,
    required this.parentLevelId,
    required this.geographyScope,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });
}

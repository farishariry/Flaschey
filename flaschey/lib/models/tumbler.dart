class Tumbler {
  final int id;
  final String name;
  final int capacityMl;
  final String? createdAt;

  Tumbler({
    required this.id,
    required this.name,
    required this.capacityMl,
    this.createdAt,
  });

  factory Tumbler.fromJson(Map<String, dynamic> json) {
    return Tumbler(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      capacityMl: json['capacity_ml'] as int? ?? 0,
      createdAt: json['created_at'] as String?,
    );
  }
}

/// Versi ringkas tumbler yang ditempel di dalam payload trink.
class TumblerRef {
  final int id;
  final String name;
  final int capacityMl;

  TumblerRef({required this.id, required this.name, required this.capacityMl});

  factory TumblerRef.fromJson(Map<String, dynamic> json) {
    return TumblerRef(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      capacityMl: json['capacity_ml'] as int? ?? 0,
    );
  }
}

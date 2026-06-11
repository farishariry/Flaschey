/// Ringkasan satu bulan (dari GET /memories)
class MemoryMonth {
  final String monthKey; // e.g. "2024-06"
  final String monthLabel; // e.g. "June 2024"
  final int trinkCount;
  final int totalMl;
  final int activeDays;
  final int daysInMonth;
  final double completion;

  MemoryMonth({
    required this.monthKey,
    required this.monthLabel,
    required this.trinkCount,
    required this.totalMl,
    required this.activeDays,
    required this.daysInMonth,
    required this.completion,
  });

  factory MemoryMonth.fromJson(Map<String, dynamic> json) {
    return MemoryMonth(
      monthKey: json['month_key'] as String,
      monthLabel: json['month_label'] as String,
      trinkCount: json['trink_count'] as int? ?? 0,
      totalMl: json['total_ml'] as int? ?? 0,
      activeDays: json['active_days'] as int? ?? 0,
      daysInMonth: json['days_in_month'] as int? ?? 30,
      completion: (json['completion'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// Detail satu bulan (dari GET /memories/{month})
class MemoryDetail {
  final String monthLabel;
  final MemoryStats stats;
  final Map<int, int> heatmap; // tanggal (1-31) -> total ml
  final List<MemoryTrink> trinks;

  MemoryDetail({
    required this.monthLabel,
    required this.stats,
    required this.heatmap,
    required this.trinks,
  });

  factory MemoryDetail.fromJson(Map<String, dynamic> json) {
    final heatmapJson = json['heatmap'] as Map<String, dynamic>? ?? {};
    return MemoryDetail(
      monthLabel: json['month_label'] as String? ?? '',
      stats: MemoryStats.fromJson(json['stats'] as Map<String, dynamic>),
      heatmap: heatmapJson.map(
        (key, value) => MapEntry(int.parse(key), (value as num).toInt()),
      ),
      trinks: (json['trinks'] as List<dynamic>? ?? [])
          .map((e) => MemoryTrink.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MemoryStats {
  final int totalMl;
  final int trinkCount;
  final int activeDays;
  final int bestDayMl;
  final int avgMl;

  MemoryStats({
    required this.totalMl,
    required this.trinkCount,
    required this.activeDays,
    required this.bestDayMl,
    required this.avgMl,
  });

  factory MemoryStats.fromJson(Map<String, dynamic> json) {
    return MemoryStats(
      totalMl: json['total_ml'] as int? ?? 0,
      trinkCount: json['trink_count'] as int? ?? 0,
      activeDays: json['active_days'] as int? ?? 0,
      bestDayMl: (json['best_day_ml'] as num?)?.toInt() ?? 0,
      avgMl: (json['avg_ml'] as num?)?.toInt() ?? 0,
    );
  }
}

class MemoryTrink {
  final int id;
  final int mlAmount;
  final String? photoUrl;
  final String postedAt;
  final String? tumblerName;
  final int? tumblerCapacityMl;

  MemoryTrink({
    required this.id,
    required this.mlAmount,
    this.photoUrl,
    required this.postedAt,
    this.tumblerName,
    this.tumblerCapacityMl,
  });

  factory MemoryTrink.fromJson(Map<String, dynamic> json) {
    final tumbler = json['tumbler'] as Map<String, dynamic>?;
    return MemoryTrink(
      id: json['id'] as int,
      mlAmount: json['ml_amount'] as int? ?? 0,
      photoUrl: json['photo_url'] as String?,
      postedAt: json['posted_at'] as String? ?? '',
      tumblerName: tumbler?['name'] as String?,
      tumblerCapacityMl: tumbler?['capacity_ml'] as int?,
    );
  }
}

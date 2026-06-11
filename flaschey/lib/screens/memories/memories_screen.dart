import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/memory.dart';
import '../../services/api_config.dart';
import '../../services/api_exception.dart';
import '../../services/memory_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key});

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  List<MemoryMonth> _months = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final months = await MemoryService.instance.index();
      if (!mounted) return;
      setState(() {
        _months = months;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : 'Gagal memuat memories';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, topPad + 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_stories_rounded,
                            color: Colors.white, size: 24),
                        const SizedBox(width: 10),
                        Text('Memories',
                            style: AppTextStyles.h2.copyWith(color: Colors.white)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your Trink journey, month by month.',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: Colors.white.withOpacity(0.5)),
                    ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),

            if (_isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else if (_error != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.cloud_off_rounded,
                          color: Colors.white.withOpacity(0.3), size: 48),
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: Colors.white.withOpacity(0.6)),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: _load,
                        style: TextButton.styleFrom(foregroundColor: Colors.white),
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              )
            else if (_months.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_stories_outlined,
                          size: 48, color: Colors.white.withOpacity(0.15)),
                      const SizedBox(height: 12),
                      Text('No memories yet',
                          style: AppTextStyles.labelLarge
                              .copyWith(color: Colors.white.withOpacity(0.35))),
                    ],
                  ),
                ),
              )
            else
              // Month cards
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _MonthCard(data: _months[i]),
                    childCount: _months.length,
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MONTH CARD (collapsed summary)
// ─────────────────────────────────────────────────────────────────────────────

class _MonthCard extends StatelessWidget {
  final MemoryMonth data;
  const _MonthCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final liters = (data.totalMl / 1000).toStringAsFixed(1);

    return GestureDetector(
      onTap: () => Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (_) => _MonthDetailScreen(
            monthKey: data.monthKey,
            monthLabel: data.monthLabel,
          ),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.07),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Photo grid placeholder ──────────────────────────────
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              child: SizedBox(
                height: 150,
                child: _PhotoGridPlaceholder(count: data.trinkCount),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Month + arrow
                  Row(
                    children: [
                      Text(
                        data.monthLabel,
                        style: AppTextStyles.h3.copyWith(color: Colors.white),
                      ),
                      const Spacer(),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: Colors.white.withOpacity(0.3)),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Stats row
                  Row(
                    children: [
                      _statChip(Icons.camera_alt_rounded,
                          '${data.trinkCount} Trinks'),
                      const SizedBox(width: 8),
                      _statChip(Icons.water_drop_rounded, '${liters}L'),
                      const SizedBox(width: 8),
                      _statChip(Icons.calendar_today_rounded,
                          '${data.activeDays} active days'),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Completion bar
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Monthly completion',
                            style: AppTextStyles.caption.copyWith(
                                color: Colors.white.withOpacity(0.4)),
                          ),
                          Text(
                            '${(data.completion * 100).round()}%',
                            style: AppTextStyles.caption.copyWith(
                                color: Colors.white.withOpacity(0.6),
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: data.completion.clamp(0, 1),
                          minHeight: 5,
                          backgroundColor: Colors.white.withOpacity(0.1),
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white.withOpacity(0.65)),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              )),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PHOTO GRID PLACEHOLDER (mosaic dari foto Trink)
// ─────────────────────────────────────────────────────────────────────────────

class _PhotoGridPlaceholder extends StatelessWidget {
  final int count;
  const _PhotoGridPlaceholder({required this.count});

  @override
  Widget build(BuildContext context) {
    // Tampilkan hingga 5 sel: 1 besar kiri + 4 kecil kanan
    final cells = count.clamp(1, 5);

    return Row(
      children: [
        // Foto utama (besar)
        Expanded(
          flex: 2,
          child: _photoCell(0, hasBorder: false),
        ),
        if (cells > 1) ...[
          const SizedBox(width: 2),
          Expanded(
            child: Column(
              children: [
                for (int i = 1; i < cells; i++) ...[
                  if (i > 1) const SizedBox(height: 2),
                  Expanded(child: _photoCell(i, hasBorder: false)),
                ],
                // "More" overlay on last cell if more than 5 trinks
                if (count > 5)
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _photoCell(4, hasBorder: false),
                        Container(
                          color: Colors.black.withOpacity(0.55),
                          child: Center(
                            child: Text(
                              '+${count - 4}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _photoCell(int index, {bool hasBorder = true}) {
    // Placeholder warna bervariasi
    final shades = [
      Colors.white.withOpacity(0.06),
      Colors.white.withOpacity(0.05),
      Colors.white.withOpacity(0.07),
      Colors.white.withOpacity(0.04),
      Colors.white.withOpacity(0.06),
    ];
    return Container(
      decoration: BoxDecoration(
        color: shades[index % shades.length],
      ),
      child: Center(
        child: Icon(
          Icons.camera_front_rounded,
          size: index == 0 ? 28 : 16,
          color: Colors.white.withOpacity(0.12),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MONTH DETAIL SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class _MonthDetailScreen extends StatefulWidget {
  final String monthKey; // "YYYY-MM"
  final String monthLabel;

  const _MonthDetailScreen({required this.monthKey, required this.monthLabel});

  @override
  State<_MonthDetailScreen> createState() => _MonthDetailScreenState();
}

class _MonthDetailScreenState extends State<_MonthDetailScreen> {
  MemoryDetail? _detail;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final detail = await MemoryService.instance.show(widget.monthKey);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : 'Gagal memuat detail bulan';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // App bar
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(8, topPad + 8, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_rounded,
                        color: Colors.white, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      widget.monthLabel,
                      style: AppTextStyles.h3.copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (_isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else if (_error != null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.cloud_off_rounded,
                        color: Colors.white.withOpacity(0.3), size: 48),
                    const SizedBox(height: 16),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: Colors.white.withOpacity(0.6)),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: _load,
                      style: TextButton.styleFrom(foregroundColor: Colors.white),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            )
          else
            ..._buildContent(_detail!),
        ],
      ),
    );
  }

  List<Widget> _buildContent(MemoryDetail detail) {
    final stats = detail.stats;
    final liters = (stats.totalMl / 1000).toStringAsFixed(1);
    final year = int.parse(widget.monthKey.split('-')[0]);
    final month = int.parse(widget.monthKey.split('-')[1]);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final completionPct =
        daysInMonth > 0 ? stats.activeDays / daysInMonth : 0.0;

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        sliver: SliverList(
          delegate: SliverChildListDelegate([
            // ── Summary stats ──────────────────────────────────
            _SectionLabel('Overview'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                    child: _StatCard(
                  icon: Icons.camera_alt_rounded,
                  value: '${stats.trinkCount}',
                  label: 'Trinks',
                )),
                const SizedBox(width: 10),
                Expanded(
                    child: _StatCard(
                  icon: Icons.water_drop_rounded,
                  value: '${liters}L',
                  label: 'Total water',
                )),
                const SizedBox(width: 10),
                Expanded(
                    child: _StatCard(
                  icon: Icons.local_fire_department_rounded,
                  value: '${stats.activeDays}d',
                  label: 'Active days',
                )),
              ],
            ),

            const SizedBox(height: 8),

            // Completion card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.07),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${stats.activeDays} / $daysInMonth days',
                        style: AppTextStyles.labelLarge
                            .copyWith(color: Colors.white),
                      ),
                      Text(
                        '${(completionPct * 100).round()}% completion',
                        style: AppTextStyles.labelMedium.copyWith(
                            color: Colors.white.withOpacity(0.55)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: completionPct.clamp(0, 1),
                      minHeight: 8,
                      backgroundColor: Colors.white.withOpacity(0.1),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Calendar heatmap ───────────────────────────────
            _SectionLabel('Activity'),
            const SizedBox(height: 10),
            _CalendarHeatmap(
              heatmap: detail.heatmap,
              year: year,
              month: month,
              daysInMonth: daysInMonth,
            ),

            const SizedBox(height: 24),

            // ── Trink list ─────────────────────────────────────
            _SectionLabel('All Trinks'),
            const SizedBox(height: 10),
          ]),
        ),
      ),

      // Trink entries
      if (detail.trinks.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text(
                'No trinks recorded this month.',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: Colors.white.withOpacity(0.4)),
              ),
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _TrinkTile(entry: detail.trinks[i]),
              ),
              childCount: detail.trinks.length,
            ),
          ),
        ),

      const SliverToBoxAdapter(child: SizedBox(height: 100)),
    ];
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.labelLarge.copyWith(
        color: Colors.white.withOpacity(0.45),
        letterSpacing: 0.5,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _StatCard(
      {required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.white.withOpacity(0.5)),
          const SizedBox(height: 8),
          Text(value,
              style: AppTextStyles.h3.copyWith(color: Colors.white)),
          const SizedBox(height: 2),
          Text(label,
              style: AppTextStyles.caption
                  .copyWith(color: Colors.white.withOpacity(0.4))),
        ],
      ),
    );
  }
}

class _CalendarHeatmap extends StatelessWidget {
  final Map<int, int> heatmap;
  final int year;
  final int month;
  final int daysInMonth;

  const _CalendarHeatmap({
    required this.heatmap,
    required this.year,
    required this.month,
    required this.daysInMonth,
  });

  @override
  Widget build(BuildContext context) {
    final trinkedDays =
        heatmap.entries.where((e) => e.value > 0).map((e) => e.key).toSet();

    // Day-of-week offset untuk bulan ini (0=Sun … 6=Sat)
    final firstWeekday = DateTime(year, month, 1).weekday % 7; // 0=Sun

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          // Day labels
          Row(
            children: ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa']
                .map((d) => Expanded(
                      child: Center(
                        child: Text(d,
                            style: AppTextStyles.caption.copyWith(
                                color: Colors.white.withOpacity(0.3))),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),

          // Day cells
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 5,
              crossAxisSpacing: 5,
            ),
            itemCount: firstWeekday + daysInMonth,
            itemBuilder: (context, index) {
              if (index < firstWeekday) return const SizedBox();
              final day = index - firstWeekday + 1;
              final hasTrink = trinkedDays.contains(day);
              final now = DateTime.now();
              final isToday =
                  day == now.day && month == now.month && year == now.year;

              return Container(
                decoration: BoxDecoration(
                  color: hasTrink
                      ? Colors.white.withOpacity(0.85)
                      : Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(6),
                  border: isToday
                      ? Border.all(
                          color: Colors.white.withOpacity(0.6), width: 1.5)
                      : null,
                ),
                child: Center(
                  child: Text(
                    '$day',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: hasTrink
                          ? AppColors.primaryDark
                          : Colors.white.withOpacity(0.3),
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 6),
              Text('Trinked',
                  style: AppTextStyles.caption
                      .copyWith(color: Colors.white.withOpacity(0.4))),
              const SizedBox(width: 14),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 6),
              Text('Missed',
                  style: AppTextStyles.caption
                      .copyWith(color: Colors.white.withOpacity(0.4))),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrinkTile extends StatelessWidget {
  final MemoryTrink entry;
  const _TrinkTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final postedAt = DateTime.tryParse(entry.postedAt)?.toLocal();
    final dateStr = postedAt != null ? DateFormat('EEE, MMM d').format(postedAt) : '';
    final timeStr = postedAt != null ? DateFormat('HH:mm').format(postedAt) : '';
    final photoUrl = (entry.photoUrl != null && entry.photoUrl!.isNotEmpty)
        ? '${ApiConfig.storageBaseUrl}${entry.photoUrl}'
        : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          // Photo
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 52,
              height: 52,
              child: photoUrl != null
                  ? CachedNetworkImage(
                      imageUrl: photoUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        color: Colors.white.withOpacity(0.08),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: Colors.white.withOpacity(0.08),
                        child: Icon(Icons.camera_front_rounded,
                            size: 22, color: Colors.white.withOpacity(0.18)),
                      ),
                    )
                  : Container(
                      color: Colors.white.withOpacity(0.08),
                      child: Icon(Icons.camera_front_rounded,
                          size: 22, color: Colors.white.withOpacity(0.18)),
                    ),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateStr,
                  style: AppTextStyles.labelLarge
                      .copyWith(color: Colors.white),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(Icons.access_time_rounded,
                        size: 11,
                        color: Colors.white.withOpacity(0.35)),
                    const SizedBox(width: 3),
                    Text(
                      timeStr,
                      style: AppTextStyles.caption.copyWith(
                          color: Colors.white.withOpacity(0.4)),
                    ),
                    if (entry.tumblerName != null) ...[
                      const SizedBox(width: 10),
                      Icon(Icons.local_drink_rounded,
                          size: 11,
                          color: Colors.white.withOpacity(0.35)),
                      const SizedBox(width: 3),
                      Text(
                        entry.tumblerName!,
                        style: AppTextStyles.caption.copyWith(
                            color: Colors.white.withOpacity(0.4)),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          Text(
            '${entry.mlAmount} ml',
            style: AppTextStyles.labelMedium
                .copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

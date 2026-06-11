import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

class TumblerGalleryScreen extends StatefulWidget {
  const TumblerGalleryScreen({super.key});

  @override
  State<TumblerGalleryScreen> createState() => _TumblerGalleryScreenState();
}

class _TumblerGalleryScreenState extends State<TumblerGalleryScreen> {
  final List<Map<String, dynamic>> _tumblers = [
    {
      'name': 'Hydro Flask 32oz',
      'nickname': 'Si Biru',
      'capacity': 946,
      'imageUrl': null,
      'trinkCount': 28,
      'isActive': true,
    },
    {
      'name': 'Stanley Quencher',
      'nickname': 'Stanley Pink',
      'capacity': 1182,
      'imageUrl': null,
      'trinkCount': 14,
      'isActive': false,
    },
  ];

  void _showAddTumblerSheet() {
    final nameController = TextEditingController();
    final nicknameController = TextEditingController();
    int capacity = 500;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text('Tambah Tumbler 🫙', style: AppTextStyles.h3),
              const SizedBox(height: 20),

              // Upload foto placeholder
              GestureDetector(
                onTap: () {
                  // TODO: image_picker
                },
                child: Container(
                  width: double.infinity,
                  height: 140,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.border,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        color: AppColors.textHint,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Upload foto tumbler',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Nama tumbler
              TextField(
                controller: nameController,
                style: AppTextStyles.bodyMedium,
                decoration: const InputDecoration(
                  labelText: 'Nama tumbler',
                  hintText: 'Contoh: Hydro Flask 32oz',
                ),
              ),
              const SizedBox(height: 12),

              // Nickname
              TextField(
                controller: nicknameController,
                style: AppTextStyles.bodyMedium,
                decoration: const InputDecoration(
                  labelText: 'Nickname (opsional)',
                  hintText: 'Contoh: Si Biru',
                ),
              ),
              const SizedBox(height: 12),

              // Kapasitas
              Row(
                children: [
                  Text('Kapasitas: ', style: AppTextStyles.labelMedium),
                  Text(
                    '${capacity}ml',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              Slider(
                value: capacity.toDouble(),
                min: 250,
                max: 2000,
                divisions: 7,
                activeColor: AppColors.primary,
                inactiveColor: AppColors.surfaceVariant,
                onChanged: (v) => setModalState(() => capacity = v.round()),
              ),

              const SizedBox(height: 8),

              ElevatedButton(
                onPressed: () {
                  if (nameController.text.isNotEmpty) {
                    setState(() {
                      _tumblers.add({
                        'name': nameController.text,
                        'nickname': nicknameController.text.isEmpty
                            ? nameController.text
                            : nicknameController.text,
                        'capacity': capacity,
                        'imageUrl': null,
                        'trinkCount': 0,
                        'isActive': false,
                      });
                    });
                    Navigator.pop(context);
                  }
                },
                child: const Text('Tambah Tumbler'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Tumbler Gallery'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: _showAddTumblerSheet,
          ),
        ],
      ),
      body: _tumblers.isEmpty
          ? _buildEmpty()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _tumblers.length,
              itemBuilder: (context, index) =>
                  _buildTumblerCard(_tumblers[index], index),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTumblerSheet,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          'Tambah Tumbler',
          style: AppTextStyles.labelMedium.copyWith(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🫙', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text('Belum ada tumbler', style: AppTextStyles.h3),
          const SizedBox(height: 8),
          Text(
            'Tambahkan tumbler favoritmu\ndan mulai Trink!',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTumblerCard(Map<String, dynamic> tumbler, int index) {
    final isActive = tumbler['isActive'] as bool;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? AppColors.primary : AppColors.border,
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          // Gambar tumbler
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Text('🫙', style: TextStyle(fontSize: 32)),
            ),
          ),

          const SizedBox(width: 14),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tumbler['nickname'],
                        style: AppTextStyles.h4,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isActive)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Aktif',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
                Text(
                  tumbler['name'],
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _chip('💧 ${tumbler['capacity']}ml'),
                    const SizedBox(width: 6),
                    _chip('📸 ${tumbler['trinkCount']}x Trink'),
                  ],
                ),
              ],
            ),
          ),

          // Menu
          PopupMenuButton(
            icon: const Icon(Icons.more_vert, color: AppColors.textHint),
            color: AppColors.surface,
            itemBuilder: (_) => [
              PopupMenuItem(
                onTap: () {
                  setState(() {
                    for (var t in _tumblers) {
                      t['isActive'] = false;
                    }
                    _tumblers[index]['isActive'] = true;
                  });
                },
                child: const Text('Set sebagai aktif'),
              ),
              const PopupMenuItem(child: Text('Edit')),
              PopupMenuItem(
                onTap: () => setState(() => _tumblers.removeAt(index)),
                child: Text(
                  'Hapus',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: AppTextStyles.caption),
    );
  }
}

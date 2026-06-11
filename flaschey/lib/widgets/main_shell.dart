import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../routes/app_router.dart';

class MainShell extends StatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<_NavItem> _navItems = const [
    _NavItem(route: AppRoutes.home,        icon: Icons.home_rounded,        label: 'Home'),
    _NavItem(route: AppRoutes.leaderboard, icon: Icons.leaderboard_rounded,  label: 'Rank'),
    _NavItem(route: AppRoutes.trinkCamera, icon: null,                       label: 'Trink',   isTrink: true),
    _NavItem(route: AppRoutes.memories,    icon: Icons.auto_stories_rounded, label: 'Memories'),
    _NavItem(route: AppRoutes.profile,     icon: Icons.person_rounded,       label: 'Profile'),
  ];

  void _onTap(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
    context.go(_navItems[index].route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,  // konten masuk di balik nav bar (transparan)
      body: widget.child,
      bottomNavigationBar: _PillNavBar(
        currentIndex: _currentIndex,
        items: _navItems,
        onTap: _onTap,
      ),
    );
  }
}

// ─── Pill Nav Bar ────────────────────────────────────────────────────────────

class _PillNavBar extends StatelessWidget {
  final int currentIndex;
  final List<_NavItem> items;
  final ValueChanged<int> onTap;

  const _PillNavBar({
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottomPadding + 12),
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: AppColors.primaryDark,
          borderRadius: BorderRadius.circular(36),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
        child: Row(
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isActive = currentIndex == index;

            return Expanded(
              child: GestureDetector(
                onTap: () => onTap(index),
                behavior: HitTestBehavior.opaque,
                child: item.isTrink
                    ? _TrinkTab(isActive: isActive)
                    : _NavTab(item: item, isActive: isActive),
              ),
            );
          }),
        ),
      ),
    );
  }
}

// Tab biasa
class _NavTab extends StatelessWidget {
  final _NavItem item;
  final bool isActive;

  const _NavTab({required this.item, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isActive ? Colors.white.withOpacity(0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedScale(
            scale: isActive ? 1.1 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: Icon(
              item.icon,
              size: 22,
              color: isActive ? Colors.white : Colors.white.withOpacity(0.4),
            ),
          ),
          if (isActive) ...[
            const SizedBox(height: 2),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Tab Trink (tengah) — pakai icon-light.png
class _TrinkTab extends StatelessWidget {
  final bool isActive;
  const _TrinkTab({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.white.withOpacity(0.15),
          shape: BoxShape.circle,
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
          border: Border.all(
            color: Colors.white.withOpacity(isActive ? 0 : 0.2),
          ),
        ),
        padding: const EdgeInsets.all(10),
        child: Image.asset(
          'assets/images/icon-light.png',
          color: isActive ? AppColors.primaryDark : Colors.white.withOpacity(0.7),
        ),
      ),
    );
  }
}

class _NavItem {
  final String route;
  final IconData? icon;
  final String label;
  final bool isTrink;

  const _NavItem({
    required this.route,
    required this.icon,
    required this.label,
    this.isTrink = false,
  });
}

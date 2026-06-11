import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../routes/app_router.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late AnimationController _illustrationController;
  late Animation<double> _illustrationAnim;

  final List<_OnboardingData> _pages = const [
    _OnboardingData(
      type: IllustrationType.hydration,
      title: 'Track Your\nHydration',
      subtitle:
          'Set your daily goal, log every sip, and get nudged when it\'s time to drink up. No more forgetting, no more excuses.',
    ),
    _OnboardingData(
      type: IllustrationType.friends,
      title: 'Trink With\nYour Friends',
      subtitle:
          'Add your crew and see who\'s actually staying hydrated. Healthy habits hit different when you\'re not alone.',
    ),
    _OnboardingData(
      type: IllustrationType.leaderboard,
      title: 'Top the Leaderboard\n& Stay Healthy',
      subtitle:
          'Drink up, rack up points, and climb to the top. Outsip your friends and make staying healthy fun.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _illustrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _illustrationAnim = CurvedAnimation(
      parent: _illustrationController,
      curve: Curves.easeOut,
    );
    _illustrationController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _illustrationController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      context.go(AppRoutes.login);
    }
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
    _illustrationController.reset();
    _illustrationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Dekorasi background: lingkaran besar samar di pojok
          Positioned(
            top: -size.width * 0.3,
            right: -size.width * 0.3,
            child: Container(
              width: size.width * 0.8,
              height: size.width * 0.8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
          Positioned(
            bottom: -size.width * 0.2,
            left: -size.width * 0.2,
            child: Container(
              width: size.width * 0.6,
              height: size.width * 0.6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.04),
              ),
            ),
          ),

          // Konten utama
          Column(
            children: [
              // Ilustrasi — atas 55% layar
              SizedBox(
                height: size.height * 0.55,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    return FadeTransition(
                      opacity: _illustrationAnim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.06),
                          end: Offset.zero,
                        ).animate(_illustrationAnim),
                        child: _buildIllustration(_pages[index].type),
                      ),
                    );
                  },
                ),
              ),

              // Teks — bawah 45% layar
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 0),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    switchInCurve: Curves.easeOut,
                    child: _buildText(_pages[_currentPage], _currentPage),
                  ),
                ),
              ),
            ],
          ),

          // Skip button
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            right: 16,
            child: TextButton(
              onPressed: () => context.go(AppRoutes.login),
              child: Text(
                'Skip',
                style: AppTextStyles.labelLarge.copyWith(
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildText(_OnboardingData page, int key) {
    return Column(
      key: ValueKey(key),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),

        // Dot indicator
        Row(
          children: List.generate(
            _pages.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(right: 6),
              width: _currentPage == i ? 28 : 8,
              height: 6,
              decoration: BoxDecoration(
                color: _currentPage == i
                    ? Colors.white
                    : Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        Text(
          page.title,
          style: AppTextStyles.h1.copyWith(
            color: Colors.white,
            height: 1.2,
            fontSize: 32,
          ),
        ),

        const SizedBox(height: 16),

        Text(
          page.subtitle,
          style: AppTextStyles.bodyLarge.copyWith(
            color: Colors.white.withOpacity(0.65),
            height: 1.6,
          ),
        ),

        const Spacer(),

        // Tombol
        Padding(
          padding: const EdgeInsets.only(bottom: 40),
          child: ElevatedButton(
            onPressed: _nextPage,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryDark,
              minimumSize: const Size(double.infinity, 54),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: Text(
              _currentPage == _pages.length - 1 ? 'Get Started' : 'Continue',
              style: AppTextStyles.button.copyWith(
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Ilustrasi per halaman ───────────────────────────────────────────────

  Widget _buildIllustration(IllustrationType type) {
    switch (type) {
      case IllustrationType.hydration:
        return _HydrationIllustration();
      case IllustrationType.friends:
        return _FriendsIllustration();
      case IllustrationType.leaderboard:
        return _LeaderboardIllustration();
    }
  }
}

// ─── Data model ─────────────────────────────────────────────────────────────

enum IllustrationType { hydration, friends, leaderboard }

class _OnboardingData {
  final IllustrationType type;
  final String title;
  final String subtitle;

  const _OnboardingData({
    required this.type,
    required this.title,
    required this.subtitle,
  });
}

// ─── Ilustrasi 1: Hydration Tracking ────────────────────────────────────────

class _HydrationIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Botol air dengan fill
          Stack(
            alignment: Alignment.center,
            children: [
              // Glow
              Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
              // Icon botol
              Icon(
                Icons.water_drop_rounded,
                size: 80,
                color: Colors.white,
              ),
            ],
          ),

          const SizedBox(height: 36),

          // Progress bar hidrasi
          Container(
            width: 220,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Daily Goal',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '1.5L / 2L',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: 0.75,
                    minHeight: 10,
                    backgroundColor: Colors.white.withOpacity(0.15),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _pill('08:00', true),
                    _pill('11:00', true),
                    _pill('14:00', true),
                    _pill('17:00', false),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String time, bool done) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: done ? Colors.white : Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        time,
        style: TextStyle(
          fontSize: 9,
          color: done ? AppColors.primaryDark : Colors.white.withOpacity(0.4),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─── Ilustrasi 2: Friends ────────────────────────────────────────────────────

class _FriendsIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 280,
        height: 260,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Garis penghubung antar avatar
            Positioned.fill(
              child: CustomPaint(painter: _ConnectionPainter()),
            ),

            // Avatar tengah (kamu)
            Positioned(
              top: 80,
              left: 0,
              right: 0,
              child: Center(child: _avatar('You', 56, Colors.white, true)),
            ),

            // Avatar kiri atas
            Positioned(
              top: 10,
              left: 20,
              child: _avatar('Aul', 44, Colors.white.withOpacity(0.8), false),
            ),

            // Avatar kanan atas
            Positioned(
              top: 10,
              right: 20,
              child: _avatar('Riz', 44, Colors.white.withOpacity(0.8), false),
            ),

            // Avatar kiri bawah
            Positioned(
              bottom: 10,
              left: 30,
              child: _avatar('Bud', 44, Colors.white.withOpacity(0.8), false),
            ),

            // Avatar kanan bawah
            Positioned(
              bottom: 10,
              right: 30,
              child: _avatar('San', 44, Colors.white.withOpacity(0.8), false),
            ),

            // Badge "Trink'd" di tengah
            Positioned(
              top: 120,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_rounded,
                        size: 14, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      'Trink\'d',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _avatar(String name, double size, Color color, bool isCenter) {
    return Column(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(isCenter ? 0.2 : 0.12),
            border: Border.all(
              color: color.withOpacity(isCenter ? 1 : 0.5),
              width: isCenter ? 2.5 : 1.5,
            ),
          ),
          child: Center(
            child: Text(
              name.substring(0, 1),
              style: TextStyle(
                color: Colors.white,
                fontSize: isCenter ? 20 : 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          name,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _ConnectionPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.12)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, 107);

    // Garis ke setiap avatar
    canvas.drawLine(center, const Offset(42, 32), paint);
    canvas.drawLine(center, Offset(size.width - 42, 32), paint);
    canvas.drawLine(center, Offset(52, size.height - 32), paint);
    canvas.drawLine(center, Offset(size.width - 52, size.height - 32), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Ilustrasi 3: Leaderboard ────────────────────────────────────────────────

class _LeaderboardIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Podium
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _podiumColumn('2nd', 'Riz', 80, Colors.white.withOpacity(0.5)),
              const SizedBox(width: 8),
              _podiumColumn('1st', 'You', 110, Colors.white),
              const SizedBox(width: 8),
              _podiumColumn('3rd', 'Aul', 60, Colors.white.withOpacity(0.4)),
            ],
          ),

          const SizedBox(height: 32),

          // List rank
          Container(
            width: 240,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
            child: Column(
              children: [
                _rankRow('#4', 'Bud', '1.8L'),
                const SizedBox(height: 8),
                _rankRow('#5', 'San', '1.6L'),
                const SizedBox(height: 8),
                _rankRow('#6', 'Din', '1.2L'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _podiumColumn(String rank, String name, double height, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Avatar
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.15),
            border: Border.all(color: color, width: 1.5),
          ),
          child: Center(
            child: Text(
              name.substring(0, 1),
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          rank,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        // Podium bar
        Container(
          width: 60,
          height: height,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
        ),
      ],
    );
  }

  Widget _rankRow(String rank, String name, String ml) {
    return Row(
      children: [
        Text(
          rank,
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.1),
          ),
          child: Center(
            child: Text(
              name.substring(0, 1),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          name,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
        const Spacer(),
        Text(
          ml,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

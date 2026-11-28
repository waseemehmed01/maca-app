import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../theme/maca_theme.dart';
import '../widgets/ambient_mesh_bg.dart';

class IntroSlidesScreen extends StatefulWidget {
  const IntroSlidesScreen({super.key});

  @override
  State<IntroSlidesScreen> createState() => _IntroSlidesScreenState();
}

class _IntroSlidesScreenState extends State<IntroSlidesScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _floatController;
  Timer? _tickerTimer;
  int _currentPage = 0;
  int _tickerIndex = 0;

  final List<Map<String, String>> _liveJoins = const [
    {'name': 'Ayaan', 'campus': 'SRM Welkin • Baramulla'},
    {'name': 'Zoya', 'campus': 'Women’s College • Srinagar'},
    {'name': 'Hanan', 'campus': 'NIT Srinagar • Hazratbal'},
    {'name': 'Mehak', 'campus': 'St. Joseph’s • Baramulla'},
    {'name': 'Faizan', 'campus': 'GDC Anantnag • Anantnag'},
  ];

  final List<Map<String, dynamic>> _slides = const [
    {
      'tag': '327 KASHMIR CAMPUSES',
      'title': 'Drop your vibe.',
      'subtitle':
          'Discover real students from your own Higher Secondary School, College, or University.',
      'primary': MacaColors.crimsonCoral,
      'secondary': MacaColors.amberGold,
    },
    {
      'tag': 'SAME CAMPUS PRIORITY',
      'title': 'Find your campus spark.',
      'subtitle':
          'Schools and Colleges stay in separate peer circles across all 10 districts of Kashmir.',
      'primary': MacaColors.twilightViolet,
      'secondary': MacaColors.crimsonCoral,
    },
    {
      'tag': 'BLUR UNTIL MATCH',
      'title': 'Turn a near miss into a match.',
      'subtitle':
          'Keep your photo softly blurred until you both spark. Private, bold, and built for Kashmir.',
      'primary': MacaColors.twilightViolet,
      'secondary': MacaColors.mintPulse,
    },
  ];

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _tickerTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) {
        setState(() => _tickerIndex = (_tickerIndex + 1) % _liveJoins.length);
      }
    });
  }

  @override
  void dispose() {
    _tickerTimer?.cancel();
    _floatController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    HapticFeedback.lightImpact();
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutExpo,
      );
    } else {
      context.push('/auth');
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeSlide = _slides[_currentPage];
    final ticker = _liveJoins[_tickerIndex];

    return Scaffold(
      backgroundColor: MacaColors.obsidian,
      body: AmbientMeshBg(
        accentPrimary: activeSlide['primary'] as Color,
        accentSecondary: activeSlide['secondary'] as Color,
        child: SafeArea(
          child: Column(
            children: [
              // Top bar with Maca logo + Skip
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            'assets/maca_logo.jpg',
                            width: 30,
                            height: 30,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'maca',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () => context.push('/auth'),
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          color: MacaColors.mutedText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Live Join FOMO Ticker Bar
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: Container(
                  key: ValueKey(_tickerIndex),
                  margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: MacaColors.mintPulse,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${ticker['name']} joined  •  ',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: MacaColors.iceWhite,
                        ),
                      ),
                      Text(
                        ticker['campus']!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: MacaColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 3D Perspective Diorama Slides
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (idx) => setState(() => _currentPage = idx),
                  itemBuilder: (context, idx) {
                    final item = _slides[idx];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 26),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            height: 270,
                            child: AnimatedBuilder(
                              animation: _floatController,
                              builder: (context, _) {
                                final t = _floatController.value * 2 * math.pi;
                                final tiltY = math.sin(t) * 0.14;
                                final tiltX = math.cos(t) * 0.08;
                                final floatY = math.sin(t) * 8.0;
                                return Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..setEntry(3, 2, 0.0014)
                                    ..rotateY(tiltY)
                                    ..rotateX(tiltX)
                                    ..translate(0.0, floatY),
                                  child: _build3DStage(idx),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 22),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: (item['primary'] as Color)
                                  .withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: (item['primary'] as Color)
                                    .withValues(alpha: 0.4),
                              ),
                            ),
                            child: Text(
                              item['tag'] as String,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                                color: item['primary'] as Color,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            item['title'] as String,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              height: 1.12,
                              letterSpacing: -0.6,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            item['subtitle'] as String,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.45,
                              color: MacaColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Bottom 30% Thumb-Zone CTA
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 6, 24, 28),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_slides.length, (i) {
                        final active = i == _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 28 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: active
                                ? (activeSlide['primary'] as Color)
                                : Colors.white.withValues(alpha: 0.2),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _next,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MacaColors.crimsonCoral,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          _currentPage == _slides.length - 1
                              ? 'Enter Maca'
                              : 'Continue',
                          style: const TextStyle(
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
      ),
    );
  }

  Widget _build3DStage(int idx) {
    if (idx == 0) {
      // Slide 1: Layered 3D Campus Vibe Card Stack
      return Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -0.11,
            child: _glassCard(
              width: 215,
              height: 225,
              gradient: const [Color(0x337C3AED), Color(0x110B0A10)],
              child: const SizedBox(),
            ),
          ),
          Transform.rotate(
            angle: 0.05,
            child: _glassCard(
              width: 225,
              height: 235,
              gradient: const [Color(0x55FF3B6B), Color(0x22F59E0B)],
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _pillTag('SRM Welkin', MacaColors.amberGold),
                        const Text(
                          '98% Vibe',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: MacaColors.iceWhite,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Text(
                      'Sana, 17',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Baramulla • Higher Secondary',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFCBD5E1),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _pillTag('Coffee', Colors.white),
                        const SizedBox(width: 6),
                        _pillTag('Late Drives', Colors.white),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    } else if (idx == 1) {
      // Slide 2: Twin Mate-Connection Spark Cards
      return Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 16,
            top: 24,
            child: Transform.rotate(
              angle: -0.14,
              child: _glassCard(
                width: 145,
                height: 185,
                gradient: const [Color(0x557C3AED), Color(0x22151324)],
                child: const Padding(
                  padding: EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Color(0x44FF3B6B),
                        child: Text('A',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 18)),
                      ),
                      Spacer(),
                      Text('Ayaan',
                          style: TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16)),
                      Text('Same Campus',
                          style: TextStyle(
                              fontSize: 11, color: MacaColors.mintPulse)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 20,
            child: Transform.rotate(
              angle: 0.12,
              child: _glassCard(
                width: 145,
                height: 185,
                gradient: const [Color(0x55FF3B6B), Color(0x227C3AED)],
                child: const Padding(
                  padding: EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Color(0x447C3AED),
                        child: Text('Z',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 18)),
                      ),
                      Spacer(),
                      Text('Zoya',
                          style: TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16)),
                      Text('Mutual Spark',
                          style: TextStyle(
                              fontSize: 11, color: MacaColors.amberGold)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: MacaColors.obsidian.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: MacaColors.crimsonCoral, width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: MacaColors.crimsonCoral.withValues(alpha: 0.45),
                  blurRadius: 20,
                ),
              ],
            ),
            child: const Text(
              'IT’S A SPARK',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
                color: MacaColors.iceWhite,
              ),
            ),
          ),
        ],
      );
    } else {
      // Slide 3: Frosted Blur-Until-Match Privacy Card
      return _glassCard(
        width: 235,
        height: 235,
        gradient: const [Color(0x447C3AED), Color(0x332DD4BF)],
        child: Stack(
          children: [
            Center(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [MacaColors.crimsonCoral, MacaColors.twilightViolet],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: MacaColors.twilightViolet.withValues(alpha: 0.5),
                      blurRadius: 36,
                    ),
                  ],
                ),
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  color: Colors.black.withValues(alpha: 0.18),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: _pillTag('PRIVACY ON', MacaColors.mintPulse),
                      ),
                      const Column(
                        children: [
                          Text(
                            'Blurred Until Match',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Only mutual sparks see your clear photo',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFFCBD5E1),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _glassCard({
    required double width,
    required double height,
    required List<Color> gradient,
    required Widget child,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _pillTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

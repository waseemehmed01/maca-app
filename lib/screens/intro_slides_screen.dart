import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../theme/maca_theme.dart';

class _SlideData {
  final String tag;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> orbColors;

  const _SlideData({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.orbColors,
  });
}

class IntroSlidesScreen extends StatefulWidget {
  const IntroSlidesScreen({super.key});

  @override
  State<IntroSlidesScreen> createState() => _IntroSlidesScreenState();
}

class _IntroSlidesScreenState extends State<IntroSlidesScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_SlideData> _slides = const [
    _SlideData(
      tag: 'KASHMIR CAMPUSES',
      title: 'Drop your vibe',
      subtitle: 'Connect with students from your own school, college, or university.',
      icon: Icons.auto_awesome_rounded,
      orbColors: [MacaColors.crimsonCoral, MacaColors.amberGold],
    ),
    _SlideData(
      tag: 'REAL PEER CIRCLES',
      title: 'Find your campus match',
      subtitle: 'Separate spaces for Higher Secondary Schools and Colleges across 10 districts.',
      icon: Icons.favorite_rounded,
      orbColors: [MacaColors.twilightViolet, MacaColors.crimsonCoral],
    ),
    _SlideData(
      tag: 'PRIVACY FIRST',
      title: 'Turn a near miss into a match',
      subtitle: 'Stay blurred until you both spark. Safe, private, and built for Kashmir.',
      icon: Icons.nights_stay_rounded,
      orbColors: [MacaColors.twilightViolet, Color(0xFF38BDF8)],
    ),
  ];

  void _next() {
    HapticFeedback.lightImpact();
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutExpo,
      );
    } else {
      context.push('/auth');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_currentPage];
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [MacaColors.midnightIndigo, MacaColors.obsidian],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'maca',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.push('/auth'),
                      child: const Text(
                        'Skip',
                        style: TextStyle(color: MacaColors.mutedText),
                      ),
                    ),
                  ],
                ),
              ),

              // Centerpiece slides
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (idx) => setState(() => _currentPage = idx),
                  itemBuilder: (context, idx) {
                    final item = _slides[idx];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Frosted 3D-style floating stage
                          Container(
                            width: 230,
                            height: 230,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(36),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  item.orbColors[0].withValues(alpha: 0.28),
                                  item.orbColors[1].withValues(alpha: 0.14),
                                ],
                              ),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.12),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: item.orbColors[0].withValues(alpha: 0.25),
                                  blurRadius: 42,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                            child: Icon(
                              item.icon,
                              size: 86,
                              color: MacaColors.iceWhite,
                            ),
                          ),
                          const SizedBox(height: 36),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              item.tag,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                                color: MacaColors.crimsonCoral,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            item.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            item.subtitle,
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

              // Dots + Bottom 30% Thumb-Zone CTA (Fitts's Law: 56dp height)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_slides.length, (i) {
                        final active = i == _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: active ? 26 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: active
                                ? slide.orbColors[0]
                                : Colors.white.withValues(alpha: 0.2),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 24),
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
                              ? 'Get Started'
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
}

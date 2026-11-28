import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../theme/maca_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeIn;
  late final Animation<double> _scaleIn;
  String _statusText = 'Connecting to Kashmir campuses...';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeOutExpo);
    _scaleIn = Tween<double>(begin: 0.92, end: 1.0).animate(_fadeIn);
    _controller.forward();
    _pingBackendAndProceed();
  }

  Future<void> _pingBackendAndProceed() async {
    try {
      final res = await http
          .get(Uri.parse('${AppConfig.apiBaseUrl}/health'))
          .timeout(const Duration(seconds: 3));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final count = data['campuses_seeded'] ?? 327;
        if (mounted) {
          setState(() => _statusText = '$count Kashmir Campuses Live');
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _statusText = '327 Kashmir Campuses Ready');
      }
    }

    await Future.delayed(const Duration(milliseconds: 2200));
    if (mounted) {
      context.go('/intro');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.0, -0.2),
            radius: 1.15,
            colors: [
              MacaColors.midnightIndigo,
              MacaColors.obsidian,
            ],
          ),
        ),
        child: Stack(
          children: [
            // Ambient glow orb
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: MacaColors.twilightViolet.withValues(alpha: 0.16),
                ),
              ),
            ),
            Positioned(
              bottom: -90,
              left: -60,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: MacaColors.crimsonCoral.withValues(alpha: 0.14),
                ),
              ),
            ),
            Center(
              child: FadeTransition(
                opacity: _fadeIn,
                child: ScaleTransition(
                  scale: _scaleIn,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Uses locked opening GIF if placed at assets/maca_splash.gif
                      Image.asset(
                        'assets/maca_splash.gif',
                        width: 240,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => _buildFallbackWordmark(),
                      ),
                      const SizedBox(height: 28),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: MacaColors.crimsonCoral,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _statusText,
                            style: const TextStyle(
                              color: MacaColors.mutedText,
                              fontSize: 13,
                              letterSpacing: 0.3,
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
      ),
    );
  }

  Widget _buildFallbackWordmark() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [
              MacaColors.iceWhite,
              MacaColors.crimsonCoral,
              MacaColors.twilightViolet,
            ],
          ).createShader(bounds),
          child: const Text(
            'maca',
            style: TextStyle(
              fontSize: 58,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.5,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

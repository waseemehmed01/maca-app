import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../theme/maca_theme.dart';
import '../widgets/ambient_mesh_bg.dart';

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
  String _statusText = 'Syncing Kashmir campuses...';
  bool _isLive = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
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
          setState(() {
            _isLive = true;
            _statusText = '$count Kashmir Campuses Live';
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLive = false;
          _statusText = '327 Kashmir Campuses Ready';
        });
      }
    }

    await Future.delayed(const Duration(milliseconds: 2400));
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
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: MacaColors.obsidian,
      body: AmbientMeshBg(
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              FadeTransition(
                opacity: _fadeIn,
                child: ScaleTransition(
                  scale: _scaleIn,
                  child: Center(
                    child: Container(
                      width: screenWidth * 0.82,
                      constraints: const BoxConstraints(maxWidth: 340),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: MacaColors.crimsonCoral.withValues(alpha: 0.16),
                            blurRadius: 48,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(32),
                        child: Image.asset(
                          'assets/maca_splash.gif',
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => _buildFallbackLogo(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              // Live Join / Campus Status FOMO Pill
              FadeTransition(
                opacity: _fadeIn,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 36),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isLive
                              ? MacaColors.mintPulse
                              : MacaColors.crimsonCoral,
                          boxShadow: [
                            BoxShadow(
                              color: (_isLive
                                      ? MacaColors.mintPulse
                                      : MacaColors.crimsonCoral)
                                  .withValues(alpha: 0.6),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _statusText,
                        style: const TextStyle(
                          color: MacaColors.iceWhite,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackLogo() {
    return Container(
      padding: const EdgeInsets.all(28),
      color: MacaColors.midnightIndigo,
      child: Image.asset(
        'assets/maca_logo.jpg',
        width: 180,
        height: 180,
        fit: BoxFit.cover,
      ),
    );
  }
}

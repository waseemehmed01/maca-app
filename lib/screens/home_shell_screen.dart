import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/user_state.dart';
import '../theme/maca_theme.dart';
import '../widgets/ambient_mesh_bg.dart';

class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({super.key});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _tabIndex = 0;
  DateTime? _lastBackPressed;
  Offset _dragOffset = Offset.zero;
  int _cardIndex = 0;

  final List<Map<String, dynamic>> _profiles = [
    {
      'name': 'Zoya',
      'age': 18,
      'campus': 'Same Campus Priority',
      'vibe': 'Coffee, Rain & Late Playlists',
      'colors': [Color(0xFF7C3AED), Color(0xFFFF3B6B)],
    },
    {
      'name': 'Mehak',
      'age': 19,
      'campus': 'Same District • Active Now',
      'vibe': 'Dal Lake Sunsets & Photography',
      'colors': [Color(0xFFFF3B6B), Color(0xFFF59E0B)],
    },
    {
      'name': 'Hanan',
      'age': 18,
      'campus': 'Nearby Campus',
      'vibe': 'Tech, Cricket & Chai Runs',
      'colors': [Color(0xFF2DD4BF), Color(0xFF7C3AED)],
    },
  ];

  final List<Map<String, dynamic>> _sparks = [];

  void _handleSwipe(bool isRight) {
    HapticFeedback.mediumImpact();
    final current = _profiles[_cardIndex % _profiles.length];
    if (isRight) {
      _sparks.add(current);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Spark sent to ${current['name']}!'),
          backgroundColor: MacaColors.crimsonCoral,
          duration: const Duration(milliseconds: 1200),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    setState(() {
      _dragOffset = Offset.zero;
      _cardIndex++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_tabIndex != 0) {
          setState(() => _tabIndex = 0);
          return;
        }
        final now = DateTime.now();
        if (_lastBackPressed == null ||
            now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
          _lastBackPressed = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Press back again to exit Maca'),
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: MacaColors.obsidian,
        body: AmbientMeshBg(
          child: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          UserProfileState.district,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: MacaColors.mintPulse,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: _tabIndex == 0
                      ? _buildDiscoverDeck()
                      : _tabIndex == 1
                          ? _buildSparksTab()
                          : _tabIndex == 2
                              ? _buildChatsTab()
                              : _buildProfileTab(),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          backgroundColor: MacaColors.midnightIndigo,
          indicatorColor: MacaColors.crimsonCoral.withValues(alpha: 0.2),
          selectedIndex: _tabIndex,
          onDestinationSelected: (i) {
            HapticFeedback.selectionClick();
            setState(() => _tabIndex = i);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore_rounded, color: MacaColors.crimsonCoral),
              label: 'Discover',
            ),
            NavigationDestination(
              icon: Icon(Icons.bolt_outlined),
              selectedIcon: Icon(Icons.bolt_rounded, color: MacaColors.amberGold),
              label: 'Sparks',
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline_rounded),
              selectedIcon: Icon(Icons.chat_bubble_rounded, color: MacaColors.twilightViolet),
              label: 'Chats',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded, color: MacaColors.iceWhite),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscoverDeck() {
    final profile = _profiles[_cardIndex % _profiles.length];
    final colors = profile['colors'] as List<Color>;
    final angle = (_dragOffset.dx / 300).clamp(-0.35, 0.35);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onPanUpdate: (details) {
                setState(() => _dragOffset += details.delta);
              },
              onPanEnd: (details) {
                if (_dragOffset.dx > 100) {
                  _handleSwipe(true);
                } else if (_dragOffset.dx < -100) {
                  _handleSwipe(false);
                } else {
                  setState(() => _dragOffset = Offset.zero);
                }
              },
              child: AnimatedContainer(
                duration: _dragOffset == Offset.zero
                    ? const Duration(milliseconds: 260)
                    : Duration.zero,
                curve: Curves.easeOutExpo,
                transform: Matrix4.identity()
                  ..translate(_dragOffset.dx, _dragOffset.dy * 0.3)
                  ..rotateZ(angle),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colors[0].withValues(alpha: 0.72),
                        colors[1].withValues(alpha: 0.32),
                        MacaColors.obsidian,
                      ],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors[0].withValues(alpha: 0.25),
                        blurRadius: 30,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                profile['campus'] as String,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: MacaColors.mintPulse,
                                ),
                              ),
                            ),
                            if (_dragOffset.dx > 30)
                              const Text('SPARK',
                                  style: TextStyle(
                                      color: MacaColors.amberGold,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 18)),
                            if (_dragOffset.dx < -30)
                              const Text('PASS',
                                  style: TextStyle(
                                      color: MacaColors.mutedText,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 18)),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          '${profile['name']}, ${profile['age']}',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          UserProfileState.campus,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFFCBD5E1),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          profile['vibe'] as String,
                          style: const TextStyle(
                            fontSize: 14,
                            color: MacaColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _actionCircle(
                Icons.close_rounded,
                MacaColors.mutedText,
                () => _handleSwipe(false),
              ),
              const SizedBox(width: 28),
              _actionCircle(
                Icons.bolt_rounded,
                MacaColors.crimsonCoral,
                () => _handleSwipe(true),
                large: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionCircle(IconData icon, Color color, VoidCallback onTap,
      {bool large = false}) {
    final size = large ? 66.0 : 56.0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.16),
          border: Border.all(color: color.withValues(alpha: 0.55), width: 1.5),
        ),
        child: Icon(icon, color: color, size: large ? 32 : 26),
      ),
    );
  }

  Widget _buildSparksTab() {
    if (_sparks.isEmpty) {
      return const Center(
        child: Text(
          'Swipe right on Discover to send your first Spark.',
          style: TextStyle(color: MacaColors.mutedText),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: _sparks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final s = _sparks[idx];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              const Icon(Icons.bolt_rounded, color: MacaColors.amberGold),
              const SizedBox(width: 12),
              Text(
                '${s['name']} • Waiting for mutual spark',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChatsTab() {
    return const Center(
      child: Text(
        'Mutual Sparks unlock real-time Socket.IO chat here.',
        style: TextStyle(color: MacaColors.mutedText),
      ),
    );
  }

  Widget _buildProfileTab() {
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                UserProfileState.name,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                '${UserProfileState.identity} • Looking for ${UserProfileState.interestedIn}',
                style: const TextStyle(color: MacaColors.mutedText),
              ),
              const SizedBox(height: 14),
              Text(
                UserProfileState.campus,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: MacaColors.mintPulse,
                ),
              ),
              Text(
                UserProfileState.district,
                style: const TextStyle(color: MacaColors.mutedText),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

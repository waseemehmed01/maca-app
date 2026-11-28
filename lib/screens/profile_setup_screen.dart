import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../state/user_state.dart';
import '../theme/maca_theme.dart';
import '../widgets/ambient_mesh_bg.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  int _step = 0; // 0: Identity, 1: District & 327 Campuses, 2: Privacy
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _searchCtrl = TextEditingController();

  String _identity = 'Guy';
  String _interestedIn = 'Girls';
  String _selectedDistrict = 'Baramulla';
  String _selectedCategory = 'school'; // 'school' or 'college_university'
  String? _selectedCampus;
  bool _blurUntilMatch = true;

  bool _loadingCampuses = false;
  List<String> _campuses = [];

  final List<String> _districts = const [
    'Srinagar',
    'Baramulla',
    'Anantnag',
    'Budgam',
    'Pulwama',
    'Kupwara',
    'Bandipora',
    'Ganderbal',
    'Shopian',
    'Kulgam',
  ];

  final Map<String, List<String>> _fallbackSchools = const {
    'Baramulla': [
      'SRM Welkin Higher Secondary School, Sopore',
      'St. Joseph’s Higher Secondary School, Baramulla',
      'Delhi Public School (DPS), Baramulla',
      'Govt. Boys Higher Secondary School, Baramulla',
      'Govt. Girls Higher Secondary School, Baramulla',
    ],
    'Srinagar': [
      'Tyndale Biscoe School, Srinagar',
      'Mallinson Girls School, Srinagar',
      'Burn Hall Higher Secondary School, Srinagar',
      'Delhi Public School (DPS), Srinagar',
      'SP Higher Secondary School, Srinagar',
    ],
  };

  @override
  void initState() {
    super.initState();
    _fetchCampuses();
  }

  Future<void> _fetchCampuses() async {
    setState(() {
      _loadingCampuses = true;
      _selectedCampus = null;
    });
    try {
      final uri = Uri.parse(
        '${AppConfig.apiBaseUrl}/campuses?district=${Uri.encodeComponent(_selectedDistrict)}&category=$_selectedCategory',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final list = (data['campuses'] as List)
            .map((e) => e['name'].toString())
            .toList();
        if (mounted) {
          setState(() {
            _campuses = list;
            _loadingCampuses = false;
          });
          return;
        }
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _campuses = _fallbackSchools[_selectedDistrict] ??
            [
              'Govt. Higher Secondary School, $_selectedDistrict',
              'Govt. Degree College, $_selectedDistrict',
            ];
        _loadingCampuses = false;
      });
    }
  }

  void _nextStep() {
    HapticFeedback.lightImpact();
    if (_step == 0) {
      UserProfileState.name =
          _nameCtrl.text.trim().isEmpty ? 'Kashmir Student' : _nameCtrl.text.trim();
      UserProfileState.identity = _identity;
      UserProfileState.interestedIn = _interestedIn;
      setState(() => _step = 1);
    } else if (_step == 1) {
      UserProfileState.district = _selectedDistrict;
      UserProfileState.category = _selectedCategory;
      UserProfileState.campus = _selectedCampus ??
          (_campuses.isNotEmpty ? _campuses.first : '$_selectedDistrict Campus');
      setState(() => _step = 2);
    } else {
      UserProfileState.blurUntilMatch = _blurUntilMatch;
      context.go('/home');
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_step + 1) / 3;
    return Scaffold(
      backgroundColor: MacaColors.obsidian,
      body: AmbientMeshBg(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Progress Bar (Zeigarnik Effect)
                Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        if (_step > 0) {
                          setState(() => _step--);
                        } else if (context.canPop()) {
                          context.pop();
                        }
                      },
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          backgroundColor: Colors.white.withValues(alpha: 0.1),
                          valueColor: const AlwaysStoppedAnimation(
                            MacaColors.crimsonCoral,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${_step + 1}/3',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: MacaColors.mutedText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                Expanded(
                  child: _step == 0
                      ? _buildIdentityStep()
                      : _step == 1
                          ? _buildCampusStep()
                          : _buildPrivacyStep(),
                ),

                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _nextStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MacaColors.crimsonCoral,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      _step == 2 ? 'Unlock My Campus' : 'Continue',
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
        ),
      ),
    );
  }

  Widget _buildIdentityStep() {
    return ListView(
      children: [
        const Text(
          'Let’s set your vibe.',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'First name & who you want to connect with.',
          style: TextStyle(color: MacaColors.mutedText, fontSize: 14),
        ),
        const SizedBox(height: 24),
        const Text('First Name',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: _nameCtrl,
          style: const TextStyle(color: MacaColors.iceWhite, fontSize: 16),
          decoration: InputDecoration(
            hintText: 'e.g., Waseem, Zoya, Ayaan',
            hintStyle: const TextStyle(color: MacaColors.mutedText),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.08),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text('How do you identify?',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: ['Guy', 'Girl', 'Prefer not to say']
              .map((opt) => _choiceChip(opt, _identity == opt, () {
                    setState(() => _identity = opt);
                  }))
              .toList(),
        ),
        const SizedBox(height: 24),
        const Text('Who are you here to meet?',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: ['Girls', 'Guys', 'Everyone']
              .map((opt) => _choiceChip(opt, _interestedIn == opt, () {
                    setState(() => _interestedIn = opt);
                  }))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildCampusStep() {
    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = query.isEmpty
        ? _campuses
        : _campuses.where((c) => c.toLowerCase().contains(query)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Where’s your campus?',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Pick your district, then switch between Schools & Colleges.',
          style: TextStyle(color: MacaColors.mutedText, fontSize: 13),
        ),
        const SizedBox(height: 14),
        // 10 Kashmir Districts horizontal selector
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _districts.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final d = _districts[idx];
              final selected = d == _selectedDistrict;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedDistrict = d);
                  _fetchCampuses();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? MacaColors.crimsonCoral
                        : Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    d,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : MacaColors.mutedText,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        // Separate Toggle Buttons: Schools vs Colleges & Universities
        Row(
          children: [
            Expanded(
              child: _toggleBtn(
                'Higher Secondary Schools',
                _selectedCategory == 'school',
                () {
                  setState(() => _selectedCategory = 'school');
                  _fetchCampuses();
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _toggleBtn(
                'Colleges & Universities',
                _selectedCategory == 'college_university',
                () {
                  setState(() => _selectedCategory = 'college_university');
                  _fetchCampuses();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Quick Search
        TextField(
          controller: _searchCtrl,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded, size: 20),
            hintText: 'Search in $_selectedDistrict...',
            hintStyle: const TextStyle(color: MacaColors.mutedText),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.07),
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Live 327 Campus List
        Expanded(
          child: _loadingCampuses
              ? const Center(
                  child: CircularProgressIndicator(
                    color: MacaColors.crimsonCoral,
                  ),
                )
              : ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, idx) {
                    final name = filtered[idx];
                    final active = _selectedCampus == name;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedCampus = name);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? MacaColors.twilightViolet.withValues(alpha: 0.25)
                              : Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: active
                                ? MacaColors.twilightViolet
                                : Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (active)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: MacaColors.mintPulse,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPrivacyStep() {
    return ListView(
      children: [
        const Text(
          'Your privacy, your rules.',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        const Text(
          'Built specifically for Kashmir students—stay discreet until a spark is mutual.',
          style: TextStyle(color: MacaColors.mutedText, fontSize: 14),
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Blur Photo Until Match',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Your clear photo unlocks only after a mutual spark.',
                      style: TextStyle(
                        fontSize: 13,
                        color: MacaColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _blurUntilMatch,
                activeThumbColor: MacaColors.mintPulse,
                onChanged: (v) => setState(() => _blurUntilMatch = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: MacaColors.twilightViolet.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: MacaColors.twilightViolet.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'CAMPUS CARD PREVIEW',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: MacaColors.mintPulse,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                UserProfileState.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${UserProfileState.campus} • ${UserProfileState.district}',
                style: const TextStyle(
                  fontSize: 13,
                  color: MacaColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _choiceChip(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: active
              ? MacaColors.crimsonCoral.withValues(alpha: 0.22)
              : Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active
                ? MacaColors.crimsonCoral
                : Colors.white.withValues(alpha: 0.12),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : MacaColors.mutedText,
          ),
        ),
      ),
    );
  }

  Widget _toggleBtn(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active
              ? MacaColors.twilightViolet
              : Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : MacaColors.mutedText,
          ),
        ),
      ),
    );
  }
}

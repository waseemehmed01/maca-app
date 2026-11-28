import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../state/user_state.dart';
import '../theme/maca_theme.dart';
import '../widgets/ambient_mesh_bg.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _emailCtrl = TextEditingController();
  bool _showEmailInput = false;

  void _continueToSetup({String? email}) {
    HapticFeedback.mediumImpact();
    if (email != null && email.trim().isNotEmpty) {
      UserProfileState.email = email.trim();
    }
    context.push('/setup');
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MacaColors.obsidian,
      body: AmbientMeshBg(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () {
                    if (context.canPop()) context.pop();
                  },
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                ),
                const Spacer(),
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    'assets/maca_logo.jpg',
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'maca',
                  style: TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.4,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Your Kashmir campus circle, unlocked.',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '327 schools, colleges & universities across 10 districts.',
                  style: TextStyle(
                    fontSize: 14,
                    color: MacaColors.mutedText,
                  ),
                ),
                const Spacer(),
                if (_showEmailInput) ...[
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: MacaColors.iceWhite),
                    decoration: InputDecoration(
                      hintText: 'Enter your student email',
                      hintStyle: const TextStyle(color: MacaColors.mutedText),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.08),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () =>
                          _continueToSetup(email: _emailCtrl.text),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MacaColors.crimsonCoral,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: const Text(
                        'Verify & Continue',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                // Primary CTA
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        _continueToSetup(email: 'student@maca.kashmir'),
                    icon: const Icon(Icons.g_mobiledata_rounded, size: 30),
                    label: const Text(
                      'Continue with Google',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MacaColors.iceWhite,
                      foregroundColor: MacaColors.obsidian,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Secondary CTA
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() => _showEmailInput = !_showEmailInput);
                    },
                    icon: const Icon(Icons.mail_outline_rounded, size: 20),
                    label: Text(
                      _showEmailInput
                          ? 'Hide Email Input'
                          : 'Continue with Email',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: MacaColors.iceWhite,
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                      backgroundColor: Colors.white.withValues(alpha: 0.06),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () => _continueToSetup(),
                    child: const Text(
                      'Already have an account? Jump right in',
                      style: TextStyle(
                        color: MacaColors.mutedText,
                        fontWeight: FontWeight.w600,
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
}

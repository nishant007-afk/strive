import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_layout.dart';
import '../../core/theme/app_theme_colors.dart';
import '../../data/providers/app_state.dart';
import '../../widgets/strive_logo.dart';
import '../home/home_screen.dart';
import '../onboarding/onboarding_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  bool _isSignUp = true;
  bool _busy = false;
  bool _showPassword = false;
  String? _error;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  InputDecoration _decoration(BuildContext context, String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppThemeColors.card(context),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppThemeColors.border(context)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppThemeColors.border(context)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      hintStyle:
          GoogleFonts.poppins(color: AppThemeColors.textTertiary(context)),
    );
  }

  Widget _microLabel(BuildContext context, String text) {
    return Text(text,
        softWrap: true,
        style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
            color: AppThemeColors.textTertiary(context)));
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _error = null);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (!email.contains('@') || email.length < 3) {
      setState(() => _error = 'Enter a valid email address');
      return;
    }
    if (password.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters');
      return;
    }
    setState(() => _busy = true);
    String? error;
    try {
      error = _isSignUp
          ? await AuthService.signUp(email, password)
          : await AuthService.signIn(email, password);
    } catch (_) {
      error = 'server';
    }
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busy = false;
        _error = switch (error) {
          'exists' => 'Account already exists',
          'invalid' => 'Incorrect email or password',
          'network' =>
            'Cannot reach Strive servers. Check your internet.',
          'slow_down' => 'Too many attempts. Try again in a minute.',
          _ => 'Something went wrong. Please try again.',
        };
      });
      return;
    }
    try {
      await AuthService.setCurrent(email);
    } catch (_) {}
    if (!mounted) return;
    await context.read<AppState>().setAuthEmail(email);
    if (!mounted) return;
    try {
      await context.read<AppState>().switchToAuthedUser();
    } catch (_) {}
    if (!mounted) return;
    final profileComplete = context.read<AppState>().isOnboardingComplete;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => _isSignUp || !profileComplete
            ? const OnboardingScreen()
            : const HomeScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints:
                    BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: AppLayout.pagePadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // ── Top half: brand statement ──
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: AppLayout.xl),
                            const StriveLogo(size: 56, borderRadius: 16),
                            const SizedBox(height: AppLayout.xxl),
                            Text(
                              _isSignUp
                                  ? 'LEVEL UP\nYOUR LIFE.'
                                  : 'WELCOME\nBACK.',
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.2,
                                height: 1.08,
                                color: AppThemeColors.text(context),
                              ),
                            ).animate().fadeIn(duration: 450.ms).slideY(
                                  begin: 0.25,
                                  end: 0,
                                  duration: 450.ms,
                                  curve: Curves.easeOutCubic,
                                ),
                            const SizedBox(height: 14),
                            Text(
                              'Your data stays on this device.',
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: AppThemeColors.textSecondary(context),
                              ),
                            ),
                          ],
                        ),
                        // ── Bottom half: single-column form ──
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _microLabel(context, 'EMAIL'),
                            const SizedBox(height: 6),
                            SizedBox(
                              height: 56,
                              child: TextField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                autocorrect: false,
                                textInputAction: TextInputAction.next,
                                style: GoogleFonts.poppins(
                                    color: AppThemeColors.text(context)),
                                decoration:
                                    _decoration(context, 'Email'),
                              ),
                            ),
                            const SizedBox(height: 18),
                            _microLabel(context, 'PASSWORD'),
                            const SizedBox(height: 6),
                            SizedBox(
                              height: 56,
                              child: TextField(
                                controller: _passwordController,
                                obscureText: !_showPassword,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _submit(),
                                style: GoogleFonts.poppins(
                                    color: AppThemeColors.text(context)),
                                decoration:
                                    _decoration(context, 'Password').copyWith(
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(() =>
                                        _showPassword = !_showPassword),
                                    icon: Icon(
                                      _showPassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      size: 20,
                                      color: AppThemeColors.textTertiary(
                                          context),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                _error!,
                                softWrap: true,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.danger,
                                ),
                              ),
                            ],
                            const SizedBox(height: 22),
                            SizedBox(
                              height: 56,
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _busy ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: AppColors.primary,
                                  disabledBackgroundColor:
                                      AppColors.primary.withValues(alpha: 0.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                child: _busy
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2))
                                    : Text(
                                        _isSignUp ? 'Continue' : 'Sign in',
                                        style: GoogleFonts.poppins(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.2,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: AppLayout.md),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _isSignUp
                                      ? 'Already have an account?'
                                      : 'New to Strive?',
                                  softWrap: true,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color:
                                        AppThemeColors.textSecondary(context),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _busy
                                      ? null
                                      : () {
                                          setState(() {
                                            _isSignUp = !_isSignUp;
                                            _error = null;
                                          });
                                        },
                                  child: Text(
                                    _isSignUp ? 'Sign in' : 'Sign up',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppLayout.sm),
                          ],
                        ).animate(delay: 120.ms).fadeIn(duration: 450.ms).slideY(
                              begin: 0.15,
                              end: 0,
                              duration: 450.ms,
                              curve: Curves.easeOut,
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

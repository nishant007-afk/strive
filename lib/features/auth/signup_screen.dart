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
  bool _resetMode = false;
  bool _resetSent = false;
  bool _verifyMode = false;
  String? _error;
  String? _info;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onFormChanged);
    _passwordController.addListener(_onFormChanged);
    _tokenController.addListener(_onFormChanged);
  }

  void _onFormChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _emailController.removeListener(_onFormChanged);
    _passwordController.removeListener(_onFormChanged);
    _tokenController.removeListener(_onFormChanged);
    _emailController.dispose();
    _passwordController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  bool get _formValid {
    final email = _emailController.text.trim();
    final emailOk = email.contains('@') && email.length >= 3;
    if (_verifyMode) {
      return emailOk &&
          _tokenController.text.replaceAll(RegExp(r'[\s-]'), '').length == 8;
    }
    if (_resetMode) {
      if (!_resetSent) return emailOk;
      return emailOk &&
          _tokenController.text.trim().isNotEmpty &&
          _passwordController.text.length >= 6;
    }
    return emailOk && _passwordController.text.length >= 6;
  }

  // Pill input shell (DailyFlutterUI-style): white/card surface, large
  // radius, soft shadow, icon-in-field. The decoration itself is borderless.
  InputDecoration _decoration(BuildContext context, String hint,
      {IconData? prefixIcon, Widget? suffixIcon}) {
    Widget? prefix;
    if (prefixIcon != null) {
      prefix = Padding(
        padding: const EdgeInsets.only(left: 18, right: 4),
        child: Icon(prefixIcon,
            size: 20, color: AppThemeColors.textTertiary(context)),
      );
    }
    return InputDecoration(
      hintText: hint,
      filled: false,
      prefixIcon: prefix,
      prefixIconConstraints:
          const BoxConstraints(minWidth: 44, minHeight: 44),
      suffixIcon: suffixIcon,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      hintStyle: GoogleFonts.poppins(
          fontSize: 15, color: AppThemeColors.textTertiary(context)),
    );
  }

  Widget _pill(BuildContext context, Widget child) {
    return Container(
      decoration: BoxDecoration(
        color: AppThemeColors.card(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppThemeColors.border(context), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
                alpha: AppThemeColors.isDark(context) ? 0.18 : 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  String _errorText(String? error) => switch (error) {
        'exists' => 'Account already exists',
        'invalid' => 'Incorrect email or password',
        'invalid_token' => 'That code is invalid or has expired. Request a new one.',
        'invalid_code' => 'Incorrect code. Check your email and try again.',
        'unverified' => 'Enter the code we emailed you to finish signing in.',
        'network' => 'Cannot reach Strive servers. Check your internet.',
        'slow_down' => 'Too many attempts. Try again in a minute.',
        _ => 'Something went wrong. Please try again.',
      };

  Future<void> _submitReset() async {
    if (_busy) return;
    setState(() {
      _error = null;
      _info = null;
    });
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (!email.contains('@') || email.length < 3) {
      setState(() => _error = 'Enter a valid email address');
      return;
    }
    if (!_resetSent) {
      setState(() => _busy = true);
      final (error, token) = await AuthService.requestPasswordReset(email);
      if (!mounted) return;
      if (error != null) {
        setState(() {
          _busy = false;
          _error = _errorText(error == 'server' ? 'server' : error);
        });
        return;
      }
      setState(() {
        _busy = false;
        _resetSent = true;
        if (token != null) _tokenController.text = token;
        _info =
            'If an account exists for this email, a reset code is ready. Enter it below with your new password.';
      });
      return;
    }
    final token = _tokenController.text.trim();
    if (token.isEmpty) {
      setState(() => _error = 'Enter the reset code');
      return;
    }
    if (password.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters');
      return;
    }
    setState(() => _busy = true);
    String? error;
    try {
      error = await AuthService.resetPassword(token, password);
    } catch (_) {
      error = 'server';
    }
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busy = false;
        _error = _errorText(error);
      });
      return;
    }
    setState(() {
      _busy = false;
      _resetMode = false;
      _resetSent = false;
      _isSignUp = false;
      _passwordController.clear();
      _tokenController.clear();
      _info = 'Password updated. Sign in with your new password.';
    });
  }

  Future<void> _submitVerify() async {
    if (_busy) return;
    setState(() {
      _error = null;
      _info = null;
    });
    final email = _emailController.text.trim();
    final code = _tokenController.text.trim();
    if (!email.contains('@') || email.length < 3) {
      setState(() => _error = 'Enter a valid email address');
      return;
    }
    if (code.replaceAll(RegExp(r'[\s-]'), '').length != 8) {
      setState(() => _error = 'Enter the 8-digit verification code');
      return;
    }
    setState(() => _busy = true);
    String? error;
    try {
      error = await AuthService.verifyEmail(email, code);
    } catch (_) {
      error = 'server';
    }
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busy = false;
        _error = _errorText(error);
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

  Future<void> _resendVerification() async {
    if (_busy) return;
    final email = _emailController.text.trim();
    if (!email.contains('@') || email.length < 3) {
      setState(() => _error = 'Enter a valid email address');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    final error = await AuthService.requestVerification(email);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (error != null) {
        _error = _errorText(error);
      } else {
        _info = 'New code sent. It expires in 5 minutes.';
      }
    });
  }

  Future<void> _submit() async {
    if (_verifyMode) {
      await _submitVerify();
      return;
    }
    if (_resetMode) {
      await _submitReset();
      return;
    }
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
    if (error == 'verification_required') {
      setState(() {
        _busy = false;
        _verifyMode = true;
        _error = null;
        _info = 'We emailed you a verification code. Enter it below.';
      });
      return;
    }
    if (error != null) {
      setState(() {
        _busy = false;
        _error = _errorText(error);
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
                        // ── Top half: centered brand statement ──
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(height: AppLayout.xl),
                            const StriveLogo(size: 64, borderRadius: 18)
                                .animate()
                                .fadeIn(duration: 450.ms)
                                .slideY(
                                  begin: 0.15,
                                  end: 0,
                                  duration: 450.ms,
                                  curve: Curves.easeOutCubic,
                                ),
                            const SizedBox(height: 24),
                            Text(
                              _verifyMode
                                  ? 'Verify your email'
                                  : _resetMode
                                      ? 'Reset password'
                                      : _isSignUp
                                          ? 'Create your account'
                                          : 'Welcome back',
                              textAlign: TextAlign.center,
                              softWrap: true,
                              style: GoogleFonts.poppins(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.1,
                                height: 1.12,
                                color: AppThemeColors.text(context),
                              ),
                            ).animate().fadeIn(duration: 450.ms).slideY(
                                  begin: 0.25,
                                  end: 0,
                                  duration: 450.ms,
                                  curve: Curves.easeOutCubic,
                                ),
                            const SizedBox(height: 10),
                            Text(
                              _verifyMode
                                  ? 'Enter the code we sent to your email.'
                                  : _resetMode
                                      ? "We'll email you a one-time code."
                                      : _isSignUp
                                          ? 'Start your journey in under a minute.'
                                          : 'Sign in to continue your journey.',
                              textAlign: TextAlign.center,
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
                            _pill(
                              context,
                              TextField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                autocorrect: false,
                                textInputAction: TextInputAction.next,
                                style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    color: AppThemeColors.text(context)),
                                decoration: _decoration(
                                  context,
                                  'Email address',
                                  prefixIcon: Icons.alternate_email_rounded,
                                ),
                              ),
                            ),
                            if (_verifyMode || (_resetMode && _resetSent)) ...[
                              const SizedBox(height: 14),
                              _pill(
                                context,
                                TextField(
                                  controller: _tokenController,
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  keyboardType: TextInputType.number,
                                  textInputAction: TextInputAction.next,
                                  style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      letterSpacing: 2,
                                      color: AppThemeColors.text(context)),
                                  decoration: _decoration(
                                    context,
                                    _verifyMode
                                        ? 'Verification code'
                                        : 'Reset code',
                                    prefixIcon: Icons.pin_outlined,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            if (!_verifyMode && (!_resetMode || _resetSent))
                              _pill(
                                context,
                                TextField(
                                  controller: _passwordController,
                                  obscureText: !_showPassword,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => _submit(),
                                  style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      color: AppThemeColors.text(context)),
                                  decoration: _decoration(
                                    context,
                                    _resetMode ? 'New password' : 'Password',
                                    prefixIcon: Icons.lock_outline_rounded,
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
                              const SizedBox(height: 14),
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                                softWrap: true,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.danger,
                                ),
                              ),
                            ],
                            if (_info != null) ...[
                              const SizedBox(height: 14),
                              Text(
                                _info!,
                                textAlign: TextAlign.center,
                                softWrap: true,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                            if (!_isSignUp && !_resetMode && !_verifyMode)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4, vertical: 2),
                                    minimumSize: const Size(0, 32),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: _busy
                                      ? null
                                      : () => setState(() {
                                            _resetMode = true;
                                            _resetSent = false;
                                            _error = null;
                                            _info = null;
                                          }),
                                  child: Text(
                                    'Forgot password?',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            const SizedBox(height: 18),
                            SizedBox(
                              height: 58,
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed:
                                    (_busy || !_formValid) ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor:
                                      AppThemeColors.isDark(context)
                                          ? const Color(0xFF23232E)
                                          : const Color(0xFFE8E8EE),
                                  disabledForegroundColor:
                                      AppThemeColors.textTertiary(context),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(999),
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
                                        _verifyMode
                                            ? 'Verify email'
                                            : _resetMode
                                                ? (_resetSent
                                                    ? 'Reset password'
                                                    : 'Send reset code')
                                                : _isSignUp
                                                    ? 'Continue'
                                                    : 'Sign in',
                                        style: GoogleFonts.poppins(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                              ),
                            ),
                            if (_verifyMode)
                              Align(
                                alignment: Alignment.center,
                                child: TextButton(
                                  onPressed: _busy ? null : _resendVerification,
                                  child: Text(
                                    'Resend code',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            const SizedBox(height: AppLayout.md),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _verifyMode
                                      ? 'Wrong email?'
                                      : _resetMode
                                          ? 'Remembered it?'
                                          : _isSignUp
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
                                            if (_verifyMode) {
                                              _verifyMode = false;
                                              _info = null;
                                            } else if (_resetMode) {
                                              _resetMode = false;
                                              _resetSent = false;
                                              _info = null;
                                            } else {
                                              _isSignUp = !_isSignUp;
                                            }
                                            _error = null;
                                          });
                                        },
                                  child: Text(
                                    _verifyMode
                                        ? 'Back'
                                        : _resetMode
                                            ? 'Back to sign in'
                                            : _isSignUp
                                                ? 'Sign in'
                                                : 'Sign up',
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

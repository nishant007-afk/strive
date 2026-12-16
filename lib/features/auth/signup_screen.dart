import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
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
    final isDark = AppThemeColors.isDark(context);
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppThemeColors.card(context) : _authTint,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppThemeColors.border(context) : _authTintStrong,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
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

  static const Color _authBlue = Color(0xFF1161A5);
  static const Color _authTint = Color(0xFFEEF3F9);
  static const Color _authTintStrong = Color(0xFFDDE7F1);

  Color _authAccent(BuildContext context) =>
      AppThemeColors.isDark(context) ? AppColors.primaryLight : _authBlue;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final heroHeight =
              (constraints.maxHeight * 0.40).clamp(240.0, 340.0);
          return Column(
            children: [
              SizedBox(height: heroHeight, child: _hero(context)),
              Expanded(
                child: Transform.translate(
                  offset: const Offset(0, -26),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppThemeColors.surface(context),
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(32)),
                      border: Border(
                        top: BorderSide(
                          color: AppThemeColors.border(context),
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                              alpha: AppThemeColors.isDark(context)
                                  ? 0.25
                                  : 0.05),
                          blurRadius: 28,
                          offset: const Offset(0, -8),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                      child: _form(context),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Airy hero ────────────────────────────────────────────────────
  Widget _hero(BuildContext context) {
    final title = _verifyMode
        ? 'Check your\ninbox.'
        : _resetMode
            ? 'Reset your\npassword.'
            : _isSignUp
                ? 'Build the version\nof you that ships.'
                : 'Welcome\nback.';
    final sub = _verifyMode
        ? 'Enter the 8-digit code we emailed you.'
        : _resetMode
            ? "We'll email you a one-time code."
            : _isSignUp
                ? 'Your path, programs and coach, shaped around your goals.'
                : 'Pick up where you left off.';
    final lines = title.split('\n');
    final accent = _authAccent(context);
    final isDark = AppThemeColors.isDark(context);

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned(
          top: -110,
          right: -90,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark
                  ? AppColors.primary.withValues(alpha: 0.14)
                  : _authTintStrong,
            ),
          ),
        ),
        Positioned(
          top: 44,
          right: 30,
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: accent.withValues(alpha: 0.18),
                width: 1.5,
              ),
            ),
          ),
        ),
        Positioned(
          top: 96,
          right: 82,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.14),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const StriveLogo(
                        size: 32, borderRadius: 10, showGlow: false),
                    const SizedBox(width: 10),
                    Text(
                      'STRIVE',
                      style: GoogleFonts.sora(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 3.2,
                        color: AppThemeColors.textTertiary(context),
                      ),
                    ),
                  ],
                ).animate().fadeIn(duration: 400.ms),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Container(width: 18, height: 2, color: accent),
                    const SizedBox(width: 8),
                    Text(
                      _verifyMode
                          ? 'ONE LAST STEP'
                          : _resetMode
                              ? 'ACCOUNT RECOVERY'
                              : 'WELCOME TO STRIVE',
                      style: GoogleFonts.sora(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.6,
                        color: AppThemeColors.textTertiary(context),
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 60.ms),
                const SizedBox(height: 12),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${lines.first}\n'),
                      if (lines.length > 1)
                        TextSpan(
                          text: lines.sublist(1).join('\n'),
                          style: TextStyle(color: accent),
                        ),
                    ],
                  ),
                  maxLines: 3,
                  softWrap: true,
                  style: GoogleFonts.sora(
                    fontSize: 34,
                    height: 1.08,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.2,
                    color: AppThemeColors.text(context),
                  ),
                )
                    .animate()
                    .fadeIn(duration: 420.ms)
                    .slideY(begin: 0.10, curve: Curves.easeOutCubic),
                const SizedBox(height: 10),
                Text(
                  sub,
                  maxLines: 2,
                  softWrap: true,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    height: 1.45,
                    color: AppThemeColors.textSecondary(context),
                  ),
                ).animate().fadeIn(delay: 100.ms),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Form on the rising sheet ──────────────────────────────────────
  Widget _form(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppThemeColors.border(context),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 18),
        if (!_verifyMode && !_resetMode) _modeSwitch(context),
        if (_verifyMode || _resetMode) _modeHeader(context),
        const SizedBox(height: 20),
        _fieldLabel(context, 'Email address'),
        const SizedBox(height: 8),
        _pill(
          context,
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            textInputAction: TextInputAction.next,
            style: GoogleFonts.poppins(
                fontSize: 15, color: AppThemeColors.text(context)),
            decoration: _decoration(
              context,
              'you@example.com',
              prefixIcon: Icons.alternate_email_rounded,
            ),
          ),
        ),
        if (_verifyMode) ...[
          const SizedBox(height: 16),
          _fieldLabel(context, 'Verification code'),
          const SizedBox(height: 8),
          _OtpCodeField(controller: _tokenController),
        ],
        if (_resetMode && _resetSent) ...[
          const SizedBox(height: 16),
          _fieldLabel(context, 'Reset code'),
          const SizedBox(height: 8),
          _pill(
            context,
            TextField(
              controller: _tokenController,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.next,
              style: GoogleFonts.poppins(
                  fontSize: 15,
                  letterSpacing: 1.5,
                  color: AppThemeColors.text(context)),
              decoration: _decoration(
                context,
                'Paste your reset code',
                prefixIcon: Icons.key_rounded,
              ),
            ),
          ),
        ],
        if (!_verifyMode && (!_resetMode || _resetSent)) ...[
          const SizedBox(height: 16),
          _fieldLabel(context, _resetMode ? 'New password' : 'Password'),
          const SizedBox(height: 8),
          _pill(
            context,
            TextField(
              controller: _passwordController,
              obscureText: !_showPassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              style: GoogleFonts.poppins(
                  fontSize: 15, color: AppThemeColors.text(context)),
              decoration: _decoration(
                context,
                _resetMode ? 'New password' : 'Your password',
                prefixIcon: Icons.lock_outline_rounded,
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: AppThemeColors.textTertiary(context),
                  ),
                ),
              ),
            ),
          ),
          if (_isSignUp && !_resetMode) _passwordStrength(context),
        ],
        if (_error != null) ...[
          const SizedBox(height: 14),
          _notice(context, _error!, isError: true),
        ],
        if (_info != null) ...[
          const SizedBox(height: 14),
          _notice(context, _info!, isError: false),
        ],
        if (!_isSignUp && !_resetMode && !_verifyMode)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              style: TextButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
                  color: _authAccent(context),
                ),
              ),
            ),
          ),
        const SizedBox(height: 14),
        _submitButton(context),
        if (_verifyMode)
          Center(
            child: TextButton(
              onPressed: _busy ? null : _resendVerification,
              child: Text(
                'Resend code',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _authAccent(context),
                ),
              ),
            ),
          ),
        if (_verifyMode || _resetMode) ...[
          const SizedBox(height: 4),
          Center(
            child: TextButton.icon(
              onPressed: _busy
                  ? null
                  : () {
                      setState(() {
                        if (_verifyMode) {
                          _verifyMode = false;
                        } else {
                          _resetMode = false;
                          _resetSent = false;
                        }
                        _info = null;
                        _error = null;
                      });
                    },
              icon: Icon(Icons.arrow_back_rounded,
                  size: 15, color: AppThemeColors.textSecondary(context)),
              label: Text(
                _verifyMode
                    ? 'Wrong email? Back'
                    : 'Remembered it? Back to sign in',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppThemeColors.textSecondary(context),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _modeSwitch(BuildContext context) {
    Widget tab(String label, bool active, VoidCallback onTap) {
      return GestureDetector(
        onTap: _busy ? null : onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.sora(
                  fontSize: 15,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                  color: active
                      ? AppThemeColors.text(context)
                      : AppThemeColors.textTertiary(context),
                ),
              ),
              const SizedBox(height: 6),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                height: 3,
                width: active ? 26 : 0,
                decoration: BoxDecoration(
                  color: _authAccent(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        tab('Sign in', !_isSignUp, () {
          setState(() {
            _isSignUp = false;
            _error = null;
            _info = null;
          });
        }),
        const SizedBox(width: 26),
        tab('Sign up', _isSignUp, () {
          setState(() {
            _isSignUp = true;
            _error = null;
            _info = null;
          });
        }),
      ],
    );
  }

  Widget _modeHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: _authAccent(context).withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            _verifyMode
                ? Icons.mark_email_read_outlined
                : Icons.lock_reset_rounded,
            size: 19,
            color: _authAccent(context),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _verifyMode ? 'Verify your email' : 'Reset password',
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.sora(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppThemeColors.text(context),
                ),
              ),
              const SizedBox(height: 1),
              Text(
                _verifyMode
                    ? (_emailController.text.trim().isEmpty
                        ? 'Enter the code from your email'
                        : 'Code sent to ${_emailController.text.trim()}')
                    : (_resetSent
                        ? 'Enter the code and a new password'
                        : 'Enter your account email'),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppThemeColors.textSecondary(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fieldLabel(BuildContext context, String text) {
    return Text(
      text.toUpperCase(),
      style: GoogleFonts.sora(
        fontSize: 10.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.3,
        color: AppThemeColors.textTertiary(context),
      ),
    );
  }

  Widget _notice(BuildContext context, String text,
      {required bool isError}) {
    final color = isError ? AppColors.danger : AppColors.info;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline_rounded : Icons.info_outline_rounded,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              softWrap: true,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _passwordStrength(BuildContext context) {
    final p = _passwordController.text;
    if (p.isEmpty) return const SizedBox.shrink();
    var score = 1;
    if (p.length >= 8) score = 2;
    if (p.length >= 10 &&
        RegExp(r'[0-9]').hasMatch(p) &&
        RegExp(r'[A-Za-z]').hasMatch(p)) {
      score = 3;
    }
    final color = score == 1
        ? AppColors.danger
        : score == 2
            ? AppColors.warning
            : AppColors.success;
    final label = score == 1 ? 'Weak' : score == 2 ? 'Good' : 'Strong';
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          for (var i = 1; i <= 3; i++) ...[
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 4,
                decoration: BoxDecoration(
                  color: i <= score
                      ? color
                      : AppThemeColors.border(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            if (i < 3) const SizedBox(width: 6),
          ],
          const SizedBox(width: 10),
          Text(
            label,
            style: GoogleFonts.sora(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _submitButton(BuildContext context) {
    final accent = _authAccent(context);
    final label = _verifyMode
        ? 'Verify email'
        : _resetMode
            ? (_resetSent ? 'Reset password' : 'Send reset code')
            : _isSignUp
                ? 'Continue'
                : 'Sign in';
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: (_busy || !_formValid) ? null : _submit,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: accent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppThemeColors.isDark(context)
              ? const Color(0xFF23232E)
              : const Color(0xFFE8E8EE),
          disabledForegroundColor: AppThemeColors.textTertiary(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: _busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.sora(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.1,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 17),
                ],
              ),
      ),
    );
  }
}

/// Eight-box verification code entry. The real text field is transparent and
/// sits over the boxes, so typing, pasting and backspace all behave natively
/// while the boxes render the digits.
class _OtpCodeField extends StatelessWidget {
  final TextEditingController controller;

  const _OtpCodeField({required this.controller});

  @override
  Widget build(BuildContext context) {
    final digits = controller.text.replaceAll(RegExp(r'[^0-9]'), '');
    final isDark = AppThemeColors.isDark(context);
    return SizedBox(
      height: 50,
      child: Stack(
        children: [
          Row(
            children: [
              for (var i = 0; i < 8; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppThemeColors.card(context)
                          : const Color(0xFFEEF3F9),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: i == digits.length
                            ? const Color(0xFF1161A5)
                            : (isDark
                                ? AppThemeColors.border(context)
                                : const Color(0xFFDDE7F1)),
                        width: i == digits.length ? 1.4 : 1,
                      ),
                    ),
                    child: Text(
                      i < digits.length ? digits[i] : '',
                      style: GoogleFonts.sora(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppThemeColors.text(context),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          Positioned.fill(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              autocorrect: false,
              enableSuggestions: false,
              showCursor: false,
              textInputAction: TextInputAction.done,
              style: const TextStyle(color: Colors.transparent, fontSize: 1),
              decoration: const InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                counterText: '',
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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

/// Auth surface for Strive, modeled on the DailyFlutterUI welcome
/// screens: a rounded steel hero block carrying the wordmark, with the
/// form riding a white (or dark-surface) card that overlaps it. Colours
/// are Strive's theme tokens, so the screen works in light and dark.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  bool _isSignUp = true;
  bool _busy = false;
  bool _showPassword = false;
  bool _keepSignedIn = true;
  bool _resetMode = false;
  bool _resetSent = false;
  bool _verifyMode = false;
  String? _error;
  String? _info;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onFormChanged);
    _passwordController.addListener(_onFormChanged);
    _tokenController.addListener(_onFormChanged);
    _emailFocus.addListener(_onFocusChanged);
    _passwordFocus.addListener(_onFocusChanged);
  }

  void _onFormChanged() {
    if (mounted) setState(() {});
  }

  void _onFocusChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _emailController.removeListener(_onFormChanged);
    _passwordController.removeListener(_onFormChanged);
    _tokenController.removeListener(_onFormChanged);
    _emailFocus.removeListener(_onFocusChanged);
    _passwordFocus.removeListener(_onFocusChanged);
    _emailController.dispose();
    _passwordController.dispose();
    _tokenController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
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

  // ── Input chrome ─────────────────────────────────────────────────
  InputDecoration _decoration(BuildContext context, String hint,
      {IconData? prefixIcon, Widget? suffixIcon}) {
    Widget? prefix;
    if (prefixIcon != null) {
      prefix = Padding(
        padding: const EdgeInsets.only(left: 18, right: 6),
        child: Icon(prefixIcon,
            size: 19, color: AppThemeColors.textTertiary(context)),
      );
    }
    return InputDecoration(
      hintText: hint,
      filled: false,
      prefixIcon: prefix,
      prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 42),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      hintStyle: GoogleFonts.manrope(
        fontSize: 14.5,
        color: AppThemeColors.textTertiary(context),
      ),
    );
  }

  /// Minimal input shell: quiet fill, hairline border, 16px radius.
  Widget _field(BuildContext context, Widget child) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color:
            AppThemeColors.isDark(context) ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppThemeColors.border(context)),
      ),
      child: child,
    );
  }

  Widget _miniLabel(BuildContext context, String text) {
    return Text(text, style: AppType.micro(context));
  }

  String _errorText(String? error) => switch (error) {
        'exists' => 'Account already exists',
        'invalid' => 'Incorrect email or password',
        'invalid_token' =>
          'That code is invalid or has expired. Request a new one.',
        'invalid_code' => 'Incorrect code. Check your email and try again.',
        'unverified' => 'Enter the code we emailed you to finish signing in.',
        'network' => 'Cannot reach Strive servers. Check your internet.',
        'slow_down' => 'Too many attempts. Try again in a minute.',
        _ => 'Something went wrong. Please try again.',
      };

  // ── Flow ─────────────────────────────────────────────────────────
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
    await _applyKeepSignedIn();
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
    await _applyKeepSignedIn();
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

  /// Honours the "Keep me signed in" choice. When it is off we forget the
  /// remembered account on this device, so the next launch opens the auth
  /// screen instead of resuming the session. The live session is untouched.
  Future<void> _applyKeepSignedIn() async {
    if (_keepSignedIn) return;
    try {
      await AuthService.forgetRememberedAccount();
    } catch (_) {}
  }

  bool _motionOk(BuildContext context) =>
      !MediaQuery.of(context).disableAnimations;

  // ── Layout: rounded brand block up top, form card riding under it ──
  @override
  Widget build(BuildContext context) {
    final animate = _motionOk(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    Widget hero = _hero(context);
    if (animate) {
      hero = hero
          .animate()
          .fadeIn(duration: 320.ms, curve: Curves.easeOut)
          .slideY(begin: 0.04, curve: Curves.easeOutCubic);
    }

    Widget card = Container(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
      decoration: BoxDecoration(
        color: AppThemeColors.isDark(context)
            ? AppColors.darkSurface
            : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppThemeColors.border(context)),
      ),
      child: _form(context),
    );
    if (animate) {
      card = card
          .animate(delay: 60.ms)
          .fadeIn(duration: 320.ms, curve: Curves.easeOut)
          .slideY(begin: 0.03, curve: Curves.easeOutCubic);
    }

    return Scaffold(
      backgroundColor: AppThemeColors.background(context),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(bottom: 28 + bottomInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppLayout.pageHorizontal, 12, AppLayout.pageHorizontal, 0),
                child: hero,
              ),
              Transform.translate(
                offset: const Offset(0, -16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppLayout.pageHorizontal),
                  child: card,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Brand block: the wordmark plus one plain line about the app, with a
  /// single quiet ring motif. No fabricated stats or fake UI.
  Widget _hero(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 44),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const StriveLogo(
                    size: 28, borderRadius: 8, showGlow: false),
              ),
              const SizedBox(width: 12),
              Text(
                'Strive',
                style: GoogleFonts.manrope(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.7,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Habits, quests, and a coach.',
            style: GoogleFonts.manrope(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.80),
            ),
          ),
        ],
      ),
    );
  }

  // ── Form inside the rising card ──────────────────────────────────
  Widget _form(BuildContext context) {
    final heading = _verifyMode
        ? 'Verify your email'
        : _resetMode
            ? 'Reset password'
            : _isSignUp
                ? 'Create your account'
                : 'Welcome back';
    final subheading = _verifyMode
        ? (_emailController.text.trim().isEmpty
            ? 'Enter the code from your email'
            : 'Code sent to ${_emailController.text.trim()}')
        : _resetMode
            ? (_resetSent
                ? 'Enter the code and choose a new password'
                : 'Enter your account email')
            : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          heading,
          style: AppType.h1(context),
        ),
        if (subheading.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            subheading,
            style: AppType.bodySmall(context),
          ),
        ],
        const SizedBox(height: 22),
        _field(
          context,
          TextField(
            controller: _emailController,
            focusNode: _emailFocus,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            textInputAction: TextInputAction.next,
            style: GoogleFonts.manrope(
                fontSize: 14.5, color: AppThemeColors.text(context)),
            decoration: _decoration(
              context,
              'Email address',
              prefixIcon: Icons.alternate_email_rounded,
            ),
          ),
        ),
        if (_verifyMode) ...[
          const SizedBox(height: 18),
          _miniLabel(context, 'Verification code'),
          const SizedBox(height: 8),
          _OtpCodeField(controller: _tokenController),
        ],
        if (_resetMode && _resetSent) ...[
          const SizedBox(height: 18),
          _miniLabel(context, 'Reset code'),
          const SizedBox(height: 8),
          _field(
            context,
            TextField(
              controller: _tokenController,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.next,
              style: GoogleFonts.manrope(
                fontSize: 14.5,
                letterSpacing: 1.4,
                color: AppThemeColors.text(context),
              ),
              decoration: _decoration(
                context,
                'Paste your reset code',
                prefixIcon: Icons.key_rounded,
              ),
            ),
          ),
        ],
        if (!_verifyMode && (!_resetMode || _resetSent)) ...[
          const SizedBox(height: 14),
          _field(
            context,
            TextField(
              controller: _passwordController,
              focusNode: _passwordFocus,
              obscureText: !_showPassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              style: GoogleFonts.manrope(
                  fontSize: 14.5, color: AppThemeColors.text(context)),
              decoration: _decoration(
                context,
                _resetMode ? 'New password' : 'Password',
                prefixIcon: Icons.lock_outline_rounded,
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 19,
                    color: AppThemeColors.textTertiary(context),
                  ),
                ),
              ),
            ),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 14),
          _notice(context, _error!, isError: true),
        ],
        if (_info != null) ...[
          const SizedBox(height: 14),
          _notice(context, _info!, isError: false),
        ],
        const SizedBox(height: 16),
        _helperRow(context),
        const SizedBox(height: 22),
        _submitButton(context),
        if (_verifyMode)
          Center(
            child: TextButton(
              onPressed: _busy ? null : _resendVerification,
              child: Text(
                'Resend code',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        if (_verifyMode || _resetMode) ...[
          const SizedBox(height: 2),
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
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppThemeColors.textSecondary(context),
                ),
              ),
            ),
          ),
        ],
        if (!_verifyMode && !_resetMode) ...[
          const SizedBox(height: 22),
          _divider(context),
          const SizedBox(height: 16),
          _socialRow(context),
          const SizedBox(height: 22),
          _modeLink(context),
        ],
      ],
    );
  }

  Widget _helperRow(BuildContext context) {
    if (_isSignUp && !_resetMode) {
      return _passwordStrength(context);
    }
    if (_resetMode || _verifyMode) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Text(
          _resetMode
              ? 'Password must be at least 6 characters'
              : 'Codes expire in 5 minutes',
          style: GoogleFonts.manrope(
            fontSize: 12.5,
            color: AppThemeColors.textTertiary(context),
          ),
        ),
      );
    }
    return Row(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _keepSignedIn = !_keepSignedIn),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                width: 21,
                height: 21,
                decoration: BoxDecoration(
                  color: _keepSignedIn ? AppColors.success : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(
                    color: _keepSignedIn
                        ? AppColors.success
                        : AppThemeColors.border(context),
                    width: 1.5,
                  ),
                ),
                child: _keepSignedIn
                    ? const Icon(Icons.check_rounded,
                        size: 14, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 9),
              Text(
                'Keep me signed in',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  color: AppThemeColors.textSecondary(context),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        TextButton(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            minimumSize: const Size(0, 30),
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
            'Forgot Password?',
            style: GoogleFonts.manrope(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _passwordStrength(BuildContext context) {
    final p = _passwordController.text;
    if (p.isEmpty) {
      return Text(
        'Use 8 or more characters with a number',
        style: GoogleFonts.manrope(
          fontSize: 12.5,
          color: AppThemeColors.textTertiary(context),
        ),
      );
    }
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
    final label = score == 1
        ? 'Weak'
        : score == 2
            ? 'Good'
            : 'Strong';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 3; i++) ...[
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            height: 4,
            width: 24,
            decoration: BoxDecoration(
              color: i <= score ? color : AppThemeColors.border(context),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          if (i < 3) const SizedBox(width: 5),
        ],
        const SizedBox(width: 9),
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _divider(BuildContext context) {
    Widget line() => Expanded(
          child: Container(height: 1, color: AppThemeColors.border(context)),
        );
    return Row(
      children: [
        line(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'Or continue with',
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppThemeColors.textTertiary(context),
            ),
          ),
        ),
        line(),
      ],
    );
  }

  Widget _socialRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _socialButton(
            context,
            label: 'Google',
            mark: const SizedBox(
              width: 18,
              height: 18,
              child: CustomPaint(painter: _GoogleMarkPainter()),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _socialButton(
            context,
            label: 'Apple',
            mark: Icon(Icons.apple,
                size: 19, color: AppThemeColors.text(context)),
          ),
        ),
      ],
    );
  }

  Widget _socialButton(BuildContext context,
      {required String label, required Widget mark}) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: _busy
            ? null
            : () => setState(() {
                  _error = null;
                  _info = '$label sign in is not available yet. '
                      'Use your email and password.';
                }),
        style: OutlinedButton.styleFrom(
          backgroundColor: AppThemeColors.isDark(context)
              ? AppColors.darkCardElevated
              : const Color(0xFFF1EDE4),
          foregroundColor: AppThemeColors.text(context),
          side: BorderSide(color: AppThemeColors.border(context), width: 1),
          shape: const StadiumBorder(),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            mark,
            const SizedBox(width: 9),
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppThemeColors.text(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeLink(BuildContext context) {
    return Center(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _busy
            ? null
            : () => setState(() {
                  _isSignUp = !_isSignUp;
                  _error = null;
                  _info = null;
                }),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: _isSignUp
                    ? 'Already have an account? '
                    : 'Don\u2019t have an account? ',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  color: AppThemeColors.textSecondary(context),
                ),
              ),
              TextSpan(
                text: _isSignUp ? 'Sign In' : 'Sign Up',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _notice(BuildContext context, String text, {required bool isError}) {
    final color = isError ? AppColors.danger : AppColors.info;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.28)),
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
              style: GoogleFonts.manrope(
                fontSize: 12.5,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _submitButton(BuildContext context) {
    final label = _verifyMode
        ? 'Verify Email'
        : _resetMode
            ? (_resetSent ? 'Reset Password' : 'Send Reset Code')
            : _isSignUp
                ? 'Create Account'
                : 'Log In';
    final enabled = !_busy && _formValid;
    final isDark = AppThemeColors.isDark(context);

    return SizedBox(
      height: 54,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: enabled ? _submit : null,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shadowColor: Colors.transparent,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor:
              isDark ? const Color(0xFF2A2622) : const Color(0xFFE8E2D5),
          disabledForegroundColor: AppThemeColors.textTertiary(context),
          shape: const StadiumBorder(),
        ),
        child: _busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                label,
                style: GoogleFonts.manrope(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.1,
                ),
              ),
      ),
    );
  }
}

/// Four-colour Google "G" mark, painted at any size.
class _GoogleMarkPainter extends CustomPainter {
  const _GoogleMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = s * 0.38;
    final stroke = s * 0.18;
    final rect = Rect.fromCircle(center: center, radius: radius);

    void arc(double start, double sweep, Color color) {
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
    }

    arc(-1.5708, 1.5708, const Color(0xFF4285F4));
    arc(1.5708, 1.5708, const Color(0xFF34A853));
    arc(3.1416, 1.5708, const Color(0xFFFBBC05));
    arc(4.7124, 1.5708, const Color(0xFFEA4335));

    canvas.drawRect(
      Rect.fromLTWH(
        center.dx,
        center.dy - stroke / 2,
        radius * 0.92,
        stroke,
      ),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
      height: 54,
      child: Stack(
        children: [
          Row(
            children: [
              for (var i = 0; i < 8; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkCardElevated
                          : const Color(0xFFF1EDE4),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: i == digits.length
                            ? AppColors.primary
                            : AppThemeColors.border(context),
                        width: i == digits.length ? 1.4 : 1,
                      ),
                    ),
                    child: Text(
                      i < digits.length ? digits[i] : '',
                      style: GoogleFonts.manrope(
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

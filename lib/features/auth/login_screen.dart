import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app.dart';
import '../../core/constants/app_theme.dart';
import '../../core/services/auth_service.dart';
import '../../core/services/settings_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = 'Please enter your email and password.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final profile = await AuthService.signIn(
        email: email,
        password: password,
      );
      if (!mounted) return;
      // Apply saved theme preference before navigating
      try {
        final prefs = await SettingsService.fetchPreferences(profile.id);
        if (mounted && prefs != null) {
          ThemeNotifier.of(context).value = prefs.darkMode;
        }
      } catch (_) {}
      if (!mounted) return;
      context.go('/dashboard', extra: profile.role ?? 'student');
    } catch (e) {
      if (mounted) {
        setState(
          () => _errorMessage =
              'Login failed: ${e.toString().replaceAll('Exception: ', '')}',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showForgotPasswordDialog(BuildContext context) {
    final emailController = TextEditingController(
      text: _emailController.text.trim(),
    );
    bool isSending = false;
    bool sent = false;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) {
          final t = TC.of(context);
          return AlertDialog(
            backgroundColor: t.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: Text(
              'Reset Password',
              style: TextStyle(color: t.text, fontWeight: FontWeight.bold),
            ),
            content: SizedBox(
              width: 360,
              child: sent
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.accent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_outline,
                                color: AppTheme.accent,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Password reset email sent! Check your inbox and follow the link.',
                                  style: TextStyle(color: t.text, fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Enter your email address and we\'ll send you a link to reset your password.',
                          style: TextStyle(color: t.muted, fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: emailController,
                          style: TextStyle(color: t.text),
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            hintText: 'name@institution.edu',
                            hintStyle: TextStyle(color: t.muted, fontSize: 13),
                            prefixIcon: Icon(
                              Icons.mail_outline,
                              size: 18,
                              color: t.muted,
                            ),
                            filled: true,
                            fillColor: t.bg,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: t.div),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: t.div),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: t.primary,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            actions: sent
                ? [
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Done'),
                    ),
                  ]
                : [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel', style: TextStyle(color: t.muted)),
                    ),
                    ElevatedButton(
                      onPressed: isSending
                          ? null
                          : () async {
                              final email = emailController.text.trim();
                              if (email.isEmpty) return;
                              setDialogState(() => isSending = true);
                              try {
                                await AuthService.resetPassword(email);
                                setDialogState(() {
                                  isSending = false;
                                  sent = true;
                                });
                              } catch (e) {
                                setDialogState(() => isSending = false);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Failed: ${e.toString()}'),
                                      backgroundColor: AppTheme.danger,
                                    ),
                                  );
                                }
                              }
                            },
                      child: isSending
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Send Reset Link'),
                    ),
                  ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
    final isDark = ThemeNotifier.isDark(context);
    final leftBg = isDark ? AppTheme.darkSurface : AppTheme.primary;
    final leftPrimary = isDark ? AppTheme.darkPrimary : Colors.white;
    final leftSub = isDark ? AppTheme.darkMuted : Colors.white70;

    return Scaffold(
      backgroundColor: t.bg,
      body: Row(
        children: [
          // ── LEFT — Branding ───────────────────────────────────────────────
          Expanded(
            child: Container(
              color: leftBg,
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: leftPrimary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.hub, color: leftPrimary, size: 32),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Innovation\nExcellence Portal',
                    style: TextStyle(
                      color: leftPrimary,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Empowering Institutional Innovation',
                    style: TextStyle(color: leftSub, fontSize: 15),
                  ),
                  const SizedBox(height: 48),
                  ...[
                    'Track innovation excellence indicators',
                    'Role-based access for all stakeholders',
                    'Real-time analytics and leaderboards',
                  ].map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            color: AppTheme.accent,
                            size: 16,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            f,
                            style: TextStyle(color: leftSub, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── RIGHT — Login form ────────────────────────────────────────────
          Expanded(
            child: Container(
              color: t.bg,
              child: Center(
                child: Container(
                  width: 420,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: t.card,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 24,
                        color: Colors.black.withOpacity(isDark ? 0.4 : 0.08),
                        offset: const Offset(0, 8),
                      ),
                    ],
                    border: isDark
                        ? Border.all(color: AppTheme.darkDivider)
                        : null,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome Back',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: t.text,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Sign in to continue to your dashboard',
                          style: TextStyle(fontSize: 13, color: t.muted),
                        ),
                        const SizedBox(height: 28),

                        // Error banner
                        if (_errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.danger.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: AppTheme.danger,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: const TextStyle(
                                      color: AppTheme.danger,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Email
                        _label('Email Address', t),
                        const SizedBox(height: 6),
                        _inputField(
                          controller: _emailController,
                          hint: 'name@institution.edu',
                          icon: Icons.mail_outline,
                          t: t,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 16),

                        // Password
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _label('Password', t),
                            TextButton(
                              onPressed: () {},
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                              ),
                              child: TextButton(
                                onPressed: () =>
                                    _showForgotPasswordDialog(context),
                                child: Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: t.primary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _inputField(
                          controller: _passwordController,
                          hint: '••••••••',
                          icon: Icons.lock_outline,
                          obscure: _obscurePassword,
                          t: t,
                          isDark: isDark,
                          suffix: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 18,
                              color: t.muted,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Login button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: t.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Login to Portal',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        const SizedBox(height: 20),
                        Center(
                          child: Text(
                            'Access level is automatically assigned based on your role.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11, color: t.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text, TC t) => Text(
    text,
    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: t.text),
  );

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required TC t,
    required bool isDark,
    bool obscure = false,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: TextStyle(color: t.text),
      onSubmitted: (_) => _login(),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: t.muted, fontSize: 13),
        prefixIcon: Icon(icon, size: 18, color: t.muted),
        suffixIcon: suffix,
        filled: true,
        fillColor: isDark ? AppTheme.darkSurface : const Color(0xFFF9FAFB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: t.div),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: t.div),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: t.primary, width: 1.5),
        ),
      ),
    );
  }
}

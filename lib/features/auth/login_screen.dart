import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app.dart';
import '../../core/constants/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String selectedRole = 'admin';
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    final t = TC.of(context);
    final isDark = ThemeNotifier.isDark(context);

    // Left side — in dark mode becomes deep violet/dark surface
    final leftBg = isDark ? AppTheme.darkSurface : AppTheme.primary;
    final leftPrimary = isDark ? AppTheme.darkPrimary : Colors.white;
    final leftSub = isDark ? AppTheme.darkMuted : Colors.white70;

    return Scaffold(
      backgroundColor: t.bg,
      body: Row(
        children: [
          // ── LEFT SIDE — Branding ──────────────────────────────────────
          Expanded(
            flex: 1,
            child: Container(
              color: leftBg,
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo icon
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
                  // Feature bullets
                  ...[
                    'Track innovation excellence indicators',
                    'Role-based access for all stakeholders',
                    'Real-time analytics and leaderboards',
                  ].map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Icon(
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

          // ── RIGHT SIDE — Login Form ───────────────────────────────────
          Expanded(
            flex: 1,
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
                        // Header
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

                        // Email
                        Text(
                          'Email Address',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: t.text,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          style: TextStyle(color: t.text),
                          decoration: InputDecoration(
                            hintText: 'name@institution.edu',
                            hintStyle: TextStyle(color: t.muted, fontSize: 13),
                            prefixIcon: Icon(
                              Icons.mail_outline,
                              size: 18,
                              color: t.muted,
                            ),
                            filled: true,
                            fillColor: isDark
                                ? AppTheme.darkSurface
                                : const Color(0xFFF9FAFB),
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
                        const SizedBox(height: 16),

                        // Password
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Password',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: t.text,
                              ),
                            ),
                            TextButton(
                              onPressed: () {},
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                              ),
                              child: Text(
                                'Forgot Password?',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: t.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          obscureText: _obscurePassword,
                          style: TextStyle(color: t.text),
                          decoration: InputDecoration(
                            hintText: '••••••••',
                            hintStyle: TextStyle(color: t.muted),
                            prefixIcon: Icon(
                              Icons.lock_outline,
                              size: 18,
                              color: t.muted,
                            ),
                            suffixIcon: IconButton(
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
                            filled: true,
                            fillColor: isDark
                                ? AppTheme.darkSurface
                                : const Color(0xFFF9FAFB),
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
                        const SizedBox(height: 20),

                        // Role selector (testing only)
                        Text(
                          'Select Role (Testing)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: t.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: selectedRole,
                          dropdownColor: t.card,
                          style: TextStyle(color: t.text, fontSize: 13),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: isDark
                                ? AppTheme.darkSurface
                                : const Color(0xFFF9FAFB),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: t.div),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: t.div),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'admin',
                              child: Text(
                                'Admin',
                                style: TextStyle(color: t.text),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'faculty',
                              child: Text(
                                'Faculty',
                                style: TextStyle(color: t.text),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'student',
                              child: Text(
                                'Student',
                                style: TextStyle(color: t.text),
                              ),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => selectedRole = value!),
                        ),
                        const SizedBox(height: 24),

                        // Login button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () =>
                                context.go('/dashboard', extra: selectedRole),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: t.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Login to Portal',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Divider
                        Row(
                          children: [
                            Expanded(child: Divider(color: t.div)),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                'OR',
                                style: TextStyle(fontSize: 12, color: t.muted),
                              ),
                            ),
                            Expanded(child: Divider(color: t.div)),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // SSO button
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {},
                            icon: Icon(
                              Icons.key_outlined,
                              size: 16,
                              color: t.text,
                            ),
                            label: Text(
                              'Login with Institutional SSO',
                              style: TextStyle(fontSize: 13, color: t.text),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              side: BorderSide(color: t.div),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Footer note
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
}

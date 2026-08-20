import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'signup_screen.dart';
import 'forgot_password/forgot_password_screen.dart';
import '../../../core/services/api_service.dart';
import '../main/main_screen.dart';
import '../hod/hod_main_screen.dart';
import '../admin/admin_main_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design tokens — single source of truth
// ─────────────────────────────────────────────────────────────────────────────
class _T {
  _T._();
  static const Color background = Color(0xFFF8FAFC);
  static const Color primary = Color(0xFF0F172A);
  static const Color accent = Color(0xFF2563EB);
  static const Color accentPress = Color(0xFF1D4ED8);
  static const Color accentMuted = Color(0xFFDBEAFE); // blue-100
  static const Color secondaryTxt = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  static const Color card = Colors.white;
  static const Color muted = Color(0xFF94A3B8);
}

// ─────────────────────────────────────────────────────────────────────────────
// LoginScreen
// ─────────────────────────────────────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  // ── State ──────────────────────────────────────────────────────────────────
  bool _obscure = true;
  bool _loading = false;
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  // ── Animation ──────────────────────────────────────────────────────────────
  late final AnimationController _anim;
  late final Animation<double> _logoFade;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _formSlide;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));

    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // 0 – 300 ms  : logo fades in
    _logoFade = CurvedAnimation(
      parent: _anim,
      curve: const Interval(0.0, 0.30, curve: Curves.easeIn),
    );

    // 300 – 700 ms : card fades in (content visible from this point)
    _cardFade = CurvedAnimation(
      parent: _anim,
      curve: const Interval(0.30, 0.70, curve: Curves.easeIn),
    );

    // 700 – 1000 ms : form content slides up to rest
    _formSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _anim,
      curve: const Interval(0.70, 1.0, curve: Curves.easeOut),
    ));

    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Business logic — unchanged
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> _openWebsite() async {
    final uri = Uri.parse('https://digiinksolutions.com');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _handleLogin() async {
    final username = _userCtrl.text.trim();
    final password = _passCtrl.text.trim();

    if (username.isEmpty || password.isEmpty) {
      _showDialog('Error', 'Please enter all fields');
      return;
    }

    setState(() => _loading = true);
    final result = await ApiService.login(username, password);
    if (!mounted) return;
    setState(() => _loading = false);

    if (result['success']) {
      print('FULL RESPONSE: $result'); // DEBUG

      final prefs = await SharedPreferences.getInstance();

      if (result['token'] == null) {
        _showDialog('Error', 'Invalid server response (token missing)');
        return;
      }

      await prefs.setString('token', result['token']);
      await prefs.setBool('isLoggedIn', true);

      final String role =
          result['data']?['role'] ?? result['user']?['role'] ?? 'USER';
      print('ROLE: $role'); // DEBUG
      await prefs.setString('role', role);

      if (!mounted) return;

      if (role == 'ADMIN') {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const AdminTicketSearchScreen()));
      } else if (role == 'HOD') {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const HODMainScreen()));
      } else {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const MainScreen()));
      }
    } else {
      _showDialog('Login Failed', result['message'] ?? 'Something went wrong');
    }
  }

  void _showDialog(String title, String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.w700, fontSize: 16, color: _T.primary)),
        content: Text(msg,
            style: const TextStyle(color: _T.secondaryTxt, fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK',
                style:
                    TextStyle(color: _T.accent, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.light(useMaterial3: true),
      child: Scaffold(
        backgroundColor: _T.background,
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom,
              ),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 52),

                      // ── Logo ──────────────────────────────────────────
                      FadeTransition(
                        opacity: _logoFade,
                        child: const _LogoSection(),
                      ),

                      const SizedBox(height: 36),

                      // ── Login card ────────────────────────────────────
                      FadeTransition(
                        opacity: _cardFade,
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: _T.card,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x0F000000), // ~6% black
                                blurRadius: 30,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: SlideTransition(
                            position: _formSlide,
                            child: Padding(
                              padding: const EdgeInsets.all(28),
                              child: _LoginCardBody(
                                userCtrl: _userCtrl,
                                passCtrl: _passCtrl,
                                obscure: _obscure,
                                loading: _loading,
                                onToggle: () =>
                                    setState(() => _obscure = !_obscure),
                                onLogin: _handleLogin,
                                onForgot: () => Navigator.push(
                                  context,
                                  PageRouteBuilder(
                                    pageBuilder: (_, __, ___) =>
                                        const ForgotPasswordScreen(),
                                    transitionsBuilder: (_, a, __, c) =>
                                        FadeTransition(opacity: a, child: c),
                                    transitionDuration:
                                        const Duration(milliseconds: 400),
                                  ),
                                ),
                                onSignup: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const SignupScreen()),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const Spacer(),

                      // ── Footer ────────────────────────────────────────
                      FadeTransition(
                        opacity: _cardFade,
                        child: _Footer(onTap: _openWebsite),
                      ),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _LogoSection
// ─────────────────────────────────────────────────────────────────────────────
class _LogoSection extends StatelessWidget {
  const _LogoSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Logo container
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000), // ~8% black
                blurRadius: 20,
                offset: Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(14),
          child: Image.asset(
            'assets/images/rapid_logo.png',
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 18),

        // Brand name
        const Text(
          'RAPID DESK',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: _T.primary,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 5),

        // Tagline
        const Text(
          'Support  •  Track  •  Resolve',
          style: TextStyle(
            fontSize: 12,
            color: _T.secondaryTxt,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _LoginCardBody
// ─────────────────────────────────────────────────────────────────────────────
class _LoginCardBody extends StatelessWidget {
  const _LoginCardBody({
    required this.userCtrl,
    required this.passCtrl,
    required this.obscure,
    required this.loading,
    required this.onToggle,
    required this.onLogin,
    required this.onForgot,
    required this.onSignup,
  });

  final TextEditingController userCtrl;
  final TextEditingController passCtrl;
  final bool obscure;
  final bool loading;
  final VoidCallback onToggle;
  final VoidCallback onLogin;
  final VoidCallback onForgot;
  final VoidCallback onSignup;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Card heading
        const Text(
          'Welcome Back',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: _T.primary,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Login to access your dashboard.',
          style: TextStyle(fontSize: 13, color: _T.secondaryTxt),
        ),
        const SizedBox(height: 16),

        // Blue accent bar
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: _T.accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),

        const SizedBox(height: 26),

        // User ID
        const _FieldLabel('User ID'),
        const SizedBox(height: 8),
        _SaasField(
          controller: userCtrl,
          hint: 'Enter your user ID',
          icon: Icons.person_outline_rounded,
        ),

        const SizedBox(height: 16),

        // Password
        const _FieldLabel('Password'),
        const SizedBox(height: 8),
        _SaasPasswordField(
          controller: passCtrl,
          obscure: obscure,
          onToggle: onToggle,
        ),

        // Forgot password — right-aligned
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: onForgot,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Forgot Password?',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _T.accent,
              ),
            ),
          ),
        ),

        const SizedBox(height: 6),

        // Sign In button
        _SignInButton(loading: loading, onPressed: onLogin),

        const SizedBox(height: 22),

        // Divider
        const Divider(color: _T.border, height: 1, thickness: 1),

        const SizedBox(height: 18),

        // Create account row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'New to Rapid Desk? ',
              style: TextStyle(fontSize: 13, color: _T.secondaryTxt),
            ),
            GestureDetector(
              onTap: onSignup,
              child: const Text(
                'Create Account',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _T.accent,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _SaasField  —  standard text input
// ─────────────────────────────────────────────────────────────────────────────
class _SaasField extends StatelessWidget {
  const _SaasField({
    required this.controller,
    required this.hint,
    required this.icon,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: const TextStyle(
        fontSize: 14,
        color: _T.primary,
        fontWeight: FontWeight.w500,
      ),
      decoration: _saasDecoration(
        hint: hint,
        prefixIcon: Icon(icon, color: _T.secondaryTxt, size: 20),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _SaasPasswordField
// ─────────────────────────────────────────────────────────────────────────────
class _SaasPasswordField extends StatelessWidget {
  const _SaasPasswordField({
    required this.controller,
    required this.obscure,
    required this.onToggle,
  });

  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(
        fontSize: 14,
        color: _T.primary,
        fontWeight: FontWeight.w500,
      ),
      decoration: _saasDecoration(
        hint: 'Enter your password',
        prefixIcon: const Icon(Icons.lock_outline_rounded,
            color: _T.secondaryTxt, size: 20),
        suffixIcon: IconButton(
          splashRadius: 18,
          icon: Icon(
            obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: _T.secondaryTxt,
            size: 20,
          ),
          onPressed: onToggle,
        ),
      ),
    );
  }
}

// Shared decoration builder for all SaaS text fields
InputDecoration _saasDecoration({
  required String hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  const radius = Radius.circular(16);
  final shape =
      RoundedRectangleBorder(borderRadius: const BorderRadius.all(radius));
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(
        color: _T.secondaryTxt, fontSize: 14, fontWeight: FontWeight.w400),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: _T.background,
    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
    border: OutlineInputBorder(
        borderRadius: const BorderRadius.all(radius),
        borderSide: const BorderSide(color: _T.border)),
    enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(radius),
        borderSide: const BorderSide(color: _T.border)),
    focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(radius),
        borderSide: const BorderSide(color: _T.accent, width: 1.5)),
    errorBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(radius),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5)),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// _SignInButton
// ─────────────────────────────────────────────────────────────────────────────
class _SignInButton extends StatelessWidget {
  const _SignInButton({required this.loading, required this.onPressed});

  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ButtonStyle(
          // Background: #2563EB → pressed #1D4ED8 → disabled blue-300
          backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.disabled)) {
              return const Color(0xFF93C5FD);
            }
            if (states.contains(WidgetState.pressed)) {
              return _T.accentPress;
            }
            return _T.accent;
          }),
          foregroundColor: WidgetStateProperty.all(Colors.white),
          elevation: WidgetStateProperty.resolveWith<double>(
              (s) => s.contains(WidgetState.pressed) ? 2 : 4),
          shadowColor:
              WidgetStateProperty.all(const Color(0x402563EB)), // ~25% blue
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          overlayColor:
              WidgetStateProperty.all(const Color(0x1AFFFFFF)), // white ripple
        ),
        child: loading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.2, color: Colors.white))
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Sign In',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded,
                      color: Colors.white, size: 18),
                ],
              ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _FieldLabel
// ─────────────────────────────────────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: _T.primary,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _Footer
// ─────────────────────────────────────────────────────────────────────────────
class _Footer extends StatelessWidget {
  const _Footer({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: const Column(
        children: [
          Text(
            'Powered by',
            style: TextStyle(fontSize: 11, color: _T.muted),
          ),
          SizedBox(height: 2),
          Text(
            'Digiink Solutions LLP',
            style: TextStyle(
              fontSize: 11,
              color: _T.muted,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: _T.muted,
            ),
          ),
        ],
      ),
    );
  }
}

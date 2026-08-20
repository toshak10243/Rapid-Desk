import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../widgets/custom_textfield.dart';
import '../login_screen.dart';
import 'package:rapid_desk_app/core/services/api_service.dart';

// ─────────────────────────────────────────────
//  Design Tokens  (matches full screen family)
// ─────────────────────────────────────────────
const _bg = Color(0xFFF8FAFC);
const _card = Color(0xFFFFFFFF);
const _primary = Color(0xFF0F172A);
const _accent = Color(0xFF2563EB);
const _accentDark = Color(0xFF1D4ED8);
const _secondary = Color(0xFF64748B);
const _border = Color(0xFFE2E8F0);
const _error = Color(0xFFEF4444);
const _success = Color(0xFF10B981);
const _successBg = Color(0xFFECFDF5);

class NewPasswordScreen extends StatefulWidget {
  final String email;

  const NewPasswordScreen({
    super.key,
    required this.email,
  });

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController passController = TextEditingController();
  final TextEditingController confirmPassController = TextEditingController();
  bool isPasswordHidden = true;
  bool isConfirmHidden = true;

  String? _passError;
  String? _confirmPassError;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.1, 1.0, curve: Curves.easeIn),
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.1, 1.0, curve: Curves.easeOut),
    ));

    _scaleAnim = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    passController.dispose();
    confirmPassController.dispose();
    super.dispose();
  }

  bool _validatePassword(String pass) {
    return pass.length >= 8 &&
        RegExp(r'[A-Z]').hasMatch(pass) &&
        RegExp(r'[0-9]').hasMatch(pass);
  }

  void _resetPassword() async {
    setState(() {
      _passError = null;
      _confirmPassError = null;
    });

    bool hasError = false;

    if (passController.text.isEmpty) {
      setState(() => _passError = 'Password is required');
      hasError = true;
    } else if (!_validatePassword(passController.text)) {
      setState(
          () => _passError = 'Min 8 chars, 1 uppercase & 1 number required');
      hasError = true;
    }

    if (confirmPassController.text.isEmpty) {
      setState(() => _confirmPassError = 'Please confirm your password');
      hasError = true;
    } else if (passController.text != confirmPassController.text) {
      setState(() => _confirmPassError = 'Passwords do not match');
      hasError = true;
    }

    if (hasError) return;

    try {
      final result = await ApiService.resetPassword(
        email: widget.email,
        password: passController.text.trim(),
      );

      if (result['success'] == true) {
        _showSuccessDialog();
      } else {
        setState(() => _passError = result['message']);
      }
    } catch (e) {
      setState(() => _passError = "Network error");
    }
  }

  // ─────────────────────────────────────────────
  //  Success Dialog — Enterprise SaaS
  // ─────────────────────────────────────────────
  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: _card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 36, 28, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Success icon container
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: _successBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: _success,
                  size: 38,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Password Reset!",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: _primary,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Your password has been changed successfully. You can now login with your new credentials.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _secondary,
                  fontSize: 14,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushAndRemoveUntil(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) => const LoginScreen(),
                        transitionsBuilder: (_, animation, __, child) =>
                            FadeTransition(opacity: animation, child: child),
                        transitionDuration: const Duration(milliseconds: 400),
                      ),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text(
                    "Continue to Login",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  Build
  // ─────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.light().copyWith(
        scaffoldBackgroundColor: _bg,
        colorScheme: const ColorScheme.light(primary: _accent),
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: _bg,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Back button row ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: _primary, size: 18),
                    style: IconButton.styleFrom(
                      backgroundColor: _card,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      side: const BorderSide(color: _border),
                      padding: const EdgeInsets.all(10),
                    ),
                  ),
                ),
              ),

              // ── Scrollable content ──
              Expanded(
                child: SlideTransition(
                  position: _slideAnim,
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 64),

                          // ── Icon container ──
                          Center(
                            child: ScaleTransition(
                              scale: _scaleAnim,
                              child: Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: _card,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.06),
                                      blurRadius: 30,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.lock_rounded,
                                  color: _accent,
                                  size: 34,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // ── Eyebrow label ──
                          const Center(
                            child: Text(
                              'SET NEW PASSWORD',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _accent,
                                letterSpacing: 2,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // ── Title ──
                          const Text(
                            "Set New Password",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: _primary,
                              letterSpacing: -0.6,
                            ),
                          ),

                          const SizedBox(height: 8),

                          // ── Subtitle ──
                          const Text(
                            "Choose a strong password for your account.",
                            style: TextStyle(
                              fontSize: 14,
                              color: _secondary,
                              height: 1.5,
                            ),
                          ),

                          const SizedBox(height: 36),

                          // ── New Password field ──
                          _fieldLabel("New Password"),
                          const SizedBox(height: 8),
                          CustomTextField(
                            controller: passController,
                            hint: "Min 8 chars, 1 uppercase, 1 number",
                            icon: Icons.lock_outline,
                            isPassword: true,
                            obscureText: isPasswordHidden,
                            togglePassword: () => setState(
                                () => isPasswordHidden = !isPasswordHidden),
                          ),
                          _errorText(_passError),

                          const SizedBox(height: 20),

                          // ── Confirm Password field ──
                          _fieldLabel("Confirm Password"),
                          const SizedBox(height: 8),
                          CustomTextField(
                            controller: confirmPassController,
                            hint: "Retype your password",
                            icon: Icons.lock_reset_rounded,
                            isPassword: true,
                            obscureText: isConfirmHidden,
                            togglePassword: () => setState(
                                () => isConfirmHidden = !isConfirmHidden),
                          ),
                          _errorText(_confirmPassError),

                          const SizedBox(height: 20),

                          // ── Password requirements card ──
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: _card,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: _border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.info_outline_rounded,
                                        color: _accent, size: 16),
                                    SizedBox(width: 8),
                                    Text(
                                      "Password requirements",
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: _primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                _requirementRow("At least 8 characters"),
                                _requirementRow("At least 1 uppercase letter"),
                                _requirementRow("At least 1 number"),
                              ],
                            ),
                          ),

                          const SizedBox(height: 32),

                          // ── Reset Password Button ──
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _resetPassword,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _accent,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                              ).copyWith(
                                overlayColor:
                                    MaterialStateProperty.resolveWith((states) {
                                  if (states.contains(MaterialState.pressed)) {
                                    return _accentDark;
                                  }
                                  return null;
                                }),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Reset Password",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(Icons.arrow_forward_rounded, size: 18),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  Helper Widgets
  // ─────────────────────────────────────────────

  Widget _fieldLabel(String text) => Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: _primary,
        ),
      );

  Widget _errorText(String? msg) {
    if (msg == null) return const SizedBox(height: 4);
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 2),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, size: 13, color: _error),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              msg,
              style: const TextStyle(fontSize: 12, color: _error),
            ),
          ),
        ],
      ),
    );
  }

  Widget _requirementRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline_rounded,
              size: 14, color: _accent),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(fontSize: 13, color: _secondary),
          ),
        ],
      ),
    );
  }
}

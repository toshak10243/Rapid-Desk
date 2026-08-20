import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../widgets/custom_textfield.dart';
import 'reset_otp_screen.dart';
import 'package:rapid_desk_app/core/services/api_service.dart';

// ─────────────────────────────────────────────
//  Design Tokens  (matches EmailOtpScreen)
// ─────────────────────────────────────────────
const _bg = Color(0xFFF8FAFC);
const _card = Color(0xFFFFFFFF);
const _primary = Color(0xFF0F172A);
const _accent = Color(0xFF2563EB);
const _accentDark = Color(0xFF1D4ED8);
const _accentPill = Color(0xFFEFF6FF);
const _accentBorder = Color(0xFFBFDBFE);
const _secondary = Color(0xFF64748B);
const _border = Color(0xFFE2E8F0);
const _error = Color(0xFFEF4444);

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController emailController = TextEditingController();
  bool _isLoading = false;
  String? _emailError;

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
    emailController.dispose();
    super.dispose();
  }

  bool _validateEmail(String email) {
    return RegExp(r'^[\w.-]+@[\w.-]+\.\w{2,}$').hasMatch(email);
  }

  void _handleNext() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      setState(() => _emailError = 'Email address is required');
      return;
    }

    if (!_validateEmail(email)) {
      setState(() => _emailError = 'Enter a valid email address');
      return;
    }

    setState(() {
      _isLoading = true;
      _emailError = null;
    });

    try {
      final result = await ApiService.sendResetOtp(email);

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("OTP sent successfully"),
            backgroundColor: Color(0xFF10B981),
          ),
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ResetOtpScreen(email: email),
          ),
        );
      } else {
        setState(
            () => _emailError = result['message'] ?? "Something went wrong");
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _emailError = "Network error. Please try again.";
      });
    }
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
                                  Icons.lock_reset_rounded,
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
                              'ACCOUNT RECOVERY',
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
                            "Forgot Password?",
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
                            "Enter your registered email to receive a reset OTP.",
                            style: TextStyle(
                              fontSize: 14,
                              color: _secondary,
                              height: 1.5,
                            ),
                          ),

                          const SizedBox(height: 36),

                          // ── Section label ──
                          _sectionLabel("Registered Email"),

                          const SizedBox(height: 8),

                          // ── Email field ──
                          CustomTextField(
                            controller: emailController,
                            hint: "yourname@company.com",
                            icon: Icons.email_outlined,
                          ),

                          // ── Error ──
                          _errorText(_emailError),

                          const SizedBox(height: 16),

                          // ── Info card ──
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: _card,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: _border),
                            ),
                            child: const Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 1),
                                  child: Icon(
                                    Icons.info_outline_rounded,
                                    color: _accent,
                                    size: 16,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    "A 6-digit OTP will be sent to this email. Please enter the email associated with your Rapid Desk account.",
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: _secondary,
                                      height: 1.55,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 32),

                          // ── Send OTP Button ──
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _handleNext,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _accent,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor:
                                    _accent.withOpacity(0.6),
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
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "Send OTP",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(Icons.arrow_forward_rounded,
                                            size: 18),
                                      ],
                                    ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // ── Back to login ──
                          Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  "Remembered your password? ",
                                  style: TextStyle(
                                    color: _secondary,
                                    fontSize: 13,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: const Text(
                                    "Login",
                                    style: TextStyle(
                                      color: _accent,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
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

  Widget _sectionLabel(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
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
}

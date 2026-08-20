import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'login_screen.dart';
import '../../../core/services/api_service.dart';
import 'dart:io';

// ─────────────────────────────────────────────
//  Design Tokens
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
const _success = Color(0xFF10B981);
const _successBg = Color(0xFFECFDF5);
const _error = Color(0xFFEF4444);

class EmailOtpScreen extends StatefulWidget {
  final File? profileImage;
  final String email;
  final String username;
  final String phone;
  final String password;
  final String fullName;
  final String? department;
  final String designation;
  final String floorNumber;
  final String cabinNumber;

  const EmailOtpScreen({
    super.key,
    required this.email,
    required this.username,
    required this.phone,
    required this.password,
    required this.fullName,
    required this.department,
    required this.designation,
    required this.floorNumber,
    required this.cabinNumber,
    required this.profileImage,
  });

  @override
  State<EmailOtpScreen> createState() => _EmailOtpScreenState();
}

class _EmailOtpScreenState extends State<EmailOtpScreen>
    with SingleTickerProviderStateMixin {
  // ── 6 OTP boxes ──
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  bool _isVerifying = false;
  bool _isResending = false;
  String? _errorMsg;

  // ── Resend countdown ──
  int _resendSeconds = 60;
  Timer? _resendTimer;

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
    _startResendTimer();
    _sendOtp();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _animController.dispose();
    for (final c in _otpControllers) c.dispose();
    for (final f in _focusNodes) f.dispose();
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_resendSeconds == 0) {
        t.cancel();
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  void _sendOtp() async {
    final result = await ApiService.sendSignupOtp(widget.email);
    if (!result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: _error,
        ),
      );
    }
  }

  String get _enteredOtp => _otpControllers.map((c) => c.text).join();

  void _verifyOtp() async {
    final otp = _enteredOtp;
    if (otp.length < 6) {
      setState(() => _errorMsg = 'Please enter the complete 6-digit OTP');
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMsg = null;
    });

    final result = await ApiService.verifySignupOtpMultipart(
      email: widget.email,
      otp: otp,
      username: widget.username,
      phone: widget.phone,
      password: widget.password,
      fullName: widget.fullName,
      department: widget.department,
      designation: widget.designation,
      floorNumber: widget.floorNumber,
      cabinNumber: widget.cabinNumber,
      profileImage: widget.profileImage,
    );

    if (!mounted) return;
    setState(() => _isVerifying = false);

    if (result['success']) {
      _showSuccessDialog();
    } else {
      setState(() => _errorMsg = result['message']);
    }
  }

  void _resendOtp() async {
    if (_resendSeconds > 0) return;

    setState(() => _isResending = true);
    final result = await ApiService.sendSignupOtp(widget.email);
    if (!mounted) return;
    setState(() => _isResending = false);

    if (result['success']) {
      _startResendTimer();
      for (final c in _otpControllers) c.clear();
      _focusNodes.first.requestFocus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('OTP resent successfully'),
          backgroundColor: _success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: _error,
        ),
      );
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
                  Icons.verified_rounded,
                  color: _success,
                  size: 38,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Account Created!",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: _primary,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Welcome, ${widget.fullName}.\nYour email has been verified and your account is ready.",
                textAlign: TextAlign.center,
                style: const TextStyle(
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
                        transitionsBuilder: (_, anim, __, child) =>
                            FadeTransition(opacity: anim, child: child),
                        transitionDuration: const Duration(milliseconds: 500),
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
                    "Go to Login",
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
    final topPad = MediaQuery.of(context).padding.top;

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
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 64),

                          // ── Icon container ──
                          ScaleTransition(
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
                                Icons.mark_email_read_rounded,
                                color: _accent,
                                size: 34,
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // ── Eyebrow label ──
                          const Text(
                            'EMAIL VERIFICATION',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _accent,
                              letterSpacing: 2,
                            ),
                          ),

                          const SizedBox(height: 20),

                          // ── Title ──
                          const Text(
                            "Check Your Email",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: _primary,
                              letterSpacing: -0.6,
                            ),
                          ),

                          const SizedBox(height: 10),

                          // ── Subtitle ──
                          const Text(
                            "We sent a 6-digit verification code to",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: _secondary,
                              height: 1.5,
                            ),
                          ),

                          const SizedBox(height: 10),

                          // ── Email pill ──
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: _accentPill,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _accentBorder),
                            ),
                            child: Text(
                              widget.email,
                              style: const TextStyle(
                                color: _accent,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),

                          const SizedBox(height: 40),

                          // ── OTP Boxes ──
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(6, (i) => _otpBox(i)),
                          ),

                          // ── Error message ──
                          if (_errorMsg != null) ...[
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.info_outline_rounded,
                                    size: 14, color: _error),
                                const SizedBox(width: 6),
                                Text(
                                  _errorMsg!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: _error,
                                  ),
                                ),
                              ],
                            ),
                          ],

                          const SizedBox(height: 32),

                          // ── Verify Button ──
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _isVerifying ? null : _verifyOtp,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    _isVerifying ? _secondary : _accent,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor:
                                    _accent.withOpacity(0.6),
                                elevation: 0,
                                shadowColor: _accent.withOpacity(0.12),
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
                              child: _isVerifying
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
                                          "Verify OTP",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(Icons.verified_rounded, size: 18),
                                      ],
                                    ),
                            ),
                          ),

                          const SizedBox(height: 28),

                          // ── Resend section ──
                          _resendSeconds > 0
                              ? Text.rich(
                                  TextSpan(
                                    style: const TextStyle(
                                        fontSize: 13, color: _secondary),
                                    children: [
                                      const TextSpan(text: "Resend OTP in "),
                                      TextSpan(
                                        text: _resendSeconds
                                                .toString()
                                                .padLeft(2, '0')
                                                .contains(':')
                                            ? _resendSeconds
                                                .toString()
                                                .padLeft(2, '0')
                                            : "00:${_resendSeconds.toString().padLeft(2, '0')}",
                                        style: const TextStyle(
                                          color: _accent,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : GestureDetector(
                                  onTap: _isResending ? null : _resendOtp,
                                  child: _isResending
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            color: _accent,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text(
                                          "Didn't receive OTP? Resend",
                                          style: TextStyle(
                                            color: _accent,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                ),

                          const SizedBox(height: 28),

                          // ── Info note card ──
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: _card,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: _border),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 1),
                                  child: Icon(
                                    Icons.info_outline_rounded,
                                    color: _accent,
                                    size: 16,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    "OTP is valid for 10 minutes.\nCheck spam/junk folder if not received.",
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
  //  OTP Box — modern SaaS input
  // ─────────────────────────────────────────────
  Widget _otpBox(int index) {
    return SizedBox(
      width: 52,
      height: 58,
      child: TextField(
        controller: _otpControllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: _primary,
        ),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: _card,
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _border, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: _accent, width: 2),
          ),
        ),
        onChanged: (val) {
          setState(() => _errorMsg = null);
          if (val.isNotEmpty && index < 5) {
            _focusNodes[index + 1].requestFocus();
          } else if (val.isEmpty && index > 0) {
            _focusNodes[index - 1].requestFocus();
          }
          if (_enteredOtp.length == 6) {
            FocusScope.of(context).unfocus();
          }
        },
      ),
    );
  }
}

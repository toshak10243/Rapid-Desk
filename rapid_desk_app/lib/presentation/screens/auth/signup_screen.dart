import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'login_screen.dart';
import 'email_otp_screen.dart';
import '../../../core/services/api_service.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design tokens — identical to login_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
class _T {
  _T._();
  static const Color background = Color(0xFFF8FAFC);
  static const Color primary = Color(0xFF0F172A);
  static const Color accent = Color(0xFF2563EB);
  static const Color accentPress = Color(0xFF1D4ED8);
  static const Color accentLight = Color(0xFFDBEAFE); // blue-100
  static const Color accentLighter = Color(0xFFEFF6FF); // blue-50
  static const Color secondaryTxt = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  static const Color card = Colors.white;
  static const Color muted = Color(0xFF94A3B8);
  static const Color errorRed = Color(0xFFEF4444);
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared input decoration factory — mirrors login_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
InputDecoration _saasDecoration({
  required String hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  const r = Radius.circular(16);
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
        borderRadius: const BorderRadius.all(r),
        borderSide: const BorderSide(color: _T.border)),
    enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(r),
        borderSide: const BorderSide(color: _T.border)),
    focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(r),
        borderSide: const BorderSide(color: _T.accent, width: 1.5)),
    errorBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(r),
        borderSide: const BorderSide(color: _T.errorRed, width: 1.5)),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// SignupScreen
// ─────────────────────────────────────────────────────────────────────────────
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with SingleTickerProviderStateMixin {
  // ── Controllers — unchanged ────────────────────────────────────────────────
  final usernameController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final designationController = TextEditingController();
  final departmentController = TextEditingController();
  final floorController = TextEditingController();
  final cabinController = TextEditingController();
  final passController = TextEditingController();
  final confirmPassController = TextEditingController();

  bool isPasswordHidden = true;
  bool isConfirmHidden = true;
  bool isLoading = false;
  File? selectedImage;

  final Map<String, String?> _errors = {};

  // ── Animation ──────────────────────────────────────────────────────────────
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeIn),
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
    ));

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    usernameController.dispose();
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    designationController.dispose();
    departmentController.dispose();
    floorController.dispose();
    cabinController.dispose();
    passController.dispose();
    confirmPassController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Business logic — unchanged
  // ─────────────────────────────────────────────────────────────────────────
  bool _validateEmail(String email) =>
      RegExp(r'^[\w.-]+@[\w.-]+\.\w{2,}$').hasMatch(email);

  bool _validatePhone(String phone) => RegExp(r'^[6-9]\d{9}$').hasMatch(phone);

  bool _validatePassword(String pass) =>
      pass.length >= 8 &&
      RegExp(r'[A-Z]').hasMatch(pass) &&
      RegExp(r'[0-9]').hasMatch(pass);

  bool _validateUsername(String username) =>
      RegExp(r'^[a-zA-Z0-9_]{4,20}$').hasMatch(username);

  Future<void> handleSignup() async {
    if (isLoading) return;
    setState(() => _errors.clear());

    final Map<String, String?> newErrors = {};

    if (usernameController.text.trim().isEmpty)
      newErrors['username'] = 'Username is required';
    if (emailController.text.trim().isEmpty)
      newErrors['email'] = 'Email is required';
    if (phoneController.text.trim().isEmpty)
      newErrors['phone'] = 'Phone is required';
    if (passController.text.isEmpty || confirmPassController.text.isEmpty)
      newErrors['password'] = 'Password required';
    if (passController.text != confirmPassController.text)
      newErrors['confirmPass'] = 'Passwords do not match';

    if (newErrors.isNotEmpty) {
      setState(() => _errors.addAll(newErrors));
      return;
    }

    setState(() => isLoading = true);

    final result = await ApiService.sendSignupOtp(emailController.text.trim());

    if (!mounted) return;
    setState(() => isLoading = false);

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('OTP sent to your email'),
          backgroundColor: Color(0xFF10B981), // success green
        ),
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => EmailOtpScreen(
            email: emailController.text.trim(),
            username: usernameController.text.trim(),
            phone: phoneController.text.trim(),
            password: passController.text.trim(),
            fullName: nameController.text.trim(),
            department: departmentController.text.trim(),
            designation: designationController.text.trim(),
            floorNumber: floorController.text.trim(),
            cabinNumber: cabinController.text.trim(),
            profileImage: selectedImage,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: _T.errorRed,
        ),
      );
    }
  }

  final ImagePicker picker = ImagePicker();

  Future<void> pickImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) setState(() => selectedImage = File(image.path));
  }

  Future<void> pickImageFromCamera() async {
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) setState(() => selectedImage = File(image.path));
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: _T.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Profile Photo',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w700, color: _T.primary),
            ),
            const SizedBox(height: 2),
            const Text(
              'Choose how to upload your photo.',
              style: TextStyle(fontSize: 13, color: _T.secondaryTxt),
            ),
            const SizedBox(height: 20),
            _pickerTile(Icons.camera_alt_rounded, 'Take a Photo', () {
              Navigator.pop(context);
              pickImageFromCamera();
            }),
            const SizedBox(height: 10),
            _pickerTile(Icons.photo_library_rounded, 'Choose from Gallery', () {
              Navigator.pop(context);
              pickImage();
            }),
          ],
        ),
      ),
    );
  }

  Widget _pickerTile(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _T.accentLighter,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _T.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: _T.accentLight,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: _T.accent, size: 20),
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w500, color: _T.primary),
            ),
          ],
        ),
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
          child: Column(
            children: [
              // ── Fixed back-button bar ────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 20, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: _T.primary, size: 22),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // ── Scrollable form ──────────────────────────────────────────
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 48),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Page heading
                          const Text(
                            'Create Account',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: _T.primary,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Join Rapid Desk — fill in your details below.',
                            style:
                                TextStyle(fontSize: 13, color: _T.secondaryTxt),
                          ),
                          const SizedBox(height: 16),

                          // Accent bar
                          Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: _T.accent,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),

                          const SizedBox(height: 28),

                          // ── Profile avatar ───────────────────────────────
                          Center(child: _buildAvatar()),

                          const SizedBox(height: 32),

                          // ────────────────────────────────────────────────
                          // SECTION: Account Information
                          // ────────────────────────────────────────────────
                          _sectionTitle('Account Information'),
                          const SizedBox(height: 14),

                          _fieldLabel('Username *'),
                          _saasInput(
                            usernameController,
                            'Unique username (e.g. john_doe)',
                            Icons.person_outline_rounded,
                          ),
                          _errorText('username'),

                          const SizedBox(height: 14),

                          _fieldLabel('Full Name'),
                          _saasInput(
                            nameController,
                            'Your legal full name',
                            Icons.badge_outlined,
                          ),
                          _errorText('name'),

                          _sectionDivider(),

                          // ────────────────────────────────────────────────
                          // SECTION: Contact Details
                          // ────────────────────────────────────────────────
                          _sectionTitle('Contact Details'),
                          const SizedBox(height: 14),

                          _fieldLabel('Mobile Number *'),
                          _saasInput(
                            phoneController,
                            '10-digit mobile number',
                            Icons.phone_android_outlined,
                            keyboardType: TextInputType.phone,
                          ),
                          _errorText('phone'),

                          const SizedBox(height: 14),

                          _fieldLabel('Email Address *'),
                          _saasInput(
                            emailController,
                            'Official email (OTP will be sent here)',
                            Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          _errorText('email'),

                          _sectionDivider(),

                          // ────────────────────────────────────────────────
                          // SECTION: Work Information
                          // ────────────────────────────────────────────────
                          _sectionTitle('Work Information'),
                          const SizedBox(height: 14),

                          _fieldLabel('Department *'),
                          _saasInput(
                            departmentController,
                            'Enter your department',
                            Icons.apartment_outlined,
                          ),
                          _errorText('department'),

                          const SizedBox(height: 14),

                          _fieldLabel('Designation'),
                          _saasInput(
                            designationController,
                            'e.g. Senior Manager',
                            Icons.work_outline_rounded,
                          ),

                          const SizedBox(height: 14),

                          // Floor + Cabin side by side
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _fieldLabel('Floor No.'),
                                    _saasInput(floorController, 'e.g. 2nd',
                                        Icons.layers_outlined),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _fieldLabel('Cabin No.'),
                                    _saasInput(cabinController, 'e.g. C-405',
                                        Icons.meeting_room_outlined),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          _sectionDivider(),

                          // ────────────────────────────────────────────────
                          // SECTION: Security
                          // ────────────────────────────────────────────────
                          _sectionTitle('Security'),
                          const SizedBox(height: 14),

                          _fieldLabel('Password *'),
                          _saasPasswordInput(
                            controller: passController,
                            hint: 'Min 8 chars, 1 uppercase, 1 number',
                            obscure: isPasswordHidden,
                            onToggle: () => setState(
                                () => isPasswordHidden = !isPasswordHidden),
                          ),
                          _errorText('password'),

                          const SizedBox(height: 14),

                          _fieldLabel('Confirm Password *'),
                          _saasPasswordInput(
                            controller: confirmPassController,
                            hint: 'Retype your password',
                            obscure: isConfirmHidden,
                            onToggle: () => setState(
                                () => isConfirmHidden = !isConfirmHidden),
                          ),
                          _errorText('confirmPass'),

                          const SizedBox(height: 32),

                          // ── Create Account button ────────────────────────
                          _CreateAccountButton(
                            loading: isLoading,
                            onPressed: handleSignup,
                          ),

                          const SizedBox(height: 20),

                          // ── Already have account ─────────────────────────
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Already have an account? ',
                                style: TextStyle(
                                    color: _T.secondaryTxt, fontSize: 13),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: const Text(
                                  'Login Now',
                                  style: TextStyle(
                                    color: _T.accent,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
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

  // ─────────────────────────────────────────────────────────────────────────
  // Widget helpers
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildAvatar() {
    return Stack(
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _T.accentLighter,
            border: Border.all(color: _T.border, width: 2),
          ),
          child: selectedImage != null
              ? ClipOval(
                  child: Image.file(
                    selectedImage!,
                    fit: BoxFit.cover,
                    width: 96,
                    height: 96,
                  ),
                )
              : const Icon(Icons.person_rounded, size: 48, color: _T.muted),
        ),
        Positioned(
          bottom: 2,
          right: 2,
          child: GestureDetector(
            onTap: _showImagePicker,
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: _T.accent,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.camera_alt_rounded,
                  size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _saasInput(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      style: const TextStyle(
          fontSize: 14, color: _T.primary, fontWeight: FontWeight.w500),
      decoration: _saasDecoration(
        hint: hint,
        prefixIcon: Icon(icon, color: _T.secondaryTxt, size: 20),
      ),
    );
  }

  Widget _saasPasswordInput({
    required TextEditingController controller,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(
          fontSize: 14, color: _T.primary, fontWeight: FontWeight.w500),
      decoration: _saasDecoration(
        hint: hint,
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

  Widget _fieldLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 1),
        child: Text(
          text,
          style: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600, color: _T.primary),
        ),
      );

  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            color: _T.accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: _T.secondaryTxt,
            letterSpacing: 1.4,
          ),
        ),
      ],
    );
  }

  /// Standard spacing + divider between form sections
  Widget _sectionDivider() => const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Divider(color: _T.border, height: 1, thickness: 1),
      );

  Widget _errorText(String key) {
    final msg = _errors[key];
    if (msg == null) return const SizedBox(height: 4);
    return Padding(
      padding: const EdgeInsets.only(top: 5, left: 2),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, size: 13, color: _T.errorRed),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              msg,
              style: const TextStyle(fontSize: 11.5, color: _T.errorRed),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _CreateAccountButton  —  mirrors _SignInButton from login_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
class _CreateAccountButton extends StatelessWidget {
  const _CreateAccountButton({
    required this.loading,
    required this.onPressed,
  });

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
          backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.disabled))
              return const Color(0xFF93C5FD);
            if (states.contains(WidgetState.pressed)) return _T.accentPress;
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
                    strokeWidth: 2.2, color: Colors.white),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Create Account',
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

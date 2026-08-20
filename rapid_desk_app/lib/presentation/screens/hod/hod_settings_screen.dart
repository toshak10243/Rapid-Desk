import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:rapid_desk_app/core/services/hod_service.dart';
import '../../../core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/login_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// CONSTANTS & ASSETS
// ─────────────────────────────────────────────────────────────────────────────
const String _profileBase = "http://10.20.51.188:5000/uploads/profile/";
const String _rapidLogo = "assets/images/rapid_logo.png";

class HODSettingsScreen extends StatefulWidget {
  const HODSettingsScreen({super.key});

  @override
  State<HODSettingsScreen> createState() => _HODSettingsScreenState();
}

class _HODSettingsScreenState extends State<HODSettingsScreen> {
  Map<String, dynamic>? profile;
  bool isLoading = true;
  bool isUpdating = false;
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchProfileData();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _fetchProfileData() async {
    try {
      final res = await HODService.getProfile();
      if (res['success'] == true) {
        setState(() {
          profile = res['data'];
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Profile Sync Error: $e");
    }
  }

  Future<void> _handlePasswordUpdate() async {
    if (_passwordController.text.length < 6) {
      _showAppSnack("Security alert: Password too short!", Colors.red);
      return;
    }
    setState(() => isUpdating = true);
    try {
      final res = await HODService.changePassword(_passwordController.text);
      if (res['success'] == true) {
        _showAppSnack("Credentials Updated! 🔐", const Color(0xFF10B981));
        _passwordController.clear();
      } else {
        _showAppSnack(res['message'] ?? "Update failed", Colors.red);
      }
    } catch (e) {
      _showAppSnack("Network error occurred", Colors.red);
    } finally {
      if (mounted) setState(() => isUpdating = false);
    }
  }

  void _handleSupportClick() async {
    final email = 'support@digiinksolutions.com';
    final subject = "HOD Support Request - ${profile?['full_name']}";
    final Uri gmailUrl = Uri.parse(
        "https://mail.google.com/mail/?view=cm&fs=1&to=$email&su=${Uri.encodeComponent(subject)}");

    if (await canLaunchUrl(gmailUrl)) {
      await launchUrl(gmailUrl, mode: LaunchMode.externalApplication);
    }
  }

  void _showAppSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg,
            style: GoogleFonts.spaceGrotesk(
                fontWeight: FontWeight.w700, color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF4F7FE);
    final textColor = isDark ? Colors.white : const Color(0xFF1E293B);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

    if (isLoading) {
      return Scaffold(
        backgroundColor: bgColor,
        body: const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryGold)),
      );
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: _buildSettingsAppBar(isDark, textColor, subColor),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
        child: Column(
          children: [
            _buildProfileHero(isDark, textColor, subColor),
            const SizedBox(height: 25),
            _buildSecurityPanel(isDark, textColor, subColor),
            const SizedBox(height: 25),
            _buildSystemInfoPanel(isDark, textColor, subColor),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildSettingsAppBar(
      bool isDark, Color textColor, Color subColor) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      iconTheme: IconThemeData(color: textColor),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Account Settings",
              style: GoogleFonts.inter(
                  fontWeight: FontWeight.w800, fontSize: 22, color: textColor)),
          Text("Dashboard / Settings / Profile",
              style: GoogleFonts.inter(
                  fontSize: 11, color: subColor, fontWeight: FontWeight.w600)),
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 20, top: 12, bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("USER ID",
                  style: TextStyle(
                      fontSize: 8,
                      color: subColor,
                      fontWeight: FontWeight.w800)),
              Text("${profile?['id']}",
                  style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.primaryGold,
                      fontWeight: FontWeight.w800)),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildProfileHero(bool isDark, Color textColor, Color subColor) {
    final String? imgName = profile?['profile_image'];
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.05)
                : const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              border: Border.all(color: AppTheme.primaryGold, width: 3),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(37),
              child: imgName != null && imgName.isNotEmpty
                  ? Image.network("$_profileBase$imgName",
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _initialsAvatar())
                  : _initialsAvatar(),
            ),
          ),
          const SizedBox(height: 20),
          Text(profile?['full_name'] ?? "—",
              style: GoogleFonts.inter(
                  fontSize: 22, fontWeight: FontWeight.w800, color: textColor)),
          Text("@${profile?['username']}",
              style: TextStyle(
                  color: subColor, fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 15),
          _verifiedBadge(profile?['role']),
          const SizedBox(height: 30),
          _sectionLabel("PERSONAL INFORMATION"),
          _infoTile(Icons.mail_outline, "Official Email", profile?['email'],
              isDark, textColor, subColor),
          _infoTile(Icons.phone_android_outlined, "Phone Number",
              profile?['phone'], isDark, textColor, subColor),
          _sectionLabel("WORK & DESIGNATION"),
          _infoTile(Icons.business_center_outlined, "Department",
              profile?['department'], isDark, textColor, subColor),
          _infoTile(Icons.shield_outlined, "Designation",
              profile?['designation'], isDark, textColor, subColor),
          _infoTile(
              Icons.map_outlined,
              "Work Station",
              "Floor ${profile?['floor_number']}, Cabin ${profile?['cabin_number']}",
              isDark,
              textColor,
              subColor),
        ],
      ),
    );
  }

  Widget _buildSecurityPanel(bool isDark, Color textColor, Color subColor) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
            color: isDark ? Colors.white10 : const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lock_outline_rounded,
                  color: AppTheme.primaryGold, size: 22),
              const SizedBox(width: 12),
              Text("Security Credentials",
                  style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: textColor)),
            ],
          ),
          const SizedBox(height: 25),
          Text("NEW PASSWORD",
              style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: subColor,
                  letterSpacing: 1)),
          const SizedBox(height: 8),
          TextField(
            controller: _passwordController,
            obscureText: true,
            style: TextStyle(color: textColor, fontSize: 14),
            decoration: InputDecoration(
              hintText: "6+ characters",
              hintStyle: TextStyle(color: subColor.withOpacity(0.5)),
              prefixIcon: Icon(Icons.key_rounded, size: 18, color: subColor),
              filled: true,
              fillColor: isDark ? Colors.black26 : const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: isUpdating ? null : _handlePasswordUpdate,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isDark ? AppTheme.primaryGold : const Color(0xFF1E293B),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(isUpdating ? "Processing..." : "Update Password",
                  style: TextStyle(
                      color: isDark ? Colors.black : Colors.white,
                      fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSystemInfoPanel(bool isDark, Color textColor, Color subColor) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel("HELP & SYSTEM INFO"),
          _supportTile(
              Icons.help_outline_rounded,
              "Help & Support",
              "Mail to Admin via Gmail",
              _handleSupportClick,
              isDark,
              textColor,
              subColor),
          _supportTile(
              Icons.info_outline_rounded,
              "About Rapid Desk",
              "System Workflow & Mobile App",
              _showAboutTerminal,
              isDark,
              textColor,
              subColor),
          _supportTile(
            Icons.logout_rounded,
            "Logout",
            "Securely sign out from your account",
            _handleLogout,
            isDark,
            textColor,
            subColor,
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _initialsAvatar() {
    return Container(
      color: AppTheme.primaryGold.withOpacity(0.15),
      child: Center(
        child: Text(profile?['full_name']?.substring(0, 1).toUpperCase() ?? "A",
            style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w800,
                color: AppTheme.primaryGold)),
      ),
    );
  }

  Widget _verifiedBadge(String? role) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_rounded,
              size: 12, color: Color(0xFF10B981)),
          const SizedBox(width: 6),
          Text("VERIFIED",
              style: const TextStyle(
                  color: Color(0xFF10B981),
                  fontSize: 10,
                  fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Text(text,
          style: GoogleFonts.inter(
              fontSize: 10,
              color: AppTheme.primaryGold,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2)),
    );
  }

  Widget _infoTile(IconData icon, String label, String? value, bool isDark,
      Color textColor, Color subColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: subColor, size: 18),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(),
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: subColor)),
              Text(value ?? "---",
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: textColor)),
            ],
          )
        ],
      ),
    );
  }

  Widget _supportTile(IconData icon, String title, String sub,
      VoidCallback onTap, bool isDark, Color textColor, Color subColor) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withOpacity(0.03)
                : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(15)),
        child: Row(
          children: [
            Icon(icon, color: Colors.orange, size: 20),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: textColor)),
                  Text(sub, style: TextStyle(fontSize: 11, color: subColor)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: subColor, size: 18),
          ],
        ),
      ),
    );
  }

  void _showAboutTerminal() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? const Color(0xFF1E293B)
        : const Color(0xFF1E293B); // Modal content standard colors

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white, // Light theme modal as per your JSX
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(30, 20, 30, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 30),
            Image.asset(_rapidLogo, height: 60),
            const SizedBox(height: 15),
            Text("Rapid Desk",
                style: TextStyle(
                    color: textColor,
                    fontSize: 22,
                    fontWeight: FontWeight.w800)),
            const Text("Version 1.0.0",
                style: TextStyle(
                    color: AppTheme.primaryGold,
                    fontSize: 12,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 20),
            const Text(
              "Rapid Desk is an enterprise support platform designed to streamline issue reporting, ticket management, and team collaboration across organizations.",
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Color(0xFF475569), fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 35),
            Text("CRAFTED WITH CARE BY",
                style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1)),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.clear();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  String _formatDate(dynamic dateStr) {
    if (dateStr == null) return "---";
    final dt = DateTime.parse(dateStr.toString());
    const months = [
      "",
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec"
    ];
    return "${dt.day} ${months[dt.month]} ${dt.year}";
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/services/api_service.dart';
import '../auth/login_screen.dart';
import 'profile_detail_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final Color _gold = const Color(0xFFD4AF37);
  String searchQuery = "";

  Map<String, dynamic>? userData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final data = await ApiService.getProfile();
    if (mounted) {
      setState(() {
        userData = data;
        isLoading = false;
      });
    }
  }

  String _get(String key, {String fallback = '—'}) {
    final val = userData?[key];
    if (val == null) return fallback;
    final s = val.toString().trim();
    return s.isEmpty ? fallback : s;
  }

  String? _getImageUrl() {
    final img = _get('profile_image', fallback: '');
    if (img == '—' || img.isEmpty || img == 'default_hod.jpg') return null;
    if (img.startsWith('http')) return img;
    return "http://10.20.51.188:5000/uploads/profile/$img";
  }

  Future<void> _sendMail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'support@digiinksolutions.com',
      queryParameters: {'subject': 'Support Request: Rapid Desk'},
    );
    await launchUrl(emailLaunchUri);
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0F0F12) : const Color(0xFFF8F9FB),
      appBar: _buildAppBar(isDark),
      body: Column(
        children: [
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator(color: _gold))
                : SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        _buildProfileCard(isDark),
                        const SizedBox(height: 8),
                        _buildSettingsGroup(isDark),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
          ),
          _buildBranding(isDark),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDark) {
    return AppBar(
      elevation: 0,
      backgroundColor: isDark ? const Color(0xFF0F0F12) : Colors.white,
      title: Container(
        height: 45,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C23) : const Color(0xFFF1F3F6),
          borderRadius: BorderRadius.circular(15),
        ),
        child: TextField(
          onChanged: (v) => setState(() => searchQuery = v),
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: "Search settings...",
            hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
            border: InputBorder.none,
            icon: Icon(Icons.search_rounded, color: _gold, size: 20),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(bool isDark) {
    final name = _get('full_name', fallback: 'User');
    final dept = _get('department', fallback: '');
    final desig = _get('designation', fallback: '');
    final imageUrl = _getImageUrl();

    return GestureDetector(
      onTap: () {
        if (userData == null) return;
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (c, a1, a2) =>
                ProfileDetailScreen(userData: userData!),
            transitionsBuilder: (c, anim, secondAnim, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 300),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C23) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.07)
                  : Colors.grey.withOpacity(0.1)),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 20,
                      offset: const Offset(0, 4))
                ],
        ),
        child: Row(
          children: [
            Stack(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [_gold.withOpacity(0.6), _gold.withOpacity(0.2)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: ClipOval(
                    child: imageUrl != null
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => Icon(
                                Icons.person_rounded,
                                color: _gold,
                                size: 32),
                          )
                        : Icon(Icons.person_rounded, color: _gold, size: 32),
                  ),
                ),
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.greenAccent.shade400,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color:
                              isDark ? const Color(0xFF1C1C23) : Colors.white,
                          width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87)),
                  const SizedBox(height: 2),
                  if (desig.isNotEmpty && desig != '—')
                    Text(desig,
                        style: TextStyle(
                            fontSize: 12,
                            color: _gold,
                            fontWeight: FontWeight.w600)),
                  if (dept.isNotEmpty && dept != '—')
                    Text(dept,
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text('View Profile',
                          style: TextStyle(
                              fontSize: 11,
                              color: _gold.withOpacity(0.8),
                              fontWeight: FontWeight.w600)),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded,
                          size: 13, color: _gold.withOpacity(0.8)),
                    ],
                  )
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: Colors.grey.withOpacity(0.5), size: 22),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordSheet(bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ChangePasswordSheet(isDark: isDark),
    );
  }

  Widget _buildSettingsGroup(bool isDark) {
    final tiles = [
      _TileData(Icons.help_center_rounded, "Help & Support", "Mail to Admin",
          null, _sendMail),
      _TileData(
          Icons.info_rounded,
          "About Rapid Desk",
          "Version 1.0.0 & Developer",
          null,
          () => _showAboutAppDetails(isDark)),
      _TileData(
        isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
        "App Theme",
        isDark ? "Dark Mode Enabled" : "Light Mode Enabled",
        null,
        () => _showThemeInfoDialog(isDark),
      ),
      _TileData(
        Icons.lock_reset_rounded,
        "Change Password",
        "Update your password",
        null,
        () => _showChangePasswordSheet(isDark),
      ),
      _TileData(Icons.logout_rounded, "Logout", "Sign out safely",
          Colors.redAccent, () => _showLogoutDialog(isDark)),
    ];

    final filtered = tiles
        .where((t) =>
            searchQuery.isEmpty ||
            t.title.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    if (filtered.isEmpty) return const SizedBox();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C23) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.07)
                : Colors.grey.withOpacity(0.1)),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 20,
                    offset: const Offset(0, 4))
              ],
      ),
      child: Column(
        children: List.generate(filtered.length, (i) {
          final t = filtered[i];
          final isLast = i == filtered.length - 1;
          return Column(
            children: [
              ListTile(
                onTap: t.onTap,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: (t.color ?? _gold).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(t.icon, color: t.color ?? _gold, size: 20),
                ),
                title: Text(t.title,
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: t.color ??
                            (isDark ? Colors.white : Colors.black87))),
                subtitle: Text(t.subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                trailing: Icon(Icons.arrow_forward_ios_rounded,
                    size: 13, color: Colors.grey.withOpacity(0.5)),
              ),
              if (!isLast)
                Divider(
                    height: 1,
                    indent: 76,
                    endIndent: 20,
                    color: isDark
                        ? Colors.white.withOpacity(0.06)
                        : Colors.grey.withOpacity(0.1)),
            ],
          );
        }),
      ),
    );
  }

  void _showThemeInfoDialog(bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1C1C23) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                size: 50, color: _gold),
            const SizedBox(height: 15),
            Text("Theme Controlled by System",
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black)),
            const SizedBox(height: 10),
            Text(
              "To change the app theme, please update your phone's display settings.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("OK",
                  style: TextStyle(color: _gold, fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }

  void _showAboutAppDetails(bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F0F12) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              Image.asset('assets/images/rapid_logo.png',
                  height: 80,
                  errorBuilder: (c, e, s) =>
                      Icon(Icons.diamond, size: 80, color: _gold)),
              const SizedBox(height: 20),
              Text("Rapid Desk",
                  style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black)),
              const Text("Version 1.0.0",
                  style: TextStyle(color: Colors.grey, letterSpacing: 1.2)),
              const Divider(height: 40),
              Text(
                "Rapid Desk is an enterprise support platform designed to streamline issue reporting, ticket management, and team collaboration across organizations.",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                    fontSize: 14,
                    height: 1.6,
                    color: isDark ? Colors.white70 : Colors.black87),
              ),
              const SizedBox(height: 40),
              const SizedBox(height: 20),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1C1C23) : Colors.white,
        title: const Text("Logout"),
        content: const Text("Do you want to sign out from Rapid Desk?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _logout();
            },
            child:
                const Text("Logout", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  Widget _buildBranding(bool isDark) {
    return InkWell(
      onTap: () async {
        final Uri url = Uri.parse("http://10.20.51.188:5000/");
        try {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        } catch (e) {
          debugPrint("Launch error: $e");
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════
// CHANGE PASSWORD SHEET — Separate StatefulWidget
// ══════════════════════════════════════════════════════════
class _ChangePasswordSheet extends StatefulWidget {
  final bool isDark;
  const _ChangePasswordSheet({required this.isDark});

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final Color _gold = const Color(0xFFD4AF37);
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  bool _showNew = false;
  bool _showConfirm = false;
  bool _isLoading = false;
  bool? _isMatch; // null=untouched, true=match, false=mismatch

  @override
  void dispose() {
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  void _onConfirmChanged(String val) {
    if (val.isEmpty) {
      setState(() => _isMatch = null);
      return;
    }
    setState(() => _isMatch = val == _newPassCtrl.text);
  }

  void _onNewChanged(String val) {
    if (_confirmPassCtrl.text.isNotEmpty) {
      setState(() => _isMatch = _confirmPassCtrl.text == val);
    }
  }

  Future<void> _submit() async {
    final np = _newPassCtrl.text.trim();
    final cp = _confirmPassCtrl.text.trim();
    if (np.isEmpty || cp.isEmpty) return;
    if (np != cp) {
      setState(() => _isMatch = false);
      return;
    }

    setState(() => _isLoading = true);
    final success = await ApiService.changePassword(np);
    if (!mounted) return;
    setState(() => _isLoading = false);

    Navigator.pop(context);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: widget.isDark ? const Color(0xFF1C1C23) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: success
                    ? Colors.green.withOpacity(0.12)
                    : Colors.red.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                success ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: success ? Colors.green : Colors.redAccent,
                size: 36,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              success ? "Password Updated" : "Update Failed",
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: widget.isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              success
                  ? "Your password has been changed successfully."
                  : "Something went wrong. Please try again.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: success ? Colors.green : Colors.redAccent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  "OK",
                  style: GoogleFonts.poppins(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;

    final matchColor = _isMatch == null
        ? Colors.transparent
        : (_isMatch! ? Colors.green : Colors.redAccent);
    final matchText = _isMatch == null
        ? ''
        : (_isMatch! ? 'Passwords match' : 'Passwords do not match');

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 36),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C23) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Title row
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _gold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.lock_reset_rounded, color: _gold, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  "Change Password",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // New Password
            _buildPassField(
              controller: _newPassCtrl,
              label: "New Password",
              show: _showNew,
              onToggle: () => setState(() => _showNew = !_showNew),
              onChanged: _onNewChanged,
              isDark: isDark,
            ),
            const SizedBox(height: 16),

            // Confirm Password
            _buildPassField(
              controller: _confirmPassCtrl,
              label: "Confirm Password",
              show: _showConfirm,
              onToggle: () => setState(() => _showConfirm = !_showConfirm),
              onChanged: _onConfirmChanged,
              isDark: isDark,
              borderColor: _isMatch == null ? null : matchColor,
            ),

            // Real-time match indicator
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _isMatch != null
                  ? Padding(
                      key: ValueKey(_isMatch),
                      padding: const EdgeInsets.only(top: 8, left: 4),
                      child: Row(
                        children: [
                          Icon(
                            _isMatch!
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            size: 14,
                            color: matchColor,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            matchText,
                            style: TextStyle(
                              fontSize: 12,
                              color: matchColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(key: ValueKey('empty'), height: 8),
            ),

            const SizedBox(height: 28),

            // Submit button — disabled until match
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: (_isMatch == true && !_isLoading) ? _submit : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _gold,
                  disabledBackgroundColor: _gold.withOpacity(0.35),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5),
                      )
                    : Text(
                        "UPDATE PASSWORD",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          letterSpacing: 0.5,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPassField({
    required TextEditingController controller,
    required String label,
    required bool show,
    required VoidCallback onToggle,
    required ValueChanged<String> onChanged,
    required bool isDark,
    Color? borderColor,
  }) {
    final defaultBorder =
        isDark ? Colors.white.withOpacity(0.12) : Colors.grey.withOpacity(0.25);

    return TextField(
      controller: controller,
      obscureText: !show,
      onChanged: onChanged,
      style: TextStyle(
        color: isDark ? Colors.white : Colors.black87,
        fontSize: 15,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        prefixIcon: Icon(Icons.lock_outline_rounded, color: _gold, size: 20),
        suffixIcon: IconButton(
          icon: Icon(
            show ? Icons.visibility_off_rounded : Icons.visibility_rounded,
            color: Colors.grey,
            size: 20,
          ),
          onPressed: onToggle,
        ),
        filled: true,
        fillColor: isDark
            ? Colors.white.withOpacity(0.04)
            : Colors.grey.withOpacity(0.05),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              BorderSide(color: borderColor ?? defaultBorder, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor ?? _gold, width: 1.8),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}

// ══════════════ HELPER MODEL ══════════════
class _TileData {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color? color;
  final VoidCallback onTap;
  const _TileData(this.icon, this.title, this.subtitle, this.color, this.onTap);
}

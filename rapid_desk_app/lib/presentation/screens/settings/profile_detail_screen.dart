import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/services/api_service.dart';

class ProfileDetailScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const ProfileDetailScreen({super.key, required this.userData});

  @override
  State<ProfileDetailScreen> createState() => _ProfileDetailScreenState();
}

class _ProfileDetailScreenState extends State<ProfileDetailScreen>
    with SingleTickerProviderStateMixin {
  final Color _gold = const Color(0xFFD4AF37);
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  String _get(String key, {String fallback = '—'}) {
    final val = widget.userData[key];
    if (val == null) return fallback;
    final s = val.toString().trim();
    return s.isEmpty ? fallback : s;
  }

  //  Profile image URL build karo — agar field hai toh show karo
  String? _getImageUrl() {
    final img = _get('profile_image', fallback: '');
    if (img == '—' || img.isEmpty || img == 'default_hod.jpg') return null;
    // Agar already full URL hai
    if (img.startsWith('http')) return img;
    // Agar relative path hai toh base URL se jodo (apna baseUrl yahan lagao)
    return "http://10.20.51.188:5000/uploads/profile/$img";
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final imageUrl = _getImageUrl();

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0F0F12) : const Color(0xFFF8F9FB),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ══════════════ SLIVER APP BAR (HERO IMAGE) ══════════════
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: isDark ? const Color(0xFF0F0F12) : Colors.white,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.35),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white, size: 18),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  //  PROFILE IMAGE or GRADIENT FALLBACK
                  imageUrl != null
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) =>
                              _buildGradientAvatar(isDark),
                        )
                      : _buildGradientAvatar(isDark),

                  // Bottom fade overlay
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            isDark
                                ? const Color(0xFF0F0F12)
                                : const Color(0xFFF8F9FB),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ══════════════ CONTENT ══════════════
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name + ID
                      Center(
                        child: Column(
                          children: [
                            Text(
                              _get('full_name'),
                              style: GoogleFonts.poppins(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 4),
                              decoration: BoxDecoration(
                                color: _gold.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: _gold.withOpacity(0.4), width: 1),
                              ),
                              child: Text(
                                'RD-${_get('id')}',
                                style: TextStyle(
                                  color: _gold,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // ══ SECTION: Personal Info ══
                      _sectionLabel('Personal Information', isDark),
                      const SizedBox(height: 12),
                      _infoCard(isDark, [
                        _infoRow(Icons.email_rounded, 'Email', _get('email'),
                            isDark),
                        _divider(isDark),
                        _infoRow(Icons.phone_rounded, 'Phone', _get('phone'),
                            isDark),
                      ]),

                      const SizedBox(height: 24),

                      // ══ SECTION: Work Info ══
                      _sectionLabel('Work Details', isDark),
                      const SizedBox(height: 12),
                      _infoCard(isDark, [
                        _infoRow(Icons.business_rounded, 'Department',
                            _get('department'), isDark),
                        _divider(isDark),
                        _infoRow(Icons.badge_rounded, 'Designation',
                            _get('designation'), isDark),
                      ]),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Gradient avatar when no image ──
  Widget _buildGradientAvatar(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _gold.withOpacity(0.6),
            isDark ? const Color(0xFF1C1C23) : const Color(0xFF2A2A35),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.person_rounded,
          size: 90,
          color: Colors.white.withOpacity(0.35),
        ),
      ),
    );
  }

  Widget _sectionLabel(String label, bool isDark) => Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: _gold,
          letterSpacing: 1.4,
        ),
      );

  Widget _infoCard(bool isDark, List<Widget> children) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C23) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.06)
                  : Colors.grey.withOpacity(0.1)),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  )
                ],
        ),
        child: Column(children: children),
      );

  Widget _infoRow(IconData icon, String label, String value, bool isDark) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _gold.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: _gold, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 2),
                  Text(value,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      )),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _divider(bool isDark) => Divider(
        height: 1,
        indent: 76,
        endIndent: 20,
        color: isDark
            ? Colors.white.withOpacity(0.06)
            : Colors.grey.withOpacity(0.12),
      );
}

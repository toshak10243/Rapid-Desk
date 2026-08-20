import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/login_screen.dart';

// ✅ AAPKA SERVICE IMPORT
import 'package:rapid_desk_app/core/services/admin_service.dart';

class AdminTicketSearchScreen extends StatefulWidget {
  const AdminTicketSearchScreen({super.key});

  @override
  State<AdminTicketSearchScreen> createState() =>
      _AdminTicketSearchScreenState();
}

class _AdminTicketSearchScreenState extends State<AdminTicketSearchScreen> {
  // ─── CONFIGURATION ───
  final String mediaBase = "http://10.20.51.188:5000/uploads/tickets/";

  // ─── COLOR CONSTANTS ───
  static const Color primaryDark = Color(0xFF1B2559);
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color cardWhite = Colors.white;
  static const Color textPrimary = Color(0xFF1A1F36);
  static const Color textSecondary = Color(0xFF5A6B7C);
  static const Color borderLight = Color(0xFFE9EDF7);
  static const Color highlightBg = Color(0xFFF0F4FF);

  // ─── STATES ───
  final TextEditingController _searchCtrl = TextEditingController();
  List<dynamic> _tickets = [];
  Map<String, dynamic>? _selectedTicket;
  bool _isLoading = false;
  bool _isDetailsLoading = false;
  bool _isFilterApplied = false;

  String _status = '';
  String _rating = '';

  @override
  void initState() {
    super.initState();
    _handleSearch();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSearch() async {
    setState(() => _isLoading = true);

    try {
      final res = await AdminService.searchTickets(
        searchTerm: _searchCtrl.text,
        status: _status,
        rating: _rating,
      );

      if (res['success']) {
        setState(() {
          _tickets = res['data'];
          _isFilterApplied = _status.isNotEmpty || _rating.isNotEmpty;
        });
      }
    } catch (e) {
      debugPrint("Search Error: $e");
      _showErrorSnackBar("Failed to search tickets: ${e.toString()}");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleTicketSelect(dynamic ticket) async {
    setState(() {
      _isDetailsLoading = true;
      _selectedTicket = null;
    });

    try {
      final res = await AdminService.getTicketDetails(ticket['id']);
      if (res['success']) {
        setState(() => _selectedTicket = res['data']);
      } else {
        _showErrorSnackBar("Failed to load ticket details");
      }
    } catch (e) {
      debugPrint("Details Error: $e");
      _showErrorSnackBar("Error loading details: ${e.toString()}");
    } finally {
      setState(() => _isDetailsLoading = false);
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _status = '';
      _rating = '';
      _searchCtrl.clear();
      _isFilterApplied = false;
    });
    _handleSearch();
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

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: backgroundLight,
      appBar: isMobile
          ? AppBar(
              title: Text(
                "Ticket Audit",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
              backgroundColor: primaryDark,
              foregroundColor: Colors.white,
              elevation: 0,
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout_rounded),
                  onPressed: _handleLogout,
                ),
              ],
            )
          : null,
      body: Row(
        children: [
          // Sidebar - Desktop/Web only
          if (!isMobile)
            Container(
              width: 80,
              color: primaryDark,
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  const Icon(Icons.auto_fix_high_rounded,
                      color: primaryGold, size: 30),
                  const Spacer(),
                  _sideIcon(Icons.search, true),
                  _sideIcon(Icons.analytics_outlined, false),
                  GestureDetector(
                    onTap: _handleLogout,
                    child: _sideIcon(Icons.logout_rounded, false),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),

          // Main Content
          Expanded(
            child: Column(
              children: [
                if (!isMobile) _buildDesktopHeader(),

                // Top Search & Filter Bar
                _buildSearchFilterSection(isMobile),

                // Content Area (List + Detail)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child:
                        isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Filter Tickets",
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDialogFilterChip(
                "Status",
                ["Pending", "Work in Progress", "Resolved"],
                _status,
                (v) => setState(() => _status = v!)),
            const SizedBox(height: 16),
            _buildDialogFilterChip("Rating", ["4-5 Stars", "1-3 Stars"],
                _rating, (v) => setState(() => _rating = v!)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _clearFilters,
            child:
                const Text("Clear All", style: TextStyle(color: primaryDark)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _handleSearch();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGold,
              foregroundColor: primaryDark,
            ),
            child: const Text("Apply Filters"),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogFilterChip(String label, List<String> options,
      String current, Function(String?) onType) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 14, color: textPrimary)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: options.map((option) {
            return FilterChip(
              label: Text(option,
                  style: TextStyle(
                      color: current == option ? primaryDark : textSecondary)),
              selected: current == option,
              onSelected: (selected) => onType(selected ? option : null),
              backgroundColor: backgroundLight,
              selectedColor: primaryGold.withOpacity(0.2),
              checkmarkColor: primaryGold,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 2, child: _buildTicketList()),
        const SizedBox(width: 16),
        Expanded(flex: 3, child: _buildAuditPanel()),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        if (_selectedTicket != null || _isDetailsLoading)
          Expanded(
            flex: 2,
            child: _buildAuditPanel(),
          )
        else
          const SizedBox.shrink(),
        if (_selectedTicket != null && !_isDetailsLoading)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ElevatedButton.icon(
              onPressed: () => setState(() => _selectedTicket = null),
              icon: const Icon(Icons.arrow_back, size: 16),
              label: const Text("Back to List"),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryDark,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        if (_selectedTicket == null && !_isDetailsLoading)
          Expanded(
            flex: 3,
            child: _buildTicketList(),
          ),
      ],
    );
  }

  Widget _buildDesktopHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "ADMINISTRATIVE HUB",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w800,
                  color: textSecondary,
                ),
              ),
              Text(
                "Ticket Search Terminal",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: primaryDark,
                ),
              ),
            ],
          ),
          _buildStatusTag(),
        ],
      ),
    );
  }

  Widget _buildSearchFilterSection(bool isMobile) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: "Search by ticket code, description, or user...",
                    hintStyle: TextStyle(color: textSecondary.withOpacity(0.6)),
                    prefixIcon: const Icon(Icons.search, color: primaryGold),
                    filled: true,
                    fillColor: backgroundLight,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                  ),
                  onSubmitted: (_) => _handleSearch(),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _isLoading ? null : _handleSearch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryDark,
                  padding:
                      const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.search, color: Colors.white),
              ),
              if (!isMobile &&
                  (_isFilterApplied ||
                      _status.isNotEmpty ||
                      _rating.isNotEmpty))
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: IconButton(
                    icon: const Icon(Icons.clear, color: Colors.grey),
                    onPressed: _clearFilters,
                    tooltip: "Clear filters",
                  ),
                ),
            ],
          ),
          if (!isMobile) ...[
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _filterChip(
                      "Status",
                      ["Pending", "Work in Progress", "Resolved"],
                      _status, (v) {
                    setState(() => _status = v!);
                    _handleSearch();
                  }),
                  const SizedBox(width: 8),
                  _filterChip("Rating", ["4-5 Stars", "1-3 Stars"], _rating,
                      (v) {
                    setState(() => _rating = v!);
                    _handleSearch();
                  }),
                  if (_isFilterApplied)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: TextButton.icon(
                        onPressed: _clearFilters,
                        icon: const Icon(Icons.clear, size: 16),
                        label: const Text("Clear All",
                            style: TextStyle(fontSize: 12)),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.grey.shade700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTicketList() {
    if (_tickets.isEmpty && !_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined,
                size: 64, color: textSecondary.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text(
              "No records found",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Try adjusting your search or filters",
              style: TextStyle(
                  fontSize: 12, color: textSecondary.withOpacity(0.7)),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _tickets.length,
      padding: const EdgeInsets.only(bottom: 20),
      itemBuilder: (context, index) {
        final t = _tickets[index];
        bool isSelected = _selectedTicket?['id'] == t['id'];

        return GestureDetector(
          onTap: () => _handleTicketSelect(t),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? highlightBg : cardWhite,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: isSelected ? primaryGold : borderLight,
                width: isSelected ? 1.5 : 0.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 5,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      t['ticket_code'] ?? 'N/A',
                      style: GoogleFonts.jetBrainsMono(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: primaryDark,
                      ),
                    ),
                    _statusBadge(t['status'] ?? 'Pending'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  t['description'] ?? "No description",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: textSecondary,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.person_outline, size: 12, color: textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      t['user_name'] ?? "Unknown",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: primaryDark,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.access_time, size: 10, color: textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('dd MMM yyyy').format(
                        DateTime.tryParse(t['created_at'] ?? '') ??
                            DateTime.now(),
                      ),
                      style: TextStyle(fontSize: 10, color: textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAuditPanel() {
    if (_isDetailsLoading) {
      return Container(
        decoration: BoxDecoration(
          color: cardWhite,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: primaryGold),
              SizedBox(height: 16),
              Text("Loading ticket details..."),
            ],
          ),
        ),
      );
    }

    if (_selectedTicket == null) {
      return Container(
        decoration: BoxDecoration(
          color: cardWhite,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.assignment_outlined,
                  size: 64, color: textSecondary.withOpacity(0.3)),
              const SizedBox(height: 16),
              Text(
                "Select a ticket to view audit details",
                style: TextStyle(
                  fontSize: 14,
                  color: textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final t = _selectedTicket!;
    return Container(
      decoration: BoxDecoration(
        color: cardWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    t['ticket_code'] ?? 'N/A',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: primaryDark,
                    ),
                  ),
                ),
                if (MediaQuery.of(context).size.width < 800)
                  IconButton(
                    onPressed: () => setState(() => _selectedTicket = null),
                    icon: const Icon(Icons.close, color: textSecondary),
                  ),
              ],
            ),
            const Divider(height: 30, color: borderLight),
            _auditHeader("REQUESTOR INFORMATION"),
            _auditRow("Name", t['user_name'] ?? "Not provided"),
            _auditRow("Department", t['user_department'] ?? "Not specified"),
            _auditRow(
                "Created",
                DateFormat('dd MMM yyyy, hh:mm a').format(
                  DateTime.tryParse(t['created_at'] ?? '') ?? DateTime.now(),
                )),
            const SizedBox(height: 20),
            _auditHeader("INCIDENT DETAILS"),
            _auditRow("Category", t['category_name'] ?? "Uncategorized"),
            _auditRow(
                "Description", t['description'] ?? "No description provided",
                isLong: true),
            _auditRow("Status", t['status'] ?? "Pending"),
            if (t['image'] != null && t['image'].toString().isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderLight),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    "$mediaBase${t['image']}",
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 200,
                      color: backgroundLight,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.broken_image,
                              size: 48, color: textSecondary),
                          const SizedBox(height: 8),
                          Text("Image failed to load",
                              style: TextStyle(color: textSecondary)),
                        ],
                      ),
                    ),
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 200,
                        color: backgroundLight,
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    },
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            _auditHeader("MANAGEMENT LOG"),
            _auditRow("Concern Person", t['hod_name'] ?? "Pending assignment"),
            _auditRow("Worker", t['worker_name'] ?? "Not assigned"),
            _auditRow("Remarks", t['remarks'] ?? "No remarks recorded",
                isLong: true),
            if (t['resolved_at'] != null && t['status'] == 'Resolved') ...[
              const SizedBox(height: 20),
              _auditHeader("RESOLUTION"),
              _auditRow(
                  "Resolved On",
                  DateFormat('dd MMM yyyy, hh:mm a').format(
                    DateTime.tryParse(t['resolved_at'] ?? '') ?? DateTime.now(),
                  )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _auditHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          color: primaryGold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _auditRow(String label, String? value, {bool isLong = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: textSecondary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value ?? "—",
            style: GoogleFonts.plusJakartaSans(
              fontSize: isLong ? 13 : 14,
              fontWeight: isLong ? FontWeight.w500 : FontWeight.w600,
              color: primaryDark,
              height: isLong ? 1.4 : 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color bgColor;
    Color textColor;

    switch (status.toLowerCase()) {
      case 'resolved':
        bgColor = Colors.green.withOpacity(0.1);
        textColor = Colors.green.shade700;
        break;
      case 'work in progress':
        bgColor = Colors.blue.withOpacity(0.1);
        textColor = Colors.blue.shade700;
        break;
      default:
        bgColor = Colors.orange.withOpacity(0.1);
        textColor = Colors.orange.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _filterChip(String label, List<String> options, String current,
      Function(String?) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: backgroundLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderLight),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: current.isEmpty ? null : current,
          hint: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: primaryDark,
            ),
          ),
          items: options
              .map((e) => DropdownMenuItem(
                    value: e,
                    child: Text(
                      e,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ))
              .toList(),
          onChanged: onChanged,
          dropdownColor: cardWhite,
          icon: Icon(Icons.arrow_drop_down, color: primaryGold),
        ),
      ),
    );
  }

  Widget _sideIcon(IconData icon, bool active) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Icon(
        icon,
        color: active ? primaryGold : Colors.white38,
        size: 24,
      ),
    );
  }

  Widget _buildStatusTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            "SECURE NODE ACTIVE",
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: primaryDark,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

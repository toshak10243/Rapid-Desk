import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:rapid_desk_app/core/services/hod_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/ticket_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// CONSTANTS
// ─────────────────────────────────────────────────────────────────────────────
const String _mediaBase = "http://10.20.51.188:5000/uploads/tickets/";
const String _profileBase = "http://10.20.51.188:5000/uploads/profile/";

// ─────────────────────────────────────────────────────────────────────────────
// MAIN SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class HODTicketsScreen extends StatefulWidget {
  const HODTicketsScreen({super.key});

  @override
  State<HODTicketsScreen> createState() => _HODTicketsScreenState();
}

class _HODTicketsScreenState extends State<HODTicketsScreen> {
  List<TicketModel> allTickets = [];
  List<TicketModel> filteredTickets = [];
  List<dynamic> workers = [];
  bool isLoading = true;
  String activeTab = "All";
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _tabs = [
    "All",
    "Pending",
    "In Queue",
    "Work in Progress",
    "Next Week",
    "Next Month",
    "Next Quarter",
    "Resolved",
    "Rejected",
    "Hold",
  ];

  @override
  void initState() {
    super.initState();
    fetchInitialData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> fetchInitialData() async {
    if (!mounted) return;
    setState(() => isLoading = true);
    try {
      final tRes = await HODService.getAllTickets();
      final wRes = await HODService.getWorkersList();
      if (tRes['success'] == true) {
        final List data = tRes['data'];
        allTickets = data.map((j) => TicketModel.fromJson(j)).toList();
      }
      if (wRes['success'] == true) {
        workers = wRes['data'];
      }
      applyFilters();
    } catch (e) {
      debugPrint("Fetch Error: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void applyFilters() {
    setState(() {
      filteredTickets = allTickets.where((t) {
        final matchesTab = activeTab == "All" ||
            t.status.toLowerCase() == activeTab.toLowerCase();
        final q = _searchController.text.toLowerCase();
        final matchesSearch = q.isEmpty ||
            t.id.toString().contains(q) ||
            t.empName.toLowerCase().contains(q) ||
            (t.subcategoryName?.toLowerCase().contains(q) ?? false);
        return matchesTab && matchesSearch;
      }).toList();
    });
  }

  // ───────── BUILD ─────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final surface = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1E293B);
    final subColor = isDark ? const Color(0xFF94A3B8) : const Color(0xFF94A3B8);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Incident Operations",
              style: GoogleFonts.spaceGrotesk(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: textColor,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              "Departmental monitoring & dispatch",
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 11, color: subColor, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          // Ticket count pill
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withOpacity(0.06)
                  : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("LOAD",
                    style: GoogleFonts.spaceGrotesk(
                        fontSize: 9,
                        color: subColor,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1)),
                Text(
                  "${allTickets.length}",
                  style: GoogleFonts.spaceGrotesk(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.primaryGold),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.sync_rounded, color: AppTheme.primaryGold),
            onPressed: fetchInitialData,
            tooltip: "Sync",
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterTabs(isDark, surface),
          _buildSearchBar(isDark, surface, subColor),
          Expanded(
            child: isLoading
                ? Center(
                    child: CircularProgressIndicator(
                        color: AppTheme.primaryGold, strokeWidth: 2))
                : RefreshIndicator(
                    onRefresh: fetchInitialData,
                    color: AppTheme.primaryGold,
                    child: _buildTicketList(isDark, textColor, subColor),
                  ),
          ),
        ],
      ),
    );
  }

  // ───────── FILTER TABS ───────────────────────────────────────────────────
  Widget _buildFilterTabs(bool isDark, Color surface) {
    return Container(
      height: 52,
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color:
            isDark ? Colors.white.withOpacity(0.06) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _tabs.length,
        itemBuilder: (context, i) {
          final tab = _tabs[i];
          final selected = activeTab == tab;
          return GestureDetector(
            onTap: () {
              setState(() => activeTab = tab);
              applyFilters();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? AppTheme.primaryGold : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                tab,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  color: selected
                      ? Colors.black
                      : (isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF64748B)),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ───────── SEARCH BAR ────────────────────────────────────────────────────
  Widget _buildSearchBar(bool isDark, Color surface, Color subColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => applyFilters(),
        style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF1E293B),
            fontSize: 14),
        decoration: InputDecoration(
          hintText: "Search ID or Employee...",
          hintStyle: TextStyle(color: subColor, fontSize: 14),
          prefixIcon: Icon(Icons.search_rounded, color: subColor, size: 20),
          filled: true,
          fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
                color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
                color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: AppTheme.primaryGold, width: 1.5),
          ),
        ),
      ),
    );
  }

  // ───────── TICKET LIST ───────────────────────────────────────────────────
  Widget _buildTicketList(bool isDark, Color textColor, Color subColor) {
    if (filteredTickets.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined,
                size: 64,
                color: isDark ? Colors.white12 : const Color(0xFFCBD5E1)),
            const SizedBox(height: 12),
            Text("No operational logs found",
                style: GoogleFonts.spaceGrotesk(color: subColor, fontSize: 15)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: filteredTickets.length,
      itemBuilder: (ctx, i) => _TicketCard(
        ticket: filteredTickets[i],
        isDark: isDark,
        textColor: textColor,
        subColor: subColor,
        onTap: () => _showDetailSheet(filteredTickets[i]),
      ),
    );
  }

  // ───────── DETAIL SHEET ─────────────────────────────────────────────────
  void _showDetailSheet(TicketModel ticket) {
    int? selectedWorkerId;
    try {
      if (ticket.workerName != null) {
        final w = workers.firstWhere((w) => w['name'] == ticket.workerName,
            orElse: () => null);
        selectedWorkerId = w?['id'];
      }
    } catch (_) {}

    String currentStatus = ticket.status;
    final remarksCtrl = TextEditingController(text: ticket.remarks ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final sheetBg =
              isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);
          final cardBg = isDark ? const Color(0xFF0F172A) : Colors.white;
          final textColor = isDark ? Colors.white : const Color(0xFF1E293B);
          final subColor = const Color(0xFF94A3B8);
          final isLocked =
              ticket.status == "Resolved" || ticket.status == "Rejected";

          return DraggableScrollableSheet(
            initialChildSize: 0.92,
            maxChildSize: 0.97,
            minChildSize: 0.5,
            builder: (_, scrollCtrl) => Container(
              decoration: BoxDecoration(
                color: sheetBg,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                children: [
                  // Handle bar
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 4),
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                          color:
                              isDark ? Colors.white24 : const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(2)),
                    ),
                  ),

                  // Header
                  Container(
                    padding: const EdgeInsets.fromLTRB(24, 14, 16, 16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      border: Border(
                          bottom: BorderSide(
                              color: isDark
                                  ? Colors.white10
                                  : const Color(0xFFE2E8F0))),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("INCIDENT REFERENCE",
                                  style: GoogleFonts.spaceGrotesk(
                                      fontSize: 10,
                                      color: AppTheme.primaryGold,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.2)),
                              const SizedBox(height: 4),
                              Text(ticket.ticketCode ?? "REF #${ticket.id}",
                                  style: GoogleFonts.spaceGrotesk(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                      color: textColor)),
                            ],
                          ),
                        ),
                        _buildStatusBadge(ticket.status),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => Navigator.pop(ctx),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white10
                                  : const Color(0xFFF1F5F9),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.close,
                                size: 18,
                                color: isDark
                                    ? Colors.white70
                                    : const Color(0xFF64748B)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Body
                  Expanded(
                    child: ListView(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.all(20),
                      children: [
                        // ── SECTION 1: Requestor Profile ──────────────
                        _SheetSection(
                          title: "Requestor Profile",
                          isDark: isDark,
                          cardBg: cardBg,
                          child: _buildProfileSection(
                              ticket, isDark, textColor, subColor),
                        ),

                        // ── SECTION 2: Problem Details ─────────────────
                        _SheetSection(
                          title: "Problem Classification",
                          isDark: isDark,
                          cardBg: cardBg,
                          child: _buildProblemDetails(
                              ticket, isDark, textColor, subColor),
                        ),

                        // ── SECTION 3: Evidence Media ──────────────────
                        _SheetSection(
                          title: "Evidence Assets",
                          isDark: isDark,
                          cardBg: cardBg,
                          child: _buildMediaSection(ticket, isDark, subColor),
                        ),

                        // ── SECTION 4: Operations Panel ────────────────
                        _SheetSection(
                          title: "Terminal Operations",
                          isDark: isDark,
                          cardBg: cardBg,
                          child: _buildOperationsPanel(
                            ticket: ticket,
                            isDark: isDark,
                            textColor: textColor,
                            subColor: subColor,
                            cardBg: cardBg,
                            isLocked: isLocked,
                            currentStatus: currentStatus,
                            selectedWorkerId: selectedWorkerId,
                            remarksCtrl: remarksCtrl,
                            setModal: setModal,
                            onStatusChanged: (v) =>
                                setModal(() => currentStatus = v),
                            onWorkerChanged: (v) =>
                                setModal(() => selectedWorkerId = v),
                            onSave: () async {
                              final res = await HODService.updateTicketStatus(
                                ticketId: ticket.id,
                                workerId: selectedWorkerId,
                                status: currentStatus,
                                remarks: remarksCtrl.text,
                              );
                              if (res['success'] == true && ctx.mounted) {
                                Navigator.pop(ctx);
                                fetchInitialData();
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(SnackBar(
                                  content: Row(children: [
                                    const Icon(Icons.check_circle,
                                        color: Colors.white),
                                    const SizedBox(width: 10),
                                    Text("Terminal Sync Successful! 🚀",
                                        style: GoogleFonts.spaceGrotesk(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700)),
                                  ]),
                                  backgroundColor: const Color(0xFF10B981),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                ));
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Profile Section ─────────────────────────────────────────────────────
  Widget _buildProfileSection(
      TicketModel t, bool isDark, Color textColor, Color subColor) {
    return Row(
      children: [
        // Avatar
        Container(
          width: 60,
          height: 60,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: isDark ? Colors.white10 : const Color(0xFFF1F5F9),
                width: 2),
          ),
          child: t.empImage != null && t.empImage!.isNotEmpty
              ? Image.network(
                  "$_profileBase${t.empImage}",
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _avatarFallback(t.empName),
                )
              : _avatarFallback(t.empName),
        ),
        const SizedBox(width: 14),
        // Name & phone
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.empName,
                  style: GoogleFonts.spaceGrotesk(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: textColor)),
              const SizedBox(height: 3),
              Text(t.empPhone ?? "No phone",
                  style:
                      GoogleFonts.spaceGrotesk(fontSize: 13, color: subColor)),
            ],
          ),
        ),
        // Action buttons
        Row(
          children: [
            _iconActionBtn(
              icon: Icons.phone_rounded,
              bg: const Color(0xFFECFDF5),
              color: const Color(0xFF10B981),
              onTap: () {
                if (t.empPhone != null) {
                  launchUrl(Uri.parse("tel:${t.empPhone}"));
                }
              },
            ),
            const SizedBox(width: 8),
            _iconActionBtn(
              icon: Icons.chat_rounded,
              bg: const Color(0xFFE6FFFA),
              color: const Color(0xFF25D366),
              onTap: () {
                if (t.empPhone != null) {
                  launchUrl(Uri.parse("https://wa.me/${t.empPhone}"),
                      mode: LaunchMode.externalApplication);
                }
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _avatarFallback(String name) {
    return Container(
      color: AppTheme.primaryGold,
      child: Center(
        child: Text(
          name.isNotEmpty ? name[0].toUpperCase() : "?",
          style: const TextStyle(
              color: Colors.black, fontWeight: FontWeight.w900, fontSize: 24),
        ),
      ),
    );
  }

  Widget _iconActionBtn(
      {required IconData icon,
      required Color bg,
      required Color color,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }

  // ── Problem Details ─────────────────────────────────────────────────────
  Widget _buildProblemDetails(
      TicketModel t, bool isDark, Color textColor, Color subColor) {
    // Check if location is verified via QR
    bool isVerified = t.scannedLocation != null &&
        t.scannedLocation != "" &&
        t.scannedLocation != "Direct Entry";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DataRow(
            label: "Category",
            value: t.categoryName ?? "—",
            icon: Icons.layers_outlined,
            isDark: isDark),
        _DataRow(
            label: "Sub-Category",
            value: t.subcategoryName ?? "—",
            icon: Icons.label_outline_rounded,
            isDark: isDark),
        _DataRow(
            label: "Sub-Cat Info",
            value: t.subcategoryInfo ?? "No technical metadata provided.",
            icon: Icons.info_outline_rounded,
            italic: t.subcategoryInfo == null,
            isDark: isDark),
        _DataRow(
            label: "Description",
            value: t.description,
            icon: Icons.description_outlined,
            isBlock: true,
            isDark: isDark),

        const SizedBox(height: 12),

        //  RED VERIFIED BADGE (High Visibility)
        if (isVerified) ...[
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.qr_code_scanner_rounded,
                    size: 20, color: Colors.redAccent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "QR VERIFIED LOCATION",
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.redAccent.withOpacity(0.7),
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        t.scannedLocation!.toUpperCase(),
                        style: GoogleFonts.spaceGrotesk(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],

        // Standard Manual Location Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withOpacity(0.05)
                : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.location_on_outlined,
                  size: 16,
                  color: isDark
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF64748B)),
              const SizedBox(width: 8),
              Text(
                "Floor ${t.floorNumber ?? "—"} — Cabin ${t.cabinNumber ?? "—"}",
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 13,
                    color: isDark
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF64748B),
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Media Section ───────────────────────────────────────────────────────
  Widget _buildMediaSection(TicketModel t, bool isDark, Color subColor) {
    final hasImage = t.image != null && t.image!.isNotEmpty;
    final hasVideo = t.video != null && t.video!.isNotEmpty;
    final hasAudio = t.audio != null && t.audio!.isNotEmpty;
    final bool hasAny = hasImage || hasVideo || hasAudio;

    if (!hasAny) {
      return Text(
        "No Attachments",
        style: GoogleFonts.spaceGrotesk(
            color: subColor, fontSize: 13, fontStyle: FontStyle.italic),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        if (hasImage)
          _MediaPill(
            label: "Image",
            icon: Icons.image_outlined,
            color: const Color(0xFFF59E0B),
            url: "$_mediaBase${t.image}",
          ),
        if (hasVideo)
          _MediaPill(
            label: "Video",
            icon: Icons.play_circle_outline_rounded,
            color: const Color(0xFFEF4444),
            url: "$_mediaBase${t.video}",
          ),
        if (hasAudio)
          _MediaPill(
            label: "Audio",
            icon: Icons.mic_none_rounded,
            color: const Color(0xFF3B82F6),
            url: "$_mediaBase${t.audio}",
          ),
      ],
    );
  }

  // ── Operations Panel ────────────────────────────────────────────────────
  Widget _buildOperationsPanel({
    required TicketModel ticket,
    required bool isDark,
    required Color textColor,
    required Color subColor,
    required Color cardBg,
    required bool isLocked,
    required String currentStatus,
    required int? selectedWorkerId,
    required TextEditingController remarksCtrl,
    required StateSetter setModal,
    required ValueChanged<String> onStatusChanged,
    required ValueChanged<int?> onWorkerChanged,
    required VoidCallback onSave,
  }) {
    const statusOptions = [
      "Pending",
      "In Queue",
      "Work in Progress",
      "Next Week",
      "Next Month",
      "Next Quarter",
      "Resolved",
      "Rejected",
      "Hold"
    ];

    final dropBg =
        isDark ? Colors.white.withOpacity(0.05) : const Color(0xFFF8FAFC);
    final borderColor = isDark ? Colors.white12 : const Color(0xFFE2E8F0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status
        _FieldLabel("OPERATIONAL STATUS", subColor),
        _styledDropdown<String>(
          value:
              statusOptions.contains(currentStatus) ? currentStatus : "Pending",
          items: statusOptions
              .map((s) => DropdownMenuItem(
                  value: s,
                  child: Text(s,
                      style: GoogleFonts.spaceGrotesk(
                          color:
                              isDark ? Colors.white : const Color(0xFF1E293B),
                          fontWeight: FontWeight.w600,
                          fontSize: 14))))
              .toList(),
          onChanged: isLocked ? null : (v) => onStatusChanged(v as String),
          bg: dropBg,
          borderColor: borderColor,
          isDark: isDark,
        ),
        const SizedBox(height: 16),

        // Worker
        _FieldLabel("TECHNICIAN ASSIGNMENT", subColor),
        _styledDropdown<int>(
          value: selectedWorkerId,
          hint: Text("-- Manual/Unassigned --",
              style: GoogleFonts.spaceGrotesk(color: subColor, fontSize: 14)),
          items: workers
              .map((w) => DropdownMenuItem<int>(
                    value: w['id'],
                    child: Text("${w['name']} [${w['active_tasks']} Active]",
                        style: GoogleFonts.spaceGrotesk(
                            color:
                                isDark ? Colors.white : const Color(0xFF1E293B),
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ))
              .toList(),
          onChanged: isLocked ? null : (v) => onWorkerChanged(v as int?),
          bg: dropBg,
          borderColor: borderColor,
          isDark: isDark,
        ),
        const SizedBox(height: 16),

        // Remarks
        _FieldLabel("CONCERN PERSON REMARKS", subColor),
        TextField(
          controller: remarksCtrl,
          enabled: !isLocked,
          maxLines: 3,
          style: GoogleFonts.spaceGrotesk(
              color: isDark ? Colors.white : const Color(0xFF1E293B),
              fontSize: 14),
          decoration: InputDecoration(
            hintText: "Enter technical remarks for the staff...",
            hintStyle: GoogleFonts.spaceGrotesk(color: subColor, fontSize: 13),
            filled: true,
            fillColor: dropBg,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: borderColor)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: borderColor)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: AppTheme.primaryGold, width: 1.5)),
          ),
        ),
        const SizedBox(height: 24),

        // Save button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: isLocked ? null : onSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGold,
              disabledBackgroundColor:
                  isDark ? Colors.white10 : const Color(0xFFE2E8F0),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: isLocked ? 0 : 4,
              shadowColor: AppTheme.primaryGold.withOpacity(0.4),
            ),
            child: Text(
              isLocked ? "STATUS LOCKED (FINALIZED)" : "COMMIT CHANGES & SYNC",
              style: GoogleFonts.spaceGrotesk(
                color: isLocked
                    ? (isDark ? Colors.white30 : const Color(0xFF94A3B8))
                    : Colors.black,
                fontWeight: FontWeight.w900,
                fontSize: 14,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _styledDropdown<T>({
    required T? value,
    Widget? hint,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?>? onChanged,
    required Color bg,
    required Color borderColor,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: DropdownButton<T>(
        value: value,
        hint: hint,
        isExpanded: true,
        dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        underline: const SizedBox(),
        icon: Icon(Icons.keyboard_arrow_down_rounded,
            color: isDark ? Colors.white38 : const Color(0xFF94A3B8)),
        items: items,
        onChanged: onChanged,
      ),
    );
  }

  // ── Status Badge ────────────────────────────────────────────────────────
  Widget _buildStatusBadge(String status) {
    Color c;
    switch (status.toLowerCase()) {
      case 'pending':
        c = const Color(0xFFD97706);
        break;

      case 'in queue':
        c = const Color(0xFFEA580C);
        break;

      case 'work in progress':
        c = const Color(0xFF0891B2);
        break;

      case 'next week':
        c = const Color(0xFF2563EB);
        break;

      case 'next month':
        c = const Color(0xFF7C3AED);
        break;

      case 'next quarter':
        c = const Color(0xFF4338CA);
        break;

      case 'resolved':
        c = const Color(0xFF10B981);
        break;

      case 'rejected':
        c = const Color(0xFFEF4444);
        break;

      case 'hold':
        c = const Color(0xFF8B5CF6);
        break;

      default:
        c = const Color(0xFF64748B);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
          color: c.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c.withOpacity(0.3))),
      child: Text(status.toUpperCase(),
          style: GoogleFonts.spaceGrotesk(
              color: c,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TICKET CARD WIDGET
// ─────────────────────────────────────────────────────────────────────────────
class _TicketCard extends StatelessWidget {
  final TicketModel ticket;
  final bool isDark;
  final Color textColor;
  final Color subColor;
  final VoidCallback onTap;

  const _TicketCard({
    required this.ticket,
    required this.isDark,
    required this.textColor,
    required this.subColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor =
        isDark ? Colors.white.withOpacity(0.08) : const Color(0xFFF1F5F9);

    // Verified Location Check
    bool isVerified = ticket.scannedLocation != null &&
        ticket.scannedLocation != "" &&
        ticket.scannedLocation != "Direct Entry";

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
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
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // REF + Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        ticket.ticketCode ?? "REF #${ticket.id}",
                        style: GoogleFonts.jetBrainsMono(
                            color: AppTheme.primaryGold,
                            fontWeight: FontWeight.w800,
                            fontSize: 12),
                      ),
                    ),
                    _StatusChip(ticket.status),
                  ],
                ),
                const SizedBox(height: 12),

                // Employee
                Row(children: [
                  Icon(Icons.person_outline_rounded, size: 14, color: subColor),
                  const SizedBox(width: 5),
                  Text(ticket.empName,
                      style: GoogleFonts.spaceGrotesk(
                          color: subColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w500)),
                ]),
                const SizedBox(height: 4),

                // Category
                Row(children: [
                  Icon(Icons.layers_outlined, size: 14, color: subColor),
                  const SizedBox(width: 5),
                  Text(
                      ticket.subcategoryName ??
                          ticket.categoryName ??
                          "General",
                      style: GoogleFonts.spaceGrotesk(
                          color: subColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500)),
                ]),

                //  RED VERIFIED BADGE (Yahan Add Kiya Hai)
                if (isVerified) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red.withOpacity(0.2)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.qr_code_scanner_rounded,
                            size: 14, color: Colors.redAccent),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            "SCANNED AT: ${ticket.scannedLocation!.toUpperCase()}",
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.spaceGrotesk(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.redAccent,
                                letterSpacing: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Manual Location Info
                if (ticket.floorNumber != null) ...[
                  const SizedBox(height: 8),
                  Row(children: [
                    Icon(Icons.location_on_outlined, size: 14, color: subColor),
                    const SizedBox(width: 5),
                    Text(
                        "Floor ${ticket.floorNumber} • Cabin ${ticket.cabinNumber ?? "—"}",
                        style: GoogleFonts.spaceGrotesk(
                            color: subColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500)),
                  ]),
                ],
              ],
            ),
          ),

          // View button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.open_in_new_rounded,
                    size: 16, color: Colors.white),
                label: Text("View Details",
                    style: GoogleFonts.spaceGrotesk(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? const Color(0xFF0F172A)
                      : const Color(0xFF1E293B),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// STATUS CHIP
// ─────────────────────────────────────────────────────────────────────────────
class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip(this.status);

  @override
  Widget build(BuildContext context) {
    Color c;
    switch (status.toLowerCase()) {
      case 'pending':
        c = const Color(0xFFD97706);
        break;

      case 'in queue':
        c = const Color(0xFFEA580C);
        break;

      case 'work in progress':
        c = const Color(0xFF0891B2);
        break;

      case 'next week':
        c = const Color(0xFF2563EB);
        break;

      case 'next month':
        c = const Color(0xFF7C3AED);
        break;

      case 'next quarter':
        c = const Color(0xFF4338CA);
        break;

      case 'resolved':
        c = const Color(0xFF10B981);
        break;

      case 'rejected':
        c = const Color(0xFFEF4444);
        break;

      case 'hold':
        c = const Color(0xFF8B5CF6);
        break;

      default:
        c = const Color(0xFF64748B);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: c.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c.withOpacity(0.25))),
      child: Text(status.toUpperCase(),
          style: GoogleFonts.spaceGrotesk(
              color: c,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.6)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SHEET SECTION WRAPPER
// ─────────────────────────────────────────────────────────────────────────────
class _SheetSection extends StatelessWidget {
  final String title;
  final Widget child;
  final bool isDark;
  final Color cardBg;

  const _SheetSection({
    required this.title,
    required this.child,
    required this.isDark,
    required this.cardBg,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(),
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF94A3B8),
                  letterSpacing: 1.2)),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.06)
                      : const Color(0xFFF1F5F9)),
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// DATA ROW (Label + Value)
// ─────────────────────────────────────────────────────────────────────────────
class _DataRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isBlock;
  final bool italic;
  final bool isDark;

  const _DataRow({
    required this.label,
    required this.value,
    required this.icon,
    this.isBlock = false,
    this.italic = false,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final labelColor = const Color(0xFF94A3B8);
    final valueColor = isDark ? Colors.white : const Color(0xFF1E293B);

    if (isBlock) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, size: 13, color: labelColor),
              const SizedBox(width: 6),
              Text(label,
                  style: GoogleFonts.spaceGrotesk(
                      fontSize: 11,
                      color: labelColor,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5)),
            ]),
            const SizedBox(height: 6),
            Text(value,
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 14,
                    color: valueColor,
                    fontWeight: FontWeight.w600,
                    fontStyle: italic ? FontStyle.italic : FontStyle.normal)),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 13, color: labelColor),
          const SizedBox(width: 6),
          SizedBox(
            width: 110,
            child: Text(label,
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 12,
                    color: labelColor,
                    fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: Text(value,
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 13,
                    color: valueColor,
                    fontWeight: FontWeight.w700,
                    fontStyle: italic ? FontStyle.italic : FontStyle.normal)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FIELD LABEL
// ─────────────────────────────────────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  final String text;
  final Color color;
  const _FieldLabel(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Text(text,
          style: GoogleFonts.spaceGrotesk(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MEDIA PILL
// ─────────────────────────────────────────────────────────────────────────────
class _MediaPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final String url;

  const _MediaPill({
    required this.label,
    required this.icon,
    required this.color,
    required this.url,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color:
              isDark ? Colors.white.withOpacity(0.05) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Text(label,
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : const Color(0xFF1E293B))),
          ],
        ),
      ),
    );
  }
}

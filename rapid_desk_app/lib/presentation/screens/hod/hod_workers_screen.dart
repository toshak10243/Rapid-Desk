import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:rapid_desk_app/core/services/hod_service.dart';
import '../../../core/theme/app_theme.dart';

class HODWorkersScreen extends StatefulWidget {
  const HODWorkersScreen({super.key});

  @override
  State<HODWorkersScreen> createState() => _HODWorkersScreenState();
}

class _HODWorkersScreenState extends State<HODWorkersScreen> {
  List<dynamic> allWorkers = [];
  List<dynamic> filteredWorkers = [];
  bool isLoading = true;
  String searchTerm = "";
  String statusFilter = "All";

  @override
  void initState() {
    super.initState();
    _fetchWorkers();
  }

  //  Sync with Database
  Future<void> _fetchWorkers() async {
    if (!mounted) return;
    setState(() => isLoading = true);

    try {
      final res = await HODService.getWorkersList();

      if (res['success'] == true) {
        final List data = res['data'];
        setState(() {
          allWorkers = data;
          _applyFilters();
        });
      }
    } catch (e) {
      debugPrint("Fetch Error: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  //  Filtering Logic
  void _applyFilters() {
    setState(() {
      filteredWorkers = allWorkers.where((w) {
        final name = w['name'].toString().toLowerCase();
        final id = w['worker_id'].toString().toLowerCase();
        final query = searchTerm.toLowerCase();
        final matchesSearch =
            query.isEmpty || name.contains(query) || id.contains(query);

        bool matchesStatus = true;
        int tasks = w['active_tasks'] ?? 0;
        if (statusFilter == "Available") {
          matchesStatus = tasks == 0;
        } else if (statusFilter == "Busy") {
          matchesStatus = tasks > 0 && tasks < 3;
        } else if (statusFilter == "Overloaded") {
          matchesStatus = tasks >= 3;
        }

        return matchesSearch && matchesStatus;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final surfaceColor = isDark ? const Color(0xFF1E293B) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("WORKFORCE TERMINAL",
                style: GoogleFonts.spaceGrotesk(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    letterSpacing: -0.5)),
            Text("Real-time monitoring system",
                style:
                    GoogleFonts.spaceGrotesk(fontSize: 11, color: Colors.grey)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync_rounded, color: AppTheme.primaryGold),
            onPressed: _fetchWorkers,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatsHeader(isDark),
          _buildControlPanel(isDark),
          Expanded(
            child: isLoading
                ? const Center(
                    child:
                        CircularProgressIndicator(color: AppTheme.primaryGold))
                : _buildWorkerList(isDark, surfaceColor),
          ),
        ],
      ),
    );
  }

  // ───────── QUICK STATS ─────────
  Widget _buildStatsHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        border: Border(
            bottom:
                BorderSide(color: isDark ? Colors.white10 : Colors.black12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(
              "TOTAL", allWorkers.length.toString(), AppTheme.primaryGold),
          _statItem(
              "AVAILABLE",
              allWorkers.where((w) => w['active_tasks'] == 0).length.toString(),
              Colors.green),
          _statItem(
              "ON-TASK",
              allWorkers.where((w) => w['active_tasks'] > 0).length.toString(),
              Colors.orange),
        ],
      ),
    );
  }

  Widget _statItem(String label, String val, Color color) {
    return Column(
      children: [
        Text(label,
            style: GoogleFonts.spaceGrotesk(
                fontSize: 10, fontWeight: FontWeight.w800, color: Colors.grey)),
        Text(val,
            style: GoogleFonts.spaceGrotesk(
                fontSize: 20, fontWeight: FontWeight.w900, color: color)),
      ],
    );
  }

  // ───────── SEARCH & FILTERS ─────────
  Widget _buildControlPanel(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            onChanged: (v) {
              searchTerm = v;
              _applyFilters();
            },
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: "Search by Name or Badge ID...",
              prefixIcon: const Icon(Icons.search,
                  color: AppTheme.primaryGold, size: 20),
              filled: true,
              fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ["All", "Available", "Busy", "Overloaded"].map((tab) {
                final isSelected = statusFilter == tab;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(tab,
                        style: TextStyle(
                            color: isSelected ? Colors.black : Colors.grey,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                    selected: isSelected,
                    onSelected: (val) {
                      setState(() => statusFilter = tab);
                      _applyFilters();
                    },
                    selectedColor: AppTheme.primaryGold,
                    backgroundColor: isDark ? Colors.white12 : Colors.grey[200],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ───────── WORKER LIST ─────────
  Widget _buildWorkerList(bool isDark, Color surface) {
    if (filteredWorkers.isEmpty) {
      return Center(
          child: Text("No technicians found",
              style: GoogleFonts.spaceGrotesk(color: Colors.grey)));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: filteredWorkers.length,
      itemBuilder: (context, index) {
        final w = filteredWorkers[index];
        final int tasks = w['active_tasks'] ?? 0;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: _buildAvatar(w['name'][0], isDark),
            title: Text(w['name'],
                style: GoogleFonts.spaceGrotesk(
                    fontWeight: FontWeight.w800, fontSize: 16)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("BADGE: ${w['worker_id']}",
                    style: GoogleFonts.jetBrainsMono(
                        fontSize: 11,
                        color: AppTheme.primaryGold,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.phone_android_rounded,
                        size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(w['phone'] ?? "N/A",
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildStatusIndicator(tasks),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => _makeCall(w['phone']),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        shape: BoxShape.circle),
                    child:
                        const Icon(Icons.call, color: Colors.green, size: 18),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatar(String initial, bool isDark) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.05)
            : AppTheme.primaryGold.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(initial,
            style: GoogleFonts.spaceGrotesk(
                fontWeight: FontWeight.w900,
                color: AppTheme.primaryGold,
                fontSize: 18)),
      ),
    );
  }

  Widget _buildStatusIndicator(int tasks) {
    Color c =
        tasks == 0 ? Colors.green : (tasks < 3 ? Colors.orange : Colors.red);
    String label = tasks == 0 ? "AVAILABLE" : (tasks < 3 ? "ACTIVE" : "FULL");

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(label,
          style: TextStyle(color: c, fontSize: 9, fontWeight: FontWeight.w900)),
    );
  }

  Future<void> _makeCall(String? phone) async {
    if (phone == null) return;
    final Uri url = Uri.parse("tel:$phone");
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }
}

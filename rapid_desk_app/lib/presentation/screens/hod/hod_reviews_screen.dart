import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rapid_desk_app/core/services/hod_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/ticket_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class HODReviewsScreen extends StatefulWidget {
  const HODReviewsScreen({super.key});

  @override
  State<HODReviewsScreen> createState() => _HODReviewsScreenState();
}

class _HODReviewsScreenState extends State<HODReviewsScreen> {
  List<TicketModel> allReviews = [];
  bool isLoading = true;
  String filterRating = "All";
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _filterOptions = [
    "All",
    "5 Star",
    "4 Star",
    "3 Star",
    "2 Star",
    "1 Star"
  ];

  // ── Computed ──────────────────────────────────────────────────────────────
  List<TicketModel> get filteredReviews {
    final searchText = _searchController.text.toLowerCase().trim();
    final starFilter =
        filterRating == "All" ? null : int.tryParse(filterRating[0]);

    return allReviews.where((r) {
      final matchesSearch = searchText.isEmpty
          ? true
          : (r.ticketCode?.toLowerCase().contains(searchText) ?? false);
      final matchesFilter =
          starFilter == null ? true : (r.rating == starFilter);
      return matchesSearch && matchesFilter;
    }).toList();
  }

  // ── Data ──────────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _fetchReviews();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchReviews() async {
    if (!mounted) return;
    setState(() => isLoading = true);
    try {
      final res = await HODService.getReviews();
      if (res['success'] == true) {
        final List data = res['data'] ?? [];
        allReviews = data.map((j) => TicketModel.fromJson(j)).toList();
      }
    } catch (e) {
      debugPrint("Reviews fetch error: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw);
      const months = [
        '',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      return "${dt.day.toString().padLeft(2, '0')} ${months[dt.month]} ${dt.year}";
    } catch (_) {
      return raw;
    }
  }

  ({Color bg, Color text, Color border}) _ratingColors(int rating) {
    if (rating >= 4) {
      return (
        bg: const Color(0xFFECFDF5),
        text: const Color(0xFF065F46),
        border: const Color(0xFFA7F3D0)
      );
    }
    if (rating == 3) {
      return (
        bg: const Color(0xFFFFFBEB),
        text: const Color(0xFF92400E),
        border: const Color(0xFFFCD34D)
      );
    }
    return (
      bg: const Color(0xFFFEF2F2),
      text: const Color(0xFF991B1B),
      border: const Color(0xFFFCA5A5)
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final textColor = isDark ? Colors.white : const Color(0xFF1E293B);
    final subColor = const Color(0xFF94A3B8);

    return Scaffold(
      backgroundColor: bg,
      appBar: _buildAppBar(isDark, textColor, subColor),
      body: RefreshIndicator(
        onRefresh: _fetchReviews,
        color: AppTheme.primaryGold,
        child: CustomScrollView(
          slivers: [
            // ── Search Bar ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _buildSearchBar(isDark, subColor),
              ),
            ),
            // ── Filter + Count ──────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: _buildFilterRow(isDark, textColor, subColor),
              ),
            ),
            // ── Content ─────────────────────────────────────────────────
            if (isLoading)
              SliverFillRemaining(child: _buildLoader())
            else if (filteredReviews.isEmpty)
              SliverFillRemaining(child: _buildEmpty(subColor))
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                      final r = filteredReviews[i];
                      return _ReviewCard(
                        review: r,
                        isDark: isDark,
                        textColor: textColor,
                        subColor: subColor,
                        ratingColors: _ratingColors(r.rating ?? 0),
                        formattedDate: _formatDate(r.createdAt),
                      );
                    },
                    childCount: filteredReviews.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────
  AppBar _buildAppBar(bool isDark, Color textColor, Color subColor) {
    return AppBar(
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFDF8E8),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: const Color(0xFFF3E8BB)),
            ),
            child: Text(
              "QUALITY INSIGHTS",
              style: GoogleFonts.spaceGrotesk(
                fontSize: 8,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF92400E),
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Service Reviews",
            style: GoogleFonts.spaceGrotesk(
              fontWeight: FontWeight.w900,
              fontSize: 18,
              color: textColor,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.sync_rounded, color: AppTheme.primaryGold, size: 22),
          onPressed: _fetchReviews,
          tooltip: "Refresh",
        ),
      ],
    );
  }

  // ── Search Bar ────────────────────────────────────────────────────────────
  Widget _buildSearchBar(bool isDark, Color subColor) {
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor =
        isDark ? Colors.white.withOpacity(0.07) : const Color(0xFFE2E8F0);

    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      style: GoogleFonts.spaceGrotesk(
        color: isDark ? Colors.white : const Color(0xFF1E293B),
        fontSize: 14,
      ),
      decoration: InputDecoration(
        hintText: "Search by ticket code...",
        hintStyle: GoogleFonts.spaceGrotesk(color: subColor, fontSize: 14),
        prefixIcon: Icon(Icons.search_rounded, color: subColor, size: 20),
        filled: true,
        fillColor: cardBg,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppTheme.primaryGold, width: 1.5),
        ),
      ),
    );
  }

  // ── Filter Row ────────────────────────────────────────────────────────────
  Widget _buildFilterRow(bool isDark, Color textColor, Color subColor) {
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor =
        isDark ? Colors.white.withOpacity(0.07) : const Color(0xFFE2E8F0);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Icon(Icons.filter_list_rounded,
                  size: 16, color: AppTheme.primaryGold),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: filterRating,
                underline: const SizedBox(),
                dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                icon: Icon(Icons.keyboard_arrow_down_rounded,
                    color: subColor, size: 18),
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: textColor),
                items: _filterOptions
                    .map((o) => DropdownMenuItem(
                        value: o,
                        child: Text(o,
                            style: GoogleFonts.spaceGrotesk(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: textColor))))
                    .toList(),
                onChanged: (v) => setState(() => filterRating = v ?? "All"),
              ),
            ],
          ),
        ),
        const Spacer(),
        Text(
          "${filteredReviews.length} record${filteredReviews.length != 1 ? 's' : ''} found",
          style: GoogleFonts.spaceGrotesk(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: subColor,
              letterSpacing: 0.5),
        ),
      ],
    );
  }

  Widget _buildLoader() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFFDF8E8),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                  color: AppTheme.primaryGold, strokeWidth: 2),
            ),
          ),
          const SizedBox(height: 16),
          Text("Connecting to secure database…",
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF94A3B8))),
        ],
      ),
    );
  }

  Widget _buildEmpty(Color subColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(36),
            ),
            child: const Icon(Icons.inbox_outlined,
                size: 32, color: Color(0xFFCBD5E1)),
          ),
          const SizedBox(height: 16),
          Text("No rated records found for this filter.",
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 14, fontWeight: FontWeight.w600, color: subColor)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// REVIEW CARD
// ─────────────────────────────────────────────────────────────────────────────
class _ReviewCard extends StatelessWidget {
  final TicketModel review;
  final bool isDark;
  final Color textColor;
  final Color subColor;
  final ({Color bg, Color text, Color border}) ratingColors;
  final String formattedDate;

  const _ReviewCard({
    required this.review,
    required this.isDark,
    required this.textColor,
    required this.subColor,
    required this.ratingColors,
    required this.formattedDate,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final borderColor =
        isDark ? Colors.white.withOpacity(0.07) : const Color(0xFFEEF2F8);
    final dividerColor =
        isDark ? Colors.white.withOpacity(0.06) : const Color(0xFFF1F5F9);
    final rating = review.rating ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 2))
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top Bar ──────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Ticket code badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F5E8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.tag, size: 11, color: Color(0xFF92400E)),
                      const SizedBox(width: 4),
                      Text(review.ticketCode ?? 'RDTK-???',
                          style: GoogleFonts.jetBrainsMono(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF92400E))),
                    ],
                  ),
                ),
                // Rating badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: ratingColors.bg,
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: ratingColors.border),
                  ),
                  child: Row(
                    children: [
                      ...List.generate(5, (i) {
                        final filled = i < rating;
                        return Icon(
                          filled
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 13,
                          color: filled
                              ? ratingColors.text
                              : const Color(0xFFD1D5DB),
                        );
                      }),
                      const SizedBox(width: 5),
                      Text("$rating.0",
                          style: GoogleFonts.spaceGrotesk(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: ratingColors.text)),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // ── Title ────────────────────────────────────────────────────
            Text(review.subcategoryName ?? "General Issue",
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                    letterSpacing: -0.3,
                    height: 1.3)),
            const SizedBox(height: 4),
            Text(review.categoryName ?? "",
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 12,
                    color: subColor,
                    fontWeight: FontWeight.w600)),

            const SizedBox(height: 14),
            Divider(color: dividerColor, height: 1),
            const SizedBox(height: 14),

            // ── Meta Grid ────────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _MetaItem(
                    icon: Icons.person_outline_rounded,
                    label: "Employee",
                    value: review.empName,
                    isDark: isDark,
                  ),
                ),
                //Expanded( Comment for now since location info is not always available and can cause layout issues
                //child: _MetaItem(
                //icon: Icons.location_on_outlined,
                //label: "Location",
                //value:
                //"Floor ${review.floorNumber ?? '—'} · ${review.cabinNumber ?? '—'}",
                //isDark: isDark,
                //),
                //),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MetaItem(
                    icon: Icons.build_outlined,
                    label: "Technician",
                    value: review.workerName ?? "Auto Assigned",
                    isDark: isDark,
                  ),
                ),
                Expanded(
                  child: _MetaItem(
                    icon: Icons.calendar_today_outlined,
                    label: "Date",
                    value: formattedDate,
                    isDark: isDark,
                  ),
                ),
              ],
            ),

            // ── Feedback ─────────────────────────────────────────────────
            if (review.feedback != null &&
                review.feedback!.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF0F172A)
                      : const Color(0xFFFFFDF6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: isDark ? Colors.white10 : const Color(0xFFF3E8BB)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.format_quote_rounded,
                        size: 16, color: AppTheme.primaryGold),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '"${review.feedback}"',
                        style: GoogleFonts.spaceGrotesk(
                            fontSize: 13,
                            color: isDark
                                ? const Color(0xFFF0D58C)
                                : const Color(0xFF78350F),
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w500,
                            height: 1.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),
            Divider(color: dividerColor, height: 1),
            const SizedBox(height: 12),

            // ── Footer ───────────────────────────────────────────────────
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFF10B981),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text("Resolved",
                          style: GoogleFonts.spaceGrotesk(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF065F46),
                              letterSpacing: 0.3)),
                    ],
                  ),
                ),
                const Spacer(),
                Row(
                  children: List.generate(5, (i) {
                    return Icon(
                      i < rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 18,
                      color: i < rating
                          ? AppTheme.primaryGold
                          : const Color(0xFFE2E8F0),
                    );
                  }),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// META ITEM
// ─────────────────────────────────────────────────────────────────────────────
class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isDark;

  const _MetaItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: const Color(0xFFFDF8E8),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 13, color: AppTheme.primaryGold),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(),
                  style: GoogleFonts.spaceGrotesk(
                      fontSize: 8,
                      color: const Color(0xFF94A3B8),
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5)),
              const SizedBox(height: 2),
              Text(value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.spaceGrotesk(
                      fontSize: 12,
                      color: isDark ? Colors.white : const Color(0xFF334155),
                      fontWeight: FontWeight.w700,
                      height: 1.3)),
            ],
          ),
        ),
      ],
    );
  }
}

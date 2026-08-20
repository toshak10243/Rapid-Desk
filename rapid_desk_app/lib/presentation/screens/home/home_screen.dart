import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import '../../../data/services/api_service.dart';
import 'subcategory_screen.dart';
import 'qr_scanner_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  List allCategories = [];
  List filteredCategories = [];
  bool isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  // Filter state
  String _activeFilter = "All";
  final List<String> _filters = ["All", "A–Z", "Z–A", "Recent"];

  late AnimationController _headerAnimController;
  late Animation<double> _headerFade;

  @override
  void initState() {
    super.initState();
    _headerAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _headerFade = CurvedAnimation(
      parent: _headerAnimController,
      curve: Curves.easeOut,
    );
    _headerAnimController.forward();
    fetchCategories();
    _checkPendingRating();
  }

  @override
  void dispose() {
    _headerAnimController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String getEmoji(int rating) {
    switch (rating) {
      case 1:
        return "😡 Very Bad";
      case 2:
        return "😞 Bad";
      case 3:
        return "😐 Okay";
      case 4:
        return "😊 Good";
      case 5:
        return "😍 Excellent";
      default:
        return "🙂";
    }
  }

  Future<void> fetchCategories() async {
    try {
      final data = await ApiService.getCategories();
      setState(() {
        allCategories = data;
        filteredCategories = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void _filterCategories(String query) {
    setState(() {
      List result = allCategories
          .where((cat) => cat['name']
              .toString()
              .toLowerCase()
              .contains(query.toLowerCase()))
          .toList();
      filteredCategories = _applySort(result);
    });
  }

  List _applySort(List list) {
    switch (_activeFilter) {
      case "A–Z":
        list.sort(
            (a, b) => a['name'].toString().compareTo(b['name'].toString()));
        break;
      case "Z–A":
        list.sort(
            (a, b) => b['name'].toString().compareTo(a['name'].toString()));
        break;
      case "Recent":
        list = list.reversed.toList();
        break;
      default:
        break;
    }
    return list;
  }

  void _applyFilter(String filter) {
    setState(() {
      _activeFilter = filter;
      String query = _searchController.text;
      List result = allCategories
          .where((cat) => cat['name']
              .toString()
              .toLowerCase()
              .contains(query.toLowerCase()))
          .toList();
      filteredCategories = _applySort(result);
    });
  }

  Future<void> _openScanner() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const QRScannerScreen(),
      ),
    );

    if (result != null) {
      print("SCANNED QR: $result");

      try {
        final uri = Uri.parse(result);

        if (uri.pathSegments.isNotEmpty) {
          final verify = await ApiService.verifyQRToken(
            uri.pathSegments.last,
          );

          if (verify['success'] == true) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "Location Selected: ${ApiService.scannedLocationName}",
                ),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  verify['message'] ?? "Invalid QR",
                ),
              ),
            );
          }
        }
      } catch (e) {
        print("QR ERROR: $e");

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Invalid QR Code"),
          ),
        );
      }
    }
  }

  Future<void> _checkPendingRating() async {
    try {
      final ticket = await ApiService.getPendingRating();
      print(" FETCHING PENDING TICKET: $ticket");
      if (ticket != null) {
        if (!mounted) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showRatingBottomSheet(ticket);
        });
      } else {
        print("✅ ALL TICKETS RATED");
      }
    } catch (e) {
      print("ERROR IN RATING LOOP: $e");
    }
  }

  void _showRatingBottomSheet(dynamic ticket) {
    int selectedRating = 0;
    TextEditingController feedbackController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(30)),
                  color: isDark ? const Color(0xFF1C1C23) : Colors.white,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.grey[600],
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      Text("Rate Your Experience",
                          style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black)),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withOpacity(0.05)
                              : const Color(0xFFF8F9FB),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                              color: const Color(0xFFD4AF37).withOpacity(0.2)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("Ticket ID:",
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 12)),
                                Text(ticket['ticket_code'] ?? "N/A",
                                    style: const TextStyle(
                                        color: Color(0xFFD4AF37),
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const Divider(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("Issue:",
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 12)),
                                Expanded(
                                  child: Text(
                                      ticket['description'] ??
                                          "Support Request",
                                      textAlign: TextAlign.end,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 13)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 25),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (index) {
                          return GestureDetector(
                            onTap: () =>
                                setStateModal(() => selectedRating = index + 1),
                            child: AnimatedScale(
                              scale: selectedRating == index + 1 ? 1.2 : 1.0,
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                Icons.star_rounded,
                                size: 45,
                                color: selectedRating > index
                                    ? const Color(0xFFD4AF37)
                                    : Colors.grey[400],
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 10),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: selectedRating == 0
                            ? const Text("Tap a star to rate",
                                key: ValueKey("empty"),
                                style: TextStyle(color: Colors.grey))
                            : Column(
                                key: ValueKey(selectedRating),
                                children: [
                                  Text(
                                    getEmoji(selectedRating).split(" ")[0],
                                    style: const TextStyle(fontSize: 40),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    getEmoji(selectedRating)
                                        .split(" ")
                                        .sublist(1)
                                        .join(" "),
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFFD4AF37),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                      const SizedBox(height: 25),
                      TextField(
                        controller: feedbackController,
                        style: TextStyle(
                            color: isDark ? Colors.white : Colors.black),
                        decoration: InputDecoration(
                          hintText: "Write your feedback...",
                          hintStyle: const TextStyle(color: Colors.grey),
                          filled: true,
                          fillColor: isDark ? Colors.black26 : Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD4AF37),
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15)),
                            elevation: 0,
                          ),
                          onPressed: selectedRating == 0
                              ? null
                              : () async {
                                  FocusScope.of(context).unfocus();
                                  await ApiService.submitRating(
                                    ticket['id'],
                                    selectedRating,
                                    feedbackController.text,
                                  );
                                  if (!mounted) return;
                                  Navigator.pop(context);
                                  _checkPendingRating();
                                },
                          child: const Text("SUBMIT FEEDBACK",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1)),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF080810) : const Color(0xFFF4F5F9),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(isDark),
            _buildSearchBar(isDark),
            _buildFilterChips(isDark),
            Expanded(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 18, 22, 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Services",
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF0D0D1A),
                            ),
                          ),
                          if (!isLoading)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color:
                                    const Color(0xFFD4AF37).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                "${filteredCategories.length} services",
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFD4AF37),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  isLoading
                      ? SliverFillRemaining(child: _buildShimmerGrid(isDark))
                      : filteredCategories.isEmpty
                          ? SliverFillRemaining(child: _buildEmptyState(isDark))
                          : SliverPadding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 18),
                              sliver: SliverGrid(
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: 0.80,
                                ),
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) => _buildPremiumCard(
                                      filteredCategories[index], isDark, index),
                                  childCount: filteredCategories.length,
                                ),
                              ),
                            ),
                  const SliverToBoxAdapter(child: SizedBox(height: 30)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- CIRCULAR LOGO HEADER ---
  Widget _buildHeader(bool isDark) {
    return FadeTransition(
      opacity: _headerFade,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 8),
        child: Row(
          children: [
            // Circular logo container — adapts light/dark
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? const Color(0xFF1A1A28) : Colors.white,
                border: Border.all(
                  color: const Color(0xFFD4AF37).withOpacity(0.5),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFD4AF37).withOpacity(0.15),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Image.asset(
                    "assets/images/rapid_logo.png",
                    fit: BoxFit.contain,
                    errorBuilder: (c, e, s) => const Icon(
                      Icons.diamond_rounded,
                      color: Color(0xFFD4AF37),
                      size: 30,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Rapid Desk",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF0D0D1A),
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    "Raise. Track. Resolve.",
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            // Gold accent pulse dot
            GestureDetector(
              onTap: _openScanner,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFD4AF37),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD4AF37).withOpacity(0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.qr_code_scanner_rounded,
                  color: Colors.black,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- PREMIUM SEARCH BAR ---
  Widget _buildSearchBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF13131F) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.06)
                : Colors.grey.withOpacity(0.15),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          onChanged: _filterCategories,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: isDark ? Colors.white : Colors.black,
          ),
          decoration: InputDecoration(
            hintText: "Search Services...",
            hintStyle:
                GoogleFonts.poppins(color: Colors.grey[500], fontSize: 13),
            prefixIcon: const Icon(Icons.search_rounded,
                color: Color(0xFFD4AF37), size: 20),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.cancel_rounded,
                        color: Colors.grey, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      _filterCategories("");
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          ),
        ),
      ),
    );
  }

  // --- FILTER CHIPS ---
  Widget _buildFilterChips(bool isDark) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: _filters.length,
        itemBuilder: (_, i) {
          final isActive = _activeFilter == _filters[i];
          return GestureDetector(
            onTap: () => _applyFilter(_filters[i]),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: isActive
                    ? const Color(0xFFD4AF37)
                    : (isDark ? const Color(0xFF13131F) : Colors.white),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive
                      ? const Color(0xFFD4AF37)
                      : (isDark
                          ? Colors.white.withOpacity(0.08)
                          : Colors.grey.withOpacity(0.2)),
                ),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: const Color(0xFFD4AF37).withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        )
                      ]
                    : [],
              ),
              child: Text(
                _filters[i],
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive
                      ? Colors.black
                      : (isDark ? Colors.grey[300] : Colors.grey[700]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // --- PREMIUM CATEGORY CARD ---
  Widget _buildPremiumCard(dynamic cat, bool isDark, int index) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SubCategoryScreen(
              categoryId: cat['id'],
              categoryName: cat['name'],
            ),
          ),
        );
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300 + (index * 40)),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF13131F) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.05)
                : Colors.grey.withOpacity(0.1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.35 : 0.06),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            // Image area
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                child: Stack(
                  children: [
                    // Image container
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1E1E2E)
                            : const Color(0xFFF1F3F8),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: cat['image'] != null
                            ? Image.network(
                                "http://10.20.51.188:5000/${cat['image']}",
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => Center(
                                  child: Icon(
                                    Icons.category_rounded,
                                    color: const Color(0xFFD4AF37),
                                    size: 36,
                                  ),
                                ),
                              )
                            : Center(
                                child: Icon(
                                  Icons.category_rounded,
                                  color: const Color(0xFFD4AF37),
                                  size: 36,
                                ),
                              ),
                      ),
                    ),
                    // Top-right gold accent dot
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFFD4AF37),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Label area
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      cat['name'],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        color: isDark ? Colors.white : const Color(0xFF0D0D1A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD4AF37).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.add_circle_outline_rounded,
                                  color: Color(0xFFD4AF37), size: 11),
                              const SizedBox(width: 4),
                              Text(
                                "RAISE TICKET",
                                style: GoogleFonts.poppins(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFD4AF37),
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- SHIMMER ---
  Widget _buildShimmerGrid(bool isDark) {
    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF1A1A28) : Colors.grey[200]!,
      highlightColor: isDark ? const Color(0xFF252535) : Colors.grey[50]!,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        itemCount: 6,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.80,
        ),
        itemBuilder: (_, __) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
        ),
      ),
    );
  }

  // --- EMPTY STATE ---
  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFFD4AF37).withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: Color(0xFFD4AF37),
              size: 40,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            "No results found",
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Try a different search or filter",
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

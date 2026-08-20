import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HODBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const HODBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    //  Premium Color Palette ( Theme)
    final Color backgroundColor =
        isDark ? const Color(0xFF121212) : Colors.white;
    final Color borderColor = isDark ? Colors.white10 : Colors.grey.shade200;
    final Color activeColor = const Color(0xFFD4AF37); // Gold accent
    final Color inactiveColor =
        isDark ? Colors.grey.shade600 : Colors.grey.shade500;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(
          top: BorderSide(color: borderColor, width: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.4 : 0.06),
            blurRadius: 25,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _HODNavItem(
              index: 0,
              icon: Icons.confirmation_number_rounded, // All Tickets
              label: 'Tickets',
              isSelected: currentIndex == 0,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () => onTap(0),
            ),
            _HODNavItem(
              index: 1,
              icon: Icons.rate_review_rounded, // Performance Reviews
              label: 'Reviews',
              isSelected: currentIndex == 1,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () => onTap(1),
            ),
            _HODNavItem(
              index: 2,
              icon: Icons.engineering_rounded, // Our Workers
              label: 'Workers',
              isSelected: currentIndex == 2,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () => onTap(2),
            ),
            _HODNavItem(
              index: 3,
              icon: Icons.person_add_alt_1_rounded, // Add Worker
              label: 'Add',
              isSelected: currentIndex == 3,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () => onTap(3),
            ),
            _HODNavItem(
              index: 4,
              icon: Icons.settings_suggest_rounded, // Settings
              label: 'Settings',
              isSelected: currentIndex == 4,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () => onTap(4),
            ),
          ],
        ),
      ),
    );
  }
}

class _HODNavItem extends StatelessWidget {
  final int index;
  final IconData icon;
  final String label;
  final bool isSelected;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  const _HODNavItem({
    required this.index,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            //  Pill Effect Container
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: EdgeInsets.symmetric(
                horizontal: isSelected ? 16 : 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? activeColor.withOpacity(0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                icon,
                size: 24,
                color: isSelected ? activeColor : inactiveColor,
              ),
            ),
            const SizedBox(height: 4),
            //  Label Text
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? activeColor : inactiveColor,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}

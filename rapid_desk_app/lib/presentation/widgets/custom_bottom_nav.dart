import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    //  Premium Color Palette
    final Color backgroundColor =
        isDark ? const Color(0xFF121212) : Colors.white;
    final Color borderColor = isDark ? Colors.white10 : Colors.grey.shade200;
    final Color activeColor = const Color(0xFFD4AF37); // Gold
    final Color inactiveColor =
        isDark ? Colors.grey.shade600 : Colors.grey.shade500;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
            _NavItem(
              index: 0,
              icon: Icons.grid_view_rounded,
              label: 'Home',
              isSelected: currentIndex == 0,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () => onTap(0),
            ),
            _NavItem(
              index: 1,
              icon: Icons.confirmation_number_rounded,
              label: 'My Tickets',
              isSelected: currentIndex == 1,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () => onTap(1),
            ),
            _NavItem(
              index: 2,
              icon: Icons.reviews_rounded,
              label: 'Reviews',
              isSelected: currentIndex == 2,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () => onTap(2),
            ),
            _NavItem(
              index: 3,
              icon: Icons.person_rounded,
              label: 'Profile',
              isSelected: currentIndex == 3,
              activeColor: activeColor,
              inactiveColor: inactiveColor,
              onTap: () => onTap(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final int index;
  final IconData icon;
  final String label;
  final bool isSelected;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  const _NavItem({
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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOutCubic,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              //  Animated Icon Container (Pill effect)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: EdgeInsets.symmetric(
                  horizontal: isSelected ? 20 : 12,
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
                  size: 26,
                  color: isSelected ? activeColor : inactiveColor,
                ),
              ),
              const SizedBox(height: 6),
              //  Smooth Text Transition
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? activeColor : inactiveColor,
                  letterSpacing: 0.2,
                ),
                child: Text(label),
              ),
              //  Active Indicator Dot
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 3,
                width: isSelected ? 4 : 0,
                decoration: BoxDecoration(
                  color: activeColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

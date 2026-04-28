import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/layout/bottom_nav_metrics.dart';
import '../core/theme/app_colors.dart';

class RoundedBottomNav extends StatelessWidget {
  const RoundedBottomNav({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final glassBase = dark ? const Color(0xFF132119) : const Color(0xFFE8F1E6);
    final glassHighlight =
        dark ? Colors.white.withValues(alpha: 0.08) : Colors.white;
    final borderColor = dark
        ? AppColors.darkPrimaryGreen.withValues(alpha: 0.28)
        : AppColors.deepGreenText.withValues(alpha: 0.12);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          BottomNavMetrics.horizontalMargin,
          0,
          BottomNavMetrics.horizontalMargin,
          BottomNavMetrics.bottomMargin,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(42),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: BottomNavMetrics.height,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    glassHighlight,
                    glassBase.withValues(alpha: dark ? 0.92 : 0.88),
                    (dark ? AppColors.darkElevated : AppColors.softGreen)
                        .withValues(alpha: dark ? 0.72 : 0.34),
                  ],
                ),
                borderRadius: BorderRadius.circular(42),
                border: Border.all(color: borderColor, width: 1.15),
                boxShadow: [
                  BoxShadow(
                    color: (dark ? Colors.black : AppColors.deepGreenText)
                        .withValues(alpha: dark ? 0.44 : 0.18),
                    blurRadius: 38,
                    spreadRadius: -6,
                    offset: const Offset(0, 22),
                  ),
                  BoxShadow(
                    color: (dark
                            ? AppColors.darkPrimaryGreen
                            : AppColors.primaryGreen)
                        .withValues(alpha: dark ? 0.14 : 0.1),
                    blurRadius: 18,
                    spreadRadius: -10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItem(
                      index: 0,
                      icon: Icons.home_rounded,
                      label: 'Home',
                      shell: navigationShell),
                  _NavItem(
                      index: 1,
                      icon: Icons.groups_rounded,
                      label: 'Community',
                      shell: navigationShell),
                  _NavItem(
                      index: 2,
                      icon: Icons.menu_book_rounded,
                      label: 'Reflection',
                      shell: navigationShell),
                  _NavItem(
                      index: 3,
                      icon: Icons.favorite_rounded,
                      label: 'Care',
                      shell: navigationShell),
                  _NavItem(
                      index: 4,
                      icon: Icons.calendar_month_rounded,
                      label: 'Sessions',
                      shell: navigationShell),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.index,
    required this.icon,
    required this.label,
    required this.shell,
  });

  final int index;
  final IconData icon;
  final String label;
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final selected = shell.currentIndex == index;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final activeColor =
        dark ? AppColors.darkPrimaryGreen : AppColors.deepGreenText;
    final activeForeground =
        dark ? AppColors.darkDeepBackground : AppColors.lightCream;
    final inactiveColor =
        dark ? AppColors.darkMutedText : AppColors.deepGreenText;

    return InkWell(
      onTap: () =>
          shell.goBranch(index, initialLocation: index == shell.currentIndex),
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding:
            EdgeInsets.symmetric(horizontal: selected ? 14 : 10, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: dark ? 0.34 : 0.22),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                color: selected
                    ? activeForeground
                    : inactiveColor.withValues(alpha: dark ? 0.92 : 0.72),
                size: 24),
            if (selected) ...[
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                    color: activeForeground,
                    fontSize: 12,
                    fontWeight: FontWeight.w900),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

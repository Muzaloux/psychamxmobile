import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_icons.dart';
import '../core/theme/app_colors.dart';

class RoundedBottomNav extends StatelessWidget {
  const RoundedBottomNav({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
        child: Container(
          height: 78,
          decoration: BoxDecoration(
            color: AppColors.lightCream.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(38),
            border: Border.all(color: Colors.white),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepGreen.withValues(alpha: 0.12),
                blurRadius: 26,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(index: 0, icon: AppIcons.home, label: 'Home', shell: navigationShell),
              _NavItem(index: 1, icon: AppIcons.chat, label: 'Chat', shell: navigationShell),
              _NavItem(index: 2, icon: AppIcons.reflect, label: 'Reflect', shell: navigationShell),
              _NavItem(index: 3, icon: AppIcons.support, label: 'Support', shell: navigationShell),
              _NavItem(index: 4, icon: AppIcons.profile, label: 'You', shell: navigationShell),
            ],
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

    return InkWell(
      onTap: () => shell.goBranch(index, initialLocation: index == shell.currentIndex),
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: EdgeInsets.symmetric(horizontal: selected ? 14 : 10, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: selected ? AppColors.lightCream : AppColors.sageGreen, size: 24),
            if (selected) ...[
              const SizedBox(width: 7),
              Text(
                label,
                style: const TextStyle(color: AppColors.lightCream, fontSize: 12, fontWeight: FontWeight.w900),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

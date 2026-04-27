import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'rounded_bottom_nav.dart';

class BottomNavShell extends StatelessWidget {
  const BottomNavShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: RoundedBottomNav(navigationShell: navigationShell),
    );
  }
}

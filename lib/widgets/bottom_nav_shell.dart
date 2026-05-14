import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';

import 'rounded_bottom_nav.dart';

class BottomNavShell extends StatefulWidget {
  const BottomNavShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  State<BottomNavShell> createState() => _BottomNavShellState();
}

class _BottomNavShellState extends State<BottomNavShell> {
  bool _navVisible = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: false,
      body: NotificationListener<UserScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.pixels <= 8) {
            _setNavVisible(true);
            return false;
          }
          if (notification.direction == ScrollDirection.reverse) {
            _setNavVisible(false);
          } else if (notification.direction == ScrollDirection.forward) {
            _setNavVisible(true);
          }
          return false;
        },
        child: widget.navigationShell,
      ),
      bottomNavigationBar: AnimatedSlide(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        offset: _navVisible ? Offset.zero : const Offset(0, 0.35),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          opacity: _navVisible ? 1 : 0,
          child: IgnorePointer(
            ignoring: !_navVisible,
            child: RoundedBottomNav(navigationShell: widget.navigationShell),
          ),
        ),
      ),
    );
  }

  void _setNavVisible(bool visible) {
    if (!mounted) return;
    if (_navVisible == visible) return;
    setState(() => _navVisible = visible);
  }
}

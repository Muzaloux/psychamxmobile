import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/soft_gradient_background.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _breath;
  Timer? _redirectTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1700))
      ..repeat(reverse: true);
    _breath = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _redirectTimer = Timer(const Duration(milliseconds: 1600), () async {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      await auth.restoreSession();
      if (!mounted) return;
      final profile = auth.profile;
      if (profile == null) {
        context.go('/onboarding');
      } else if (auth.role == UserRole.user) {
        context.go('/home');
      } else if (auth.role == UserRole.professional) {
        context.go('/auth/professional/login');
      } else {
        context.go('/mobile-blocked/admin');
      }
    });
  }

  @override
  void dispose() {
    _redirectTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _breath,
        builder: (context, child) {
          return SoftGradientBackground(
            padding: const EdgeInsets.fromLTRB(28, 28, 28, 44),
            child: Transform.scale(
                scale: 0.98 + (_breath.value * 0.035), child: child),
          );
        },
        child: Column(
          children: [
            const Spacer(),
            Container(
              width: 188,
              height: 188,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(64),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.deepGreen.withValues(alpha: 0.1),
                    blurRadius: 34,
                    offset: const Offset(0, 18),
                  ),
                ],
              ),
              child: const Padding(
                padding: EdgeInsets.all(18),
                child: BrandMark(width: 152, height: 152),
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'PSYCHAM',
              style: TextStyle(
                  fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: 0),
            ),
            const SizedBox(height: 10),
            const Text(
              'A safe place to breathe, reflect, and feel held.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 16,
                  height: 1.45,
                  fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            const SizedBox(
              width: 34,
              height: 34,
              child: CircularProgressIndicator(
                  strokeWidth: 3, color: AppColors.deepGreen),
            ),
          ],
        ),
      ),
    );
  }
}

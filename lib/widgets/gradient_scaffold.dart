import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import 'soft_gradient_background.dart';

class GradientScaffold extends StatelessWidget {
  const GradientScaffold({
    super.key,
    required this.child,
    this.appBar,
    this.bottomNavigationBar,
    this.extendBody = false,
  });

  final Widget child;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final bool extendBody;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: extendBody,
      backgroundColor: AppColors.darkBackground,
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      body: SoftGradientBackground(safeArea: false, child: child),
    );
  }
}

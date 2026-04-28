import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_colors.dart';
import 'nature_background.dart';
import 'soft_gradient_background.dart';

class GradientScaffold extends StatelessWidget {
  const GradientScaffold({
    super.key,
    required this.child,
    this.appBar,
    this.bottomNavigationBar,
    this.extendBody = false,
    this.resizeForKeyboard,
    this.natureType = NatureBackgroundType.mixed,
    this.natureOpacity = 0.1,
  });

  final Widget child;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final bool extendBody;
  final bool? resizeForKeyboard;
  final NatureBackgroundType natureType;
  final double natureOpacity;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background =
        dark ? AppColors.darkDeepBackground : AppColors.lightCream;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: background,
        systemNavigationBarColor: background,
        systemNavigationBarDividerColor: background,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
        systemNavigationBarIconBrightness:
            dark ? Brightness.light : Brightness.dark,
        systemStatusBarContrastEnforced: true,
        systemNavigationBarContrastEnforced: true,
      ),
      child: Scaffold(
        extendBody: extendBody,
        resizeToAvoidBottomInset: resizeForKeyboard,
        backgroundColor: background,
        appBar: appBar,
        bottomNavigationBar: bottomNavigationBar,
        body: ColoredBox(
          color: background,
          child: SoftGradientBackground(
            safeArea: false,
            natureType: natureType,
            natureOpacity: natureOpacity,
            child: child,
          ),
        ),
      ),
    );
  }
}

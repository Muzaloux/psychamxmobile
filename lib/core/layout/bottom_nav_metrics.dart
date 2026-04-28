import 'package:flutter/widgets.dart';

class BottomNavMetrics {
  const BottomNavMetrics._();

  static const double height = 82;
  static const double bottomMargin = 16;
  static const double contentSpacing = 24;
  static const double horizontalMargin = 18;

  static double reservedHeight(BuildContext context) {
    return height + bottomMargin + MediaQuery.paddingOf(context).bottom;
  }

  static double scrollPadding(BuildContext context) {
    return reservedHeight(context) + contentSpacing;
  }

  static double floatingActionBottom(BuildContext context) {
    return reservedHeight(context) + 12;
  }
}

class SafeBottomContent extends StatelessWidget {
  const SafeBottomContent({
    super.key,
    required this.child,
    this.extraSpacing = BottomNavMetrics.contentSpacing,
  });

  final Widget child;
  final double extraSpacing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: BottomNavMetrics.reservedHeight(context) + extraSpacing,
      ),
      child: child,
    );
  }
}

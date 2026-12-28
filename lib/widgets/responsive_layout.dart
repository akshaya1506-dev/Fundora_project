import 'package:flutter/material.dart';

/// Shared responsive breakpoints and layout helpers for mobile, tablet, and desktop.
class ResponsiveLayout {
  ResponsiveLayout._();

  static const double mobileBreakpoint = 600;
  static const double desktopBreakpoint = 1024;
  static const double maxDesktopWidth = 1200;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileBreakpoint;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= mobileBreakpoint && width < desktopBreakpoint;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= desktopBreakpoint;

  static int gridColumns(
    double width, {
    int mobile = 1,
    int tablet = 2,
    int desktop = 2,
  }) {
    if (width >= desktopBreakpoint) return desktop;
    if (width >= mobileBreakpoint) return tablet;
    return mobile;
  }

  static EdgeInsets horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= desktopBreakpoint) {
      return const EdgeInsets.symmetric(horizontal: 32);
    }
    if (width >= mobileBreakpoint) {
      return const EdgeInsets.symmetric(horizontal: 24);
    }
    return const EdgeInsets.symmetric(horizontal: 18);
  }
}

/// Centers content with a comfortable max-width on tablet and desktop screens.
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = ResponsiveLayout.maxDesktopWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final effectivePadding =
        padding ?? ResponsiveLayout.horizontalPadding(context);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: effectivePadding,
          child: child,
        ),
      ),
    );
  }
}

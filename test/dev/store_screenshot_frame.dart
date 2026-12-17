import 'package:flutter/material.dart';

/// Injects realistic status-bar insets and paints a platform chrome strip for
/// store screenshots (widget tests have zero [MediaQuery] padding by default).
class StoreScreenshotFrame extends StatelessWidget {
  const StoreScreenshotFrame({
    super.key,
    required this.child,
    required this.platform,
    this.width,
    this.height,
  });

  final Widget child;
  final StoreScreenshotPlatform platform;
  final double? width;
  final double? height;

  static StoreScreenshotInsets insetsFor(
    StoreScreenshotPlatform platform,
    double width,
  ) {
    final ipad = width >= 600;
    switch (platform) {
      case StoreScreenshotPlatform.ios:
        return StoreScreenshotInsets(
          top: ipad ? 24 : 59,
          bottom: ipad ? 20 : 34,
        );
      case StoreScreenshotPlatform.android:
        return const StoreScreenshotInsets(top: 28, bottom: 24);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = width ?? MediaQuery.sizeOf(context).width;
    final h = height ?? MediaQuery.sizeOf(context).height;
    final insets = insetsFor(platform, w);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(
          size: Size(w, h),
          padding: EdgeInsets.only(top: insets.top, bottom: insets.bottom),
          viewPadding: EdgeInsets.only(top: insets.top, bottom: insets.bottom),
          devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
          platformBrightness: Brightness.light,
        ),
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(
            fit: StackFit.expand,
            alignment: Alignment.center,
            children: [
            child,
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: insets.top,
              child: switch (platform) {
                StoreScreenshotPlatform.ios => _IosStatusBar(ipad: w >= 600),
                StoreScreenshotPlatform.android => const _AndroidStatusBar(),
              },
            ),
            if (insets.bottom > 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: insets.bottom,
                child: switch (platform) {
                  StoreScreenshotPlatform.ios => const _IosHomeIndicator(),
                  StoreScreenshotPlatform.android => const SizedBox.shrink(),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _barSurface = Color(0xFFF4F7F6);
const _barInk = Color(0xFF162E2B);

enum StoreScreenshotPlatform { ios, android }

class StoreScreenshotInsets {
  const StoreScreenshotInsets({required this.top, required this.bottom});

  final double top;
  final double bottom;
}

class _IosStatusBar extends StatelessWidget {
  const _IosStatusBar({required this.ipad});

  final bool ipad;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _barSurface,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: ipad ? 20 : 26),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              '9:41',
              style: TextStyle(
                color: _barInk,
                fontSize: ipad ? 12 : 15,
                fontWeight: FontWeight.w600,
                height: 1,
                letterSpacing: -0.3,
              ),
            ),
            const Spacer(),
            if (!ipad)
              Container(
                width: 126,
                height: 37,
                decoration: BoxDecoration(
                  color: _barInk,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            if (!ipad) const Spacer(),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.signal_cellular_alt, size: ipad ? 14 : 17, color: _barInk),
                SizedBox(width: ipad ? 4 : 6),
                Icon(Icons.wifi, size: ipad ? 14 : 17, color: _barInk),
                SizedBox(width: ipad ? 4 : 6),
                Icon(Icons.battery_full, size: ipad ? 16 : 20, color: _barInk),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _IosHomeIndicator extends StatelessWidget {
  const _IosHomeIndicator();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Container(
          width: 134,
          height: 5,
          decoration: BoxDecoration(
            color: _barInk.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}

class _AndroidStatusBar extends StatelessWidget {
  const _AndroidStatusBar();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _barSurface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Text(
              '9:41',
              style: TextStyle(
                color: _barInk,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1,
              ),
            ),
            const Spacer(),
            Icon(Icons.signal_cellular_alt, size: 16, color: _barInk),
            const SizedBox(width: 6),
            Icon(Icons.wifi, size: 16, color: _barInk),
            const SizedBox(width: 6),
            Icon(Icons.battery_full, size: 18, color: _barInk),
          ],
        ),
      ),
    );
  }
}
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/responsive.dart';

class SplashOverlay extends StatefulWidget {
  final VoidCallback onCompleted;

  const SplashOverlay({super.key, required this.onCompleted});

  @override
  State<SplashOverlay> createState() => _SplashOverlayState();
}

class _SplashOverlayState extends State<SplashOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool _hasCompleted = false;
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    _controller.addStatusListener(_handleAnimationStatus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_hasStarted) return;

    _hasStarted = true;

    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    if (reduceMotion) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _completeSplash();
        }
      });

      return;
    }

    _prepareAssets();
  }

  Future<void> _prepareAssets() async {
    await Future.wait([
      precacheImage(const AssetImage(AppAssets.splashMoon), context),

      precacheImage(const AssetImage(AppAssets.splashClouds), context),

      precacheImage(const AssetImage(AppAssets.splashCloudsLandscape), context),

      precacheImage(const AssetImage(AppAssets.logo), context),

      precacheImage(const AssetImage(AppAssets.background), context),
    ]);

    if (!mounted || _hasCompleted) return;

    _controller.forward();
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _completeSplash();
    }
  }

  void _completeSplash() {
    if (_hasCompleted || !mounted) return;

    _hasCompleted = true;

    _controller.stop();

    widget.onCompleted();
  }

  double _interval(
    double progress,
    double begin,
    double end, {
    Curve curve = Curves.easeInOutCubic,
  }) {
    return Interval(begin, end, curve: curve).transform(progress);
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleAnimationStatus);

    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Skip introduction',

      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _completeSplash,

        child: AnimatedBuilder(
          animation: _controller,

          builder: (context, child) {
            final progress = _controller.value;

            final entrance = _interval(
              progress,
              0.0,
              0.27,
              curve: Curves.easeOutCubic,
            );

            final logoEntrance = _interval(
              progress,
              0.06,
              0.32,
              curve: Curves.easeOutCubic,
            );

            final exit = _interval(progress, 0.55, 1.0);

            final backgroundFade = _interval(progress, 0.64, 1.0);

            final decorationFade = _interval(progress, 0.62, 0.96);

            return Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.hardEdge,

              children: [
                // Paper background
                Opacity(
                  opacity: 1 - backgroundFade,

                  child: ColoredBox(
                    color: AppColors.background,

                    child: Image.asset(
                      AppAssets.background,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),

                // Responsive clouds
                _buildClouds(
                  entrance: entrance,
                  exit: exit,
                  fade: decorationFade,
                ),

                // Moon and logo
                SafeArea(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final responsive = Responsive.fromConstraints(
                        constraints,
                      );

                      return Stack(
                        fit: StackFit.expand,
                        clipBehavior: Clip.none,

                        children: [
                          _buildMoon(
                            responsive: responsive,
                            entrance: entrance,
                            exit: exit,
                            fade: decorationFade,
                          ),

                          _buildLogo(
                            responsive: responsive,
                            entrance: logoEntrance,
                            exit: exit,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Moon illustration
  Widget _buildMoon({
    required Responsive responsive,
    required double entrance,
    required double exit,
    required double fade,
  }) {
    final moonWidth = responsive.moonWidth;

    final moonHeight = moonWidth * 0.75;

    final topPosition = responsive.height * 0.015;

    return Positioned(
      top: topPosition,

      left: (responsive.width - moonWidth) / 2,

      width: moonWidth,

      height: moonHeight,

      child: Opacity(
        opacity: entrance * (1 - fade),

        child: Transform.translate(
          offset: Offset(0, -22 * (1 - entrance) - (moonHeight * 0.85 * exit)),

          child: Image.asset(
            AppAssets.splashMoon,

            fit: BoxFit.contain,

            filterQuality: FilterQuality.high,

            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }

  // Responsive cloud illustration
  Widget _buildClouds({
    required double entrance,
    required double exit,
    required double fade,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        final isLandscape = width > height;

        final imagePath = isLandscape
            ? AppAssets.splashCloudsLandscape
            : AppAssets.splashClouds;

        // Original image aspect ratios
        final aspectRatio = isLandscape ? 2172 / 724 : 1448 / 1086;

        // Preserve the original image proportions
        final imageHeight = width / aspectRatio;

        // Control how much of the screen clouds occupy
        final maxVisibleHeight = isLandscape ? height * 0.48 : height * 0.42;

        final visibleHeight = math.min(imageHeight, maxVisibleHeight);

        // Move excess height below the screen
        final bottomOffset = visibleHeight - imageHeight;

        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.hardEdge,

          children: [
            Positioned(
              bottom: bottomOffset,
              left: 0,
              width: width,
              height: imageHeight,

              child: Opacity(
                opacity: entrance * (1 - fade),

                child: Transform.translate(
                  offset: Offset(
                    0,
                    35 * (1 - entrance) + (visibleHeight * exit),
                  ),

                  child: Image.asset(
                    imagePath,

                    fit: BoxFit.contain,

                    alignment: Alignment.topCenter,

                    filterQuality: FilterQuality.high,

                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Animated Dearly logo
  Widget _buildLogo({
    required Responsive responsive,
    required double entrance,
    required double exit,
  }) {
    final startWidth = responsive.splashLogoWidth;

    final endWidth = responsive.homeLogoWidth;

    final currentWidth = startWidth + (endWidth - startWidth) * exit;

    final startHeight = math.min(responsive.height * 0.18, startWidth * 0.34);

    final endHeight = responsive.homeLogoHeight;

    final currentHeight = startHeight + (endHeight - startHeight) * exit;

    final startTop = (responsive.height - startHeight) / 2;

    final endTop = responsive.homeLogoTop;

    final currentTop = startTop + (endTop - startTop) * exit;

    return Positioned(
      top: currentTop,

      left: (responsive.width - currentWidth) / 2,

      width: currentWidth,

      height: currentHeight,

      child: Opacity(
        opacity: entrance,

        child: Transform.scale(
          scale: 0.92 + (0.08 * entrance),

          child: Image.asset(
            AppAssets.logo,

            fit: BoxFit.contain,

            filterQuality: FilterQuality.high,

            semanticLabel: 'Dearly',
          ),
        ),
      ),
    );
  }
}

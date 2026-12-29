import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';

class EnvelopeWidget extends StatefulWidget {
  final bool isOpen;
  final double size;
  final VoidCallback onTap;

  const EnvelopeWidget({
    super.key,
    required this.isOpen,
    required this.size,
    required this.onTap,
  });

  @override
  State<EnvelopeWidget> createState() =>
      _EnvelopeWidgetState();
}

class _EnvelopeWidgetState extends State<EnvelopeWidget>
    with TickerProviderStateMixin {
  late final AnimationController _floatingController;
  late final AnimationController _openingController;

  late final Animation<double> _floatingAnimation;

  @override
  void initState() {
    super.initState();

    // Floating animation
    _floatingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );

    _floatingAnimation = Tween<double>(
      begin: -4,
      end: 4,
    ).animate(
      CurvedAnimation(
        parent: _floatingController,
        curve: Curves.easeInOutSine,
      ),
    );

    // Opening and closing animation
    _openingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
      reverseDuration: const Duration(milliseconds: 1500),
      value: widget.isOpen ? 1 : 0,
    );

    _openingController.addStatusListener(
      _handleAnimationStatus,
    );

    if (!widget.isOpen) {
      _floatingController.repeat(reverse: true);
    }
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed) {
      _floatingController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(
    covariant EnvelopeWidget oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isOpen != widget.isOpen) {
      if (widget.isOpen) {
        _floatingController.stop();
        _openingController.forward();
      } else {
        _openingController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _openingController.removeStatusListener(
      _handleAnimationStatus,
    );

    _floatingController.dispose();
    _openingController.dispose();

    super.dispose();
  }

  double _interval(
    double value,
    double begin,
    double end, {
    Curve curve = Curves.easeInOutCubic,
  }) {
    return Interval(
      begin,
      end,
      curve: curve,
    ).transform(value);
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;

    final reduceMotion =
        MediaQuery.disableAnimationsOf(context);

    return Semantics(
      button: true,
      label: widget.isOpen
          ? 'Close envelope'
          : 'Open envelope',

      child: GestureDetector(
        onTap: () {
          if (!_openingController.isAnimating) {
            widget.onTap();
          }
        },

        child: SizedBox(
          width: size,
          height: size,

          child: AnimatedBuilder(
            animation: Listenable.merge([
              _floatingController,
              _openingController,
            ]),

            builder: (context, child) {
              final progress = reduceMotion
                  ? (widget.isOpen ? 1.0 : 0.0)
                  : _openingController.value;

              // Gradually stop floating
              final settle = _interval(
                progress,
                0.0,
                0.18,
              );

              final floatingOffset = reduceMotion
                  ? 0.0
                  : _floatingAnimation.value *
                      (1 - settle);

              // Gentle press effect
              final press = _interval(
                progress,
                0.0,
                0.12,
              );

              final release = _interval(
                progress,
                0.12,
                0.32,
              );

              final scale =
                  1.0 - (press * 0.025) +
                      (release * 0.025);

              // Move envelope to opening position
              final movement = _interval(
                progress,
                0.12,
                0.48,
                curve: Curves.easeInOutSine,
              );

              final bottomOffset =
                  size * 0.14 * (1 - movement);

              // 3D flap rotation
              final flapProgress = _interval(
                progress,
                0.45,
                0.98,
                curve: Curves.easeInOutSine,
              );

              // Front pocket and wax seal transition
              final pocketProgress = _interval(
                progress,
                0.43,
                0.63,
                curve: Curves.easeInOut,
              );

              // Shadow animation
              final shadowOpacity =
                  0.16 - (movement * 0.04);

              return Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,

                children: [
                  // Soft envelope shadow
                  Positioned(
                    bottom:
                        bottomOffset + size * 0.018,

                    child: Opacity(
                      opacity: shadowOpacity,

                      child: Container(
                        width: size * 0.72,
                        height: size * 0.025,

                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(100),

                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.primary,
                              blurRadius: 18,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Envelope animation
                  Positioned(
                    bottom: bottomOffset,

                    child: Transform.translate(
                      offset: Offset(
                        0,
                        floatingOffset,
                      ),

                      child: Transform.scale(
                        scale: scale,
                        alignment: Alignment.bottomCenter,

                        child: SizedBox(
                          width: size,
                          height: size,

                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            clipBehavior: Clip.none,

                            children: [
                              // Closed envelope
                              if (pocketProgress < 1)
                                Opacity(
                                  opacity:
                                      1 - pocketProgress,

                                  child: Image.asset(
                                    AppAssets.envelopeClosed,
                                    width: size * 0.90,
                                    fit: BoxFit.contain,
                                    filterQuality:
                                        FilterQuality.high,
                                    excludeFromSemantics:
                                        true,
                                  ),
                                ),

                              // Open envelope body
                              if (pocketProgress > 0)
                                Opacity(
                                  opacity: pocketProgress,

                                  child: ClipRect(
                                    clipper:
                                        _EnvelopeBodyClipper(),

                                    child: Image.asset(
                                      AppAssets.envelopeOpen,
                                      width: size,
                                      height: size,
                                      fit: BoxFit.contain,
                                      filterQuality:
                                          FilterQuality.high,
                                      excludeFromSemantics:
                                          true,
                                    ),
                                  ),
                                ),

                              // 3D rotating flap
                              if (flapProgress > 0)
                                Transform(
                                  alignment:
                                      const Alignment(
                                    0,
                                    -0.166,
                                  ),

                                  transform:
                                      Matrix4.identity()
                                        ..setEntry(
                                          3,
                                          2,
                                          0.001,
                                        )
                                        ..rotateX(
                                          (math.pi / 2) *
                                              (1 -
                                                  flapProgress),
                                        ),

                                  child: ClipRect(
                                    clipper:
                                        _EnvelopeFlapClipper(),

                                    child: Image.asset(
                                      AppAssets.envelopeOpen,
                                      width: size,
                                      height: size,
                                      fit: BoxFit.contain,
                                      filterQuality:
                                          FilterQuality.high,
                                      excludeFromSemantics:
                                          true,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// Displays the lower body of the open envelope.
class _EnvelopeBodyClipper extends CustomClipper<Rect> {
  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(
      0,
      size.height * 0.417,
      size.width,
      size.height,
    );
  }

  @override
  bool shouldReclip(
    covariant _EnvelopeBodyClipper oldClipper,
  ) {
    return false;
  }
}

// Separates the upper flap for independent rotation.
class _EnvelopeFlapClipper extends CustomClipper<Rect> {
  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(
      0,
      0,
      size.width,
      size.height * 0.418,
    );
  }

  @override
  bool shouldReclip(
    covariant _EnvelopeFlapClipper oldClipper,
  ) {
    return false;
  }
}
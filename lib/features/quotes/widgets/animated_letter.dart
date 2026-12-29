import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import 'letter_widget.dart';

class AnimatedLetter extends StatelessWidget {
  final Animation<double> animation;
  final double size;
  final String quote;
  final String author;

  const AnimatedLetter({
    super.key,
    required this.animation,
    required this.size,
    required this.quote,
    required this.author,
  });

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
    return SizedBox(
      width: size,
      height: size,

      child: AnimatedBuilder(
        animation: animation,

        builder: (context, child) {
          final progress = animation.value;

          if (progress <= 0) {
            return const SizedBox.shrink();
          }

          // Paper starts emerging
          final emergence = _interval(
            progress,
            0.0,
            0.48,
            curve: Curves.easeInOutSine,
          );

          // Paper moves forward
          final expansion = _interval(
            progress,
            0.48,
            0.84,
            curve: Curves.easeInOutCubic,
          );

          // Quote and author appear
          final contentProgress = _interval(
            progress,
            0.76,
            1.0,
            curve: Curves.easeOut,
          );

          // Paper visibility
          final paperOpacity = _interval(
            progress,
            0.0,
            0.12,
          );

          // Letter dimensions
          final paperWidth =
              size * (0.40 + 0.40 * expansion);

          final paperHeight =
              paperWidth * (1436 / 1095);

          // Vertical movement
          final initialBottom = size * 0.98;

          final liftedBottom = size * 0.54;

          final finalBottom = size * 1.025;

          final bottomPosition =
              initialBottom +
              (liftedBottom - initialBottom) *
                  emergence +
              (finalBottom - liftedBottom) *
                  expansion;

          final topPosition =
              bottomPosition - paperHeight;

          // Gentle paper tilt
          final rotation =
              -0.075 * emergence * (1 - expansion);

          final horizontalOffset =
              size * 0.025 *
              emergence *
              (1 - expansion);

          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,

            children: [
              // Letter
              Positioned(
                top: topPosition,

                left:
                    (size - paperWidth) / 2 +
                    horizontalOffset,

                width: paperWidth,
                height: paperHeight,

                child: IgnorePointer(
                  ignoring: progress < 1,

                  child: Opacity(
                    opacity: paperOpacity,

                    child: Transform.rotate(
                      angle: rotation,

                      child: LetterWidget(
                        quote: quote,
                        author: author,
                        contentOpacity: contentProgress,
                      ),
                    ),
                  ),
                ),
              ),

              // Front pocket of the envelope
              if (progress < 0.48)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ClipPath(
                      clipper: _EnvelopePocketClipper(),

                      child: Image.asset(
                        AppAssets.envelopeOpen,
                        width: size,
                        height: size,
                        fit: BoxFit.contain,
                        filterQuality:
                            FilterQuality.high,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _EnvelopePocketClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final width = size.width;
    final height = size.height;

    return Path()
      ..moveTo(0, height * 0.35)

      ..lineTo(
        width * 0.091,
        height * 0.417,
      )

      ..lineTo(
        width * 0.44,
        height * 0.685,
      )

      ..lineTo(
        width * 0.56,
        height * 0.685,
      )

      ..lineTo(
        width * 0.91,
        height * 0.417,
      )

      ..lineTo(
        width,
        height * 0.35,
      )

      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();
  }

  @override
  bool shouldReclip(
    covariant _EnvelopePocketClipper oldClipper,
  ) {
    return false;
  }
}
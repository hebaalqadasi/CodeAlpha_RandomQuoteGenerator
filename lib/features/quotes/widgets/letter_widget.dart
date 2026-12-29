import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';

class LetterWidget extends StatelessWidget {
  final String quote;
  final String author;
  final double contentOpacity;

  const LetterWidget({
    super.key,
    required this.quote,
    required this.author,
    this.contentOpacity = 1,
  });

  double _quoteFontSize(double width) {
    if (quote.length <= 40) {
      return width * 0.105;
    }

    if (quote.length <= 80) {
      return width * 0.085;
    }

    if (quote.length <= 140) {
      return width * 0.073;
    }

    return width * 0.065;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        final fontSize = _quoteFontSize(
          width,
        ).clamp(18.0, 36.0).toDouble();

        return Stack(
          alignment: Alignment.center,

          children: [
            // Soft paper shadow
            Positioned(
              left: width * 0.055,
              right: width * 0.055,
              top: height * 0.045,
              bottom: height * 0.025,

              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),

                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(
                        alpha: 0.20,
                      ),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
              ),
            ),

            // Letter paper
            Positioned.fill(
              child: Image.asset(
                AppAssets.letterPaper,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
              ),
            ),

            // Letter content
            Positioned(
              top: height * 0.21,
              bottom: height * 0.21,
              left: width * 0.105,
              right: width * 0.105,

              child: Opacity(
                opacity: contentOpacity,

                child: Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),

                    child: Column(
                      mainAxisSize: MainAxisSize.min,

                      children: [
                        // Quote
                        Text(
                          quote,
                          textAlign: TextAlign.center,

                          style: textTheme.headlineMedium
                              ?.copyWith(
                            fontSize: fontSize,
                            height: 1.22,

                            fontStyle: FontStyle.italic,
                          ),
                        ),

                        SizedBox(
                          height: height * 0.045,
                        ),

                        // Golden divider
                        const _GoldenDivider(),

                        SizedBox(
                          height: height * 0.035,
                        ),

                        // Author name
                        Text(
                          author,
                          textAlign: TextAlign.center,

                          style: textTheme.titleMedium
                              ?.copyWith(
                            fontSize: (width * 0.064)
                                .clamp(16.0, 22.0)
                                .toDouble(),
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
    );
  }
}

class _GoldenDivider extends StatelessWidget {
  const _GoldenDivider();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 130,
      height: 18,

      child: CustomPaint(
        painter: _GoldenDividerPainter(),
      ),
    );
  }
}

class _GoldenDividerPainter extends CustomPainter {
  const _GoldenDividerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    final centerX = width / 2;
    final centerY = height / 2;

    final paint = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // Left decorative curve
    final leftPath = Path()
      ..moveTo(0, centerY)
      ..cubicTo(
        width * 0.12,
        centerY - 5,
        width * 0.26,
        centerY + 5,
        width * 0.39,
        centerY,
      )
      ..cubicTo(
        width * 0.43,
        centerY - 6,
        width * 0.47,
        centerY - 4,
        width * 0.46,
        centerY,
      );

    canvas.drawPath(leftPath, paint);

    // Right decorative curve
    canvas.save();

    canvas.translate(width, 0);
    canvas.scale(-1, 1);

    canvas.drawPath(leftPath, paint);

    canvas.restore();

    // Center diamond
    final diamond = Path()
      ..moveTo(centerX, centerY - 4)
      ..lineTo(centerX + 3, centerY)
      ..lineTo(centerX, centerY + 4)
      ..lineTo(centerX - 3, centerY)
      ..close();

    final fillPaint = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawPath(diamond, fillPaint);
  }

  @override
  bool shouldRepaint(
    covariant _GoldenDividerPainter oldDelegate,
  ) {
    return false;
  }
}
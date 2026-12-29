import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../widgets/animated_letter.dart';
import '../widgets/envelope_widget.dart';
import '../widgets/new_quote_button.dart';

class QuoteScreen extends StatefulWidget {
  const QuoteScreen({super.key});

  @override
  State<QuoteScreen> createState() => _QuoteScreenState();
}

class _QuoteScreenState extends State<QuoteScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _letterController;

  bool _isOpen = false;
  bool _isAnimating = false;

  // Temporary preview data
  static const String _quote =
      'Know your own happiness.';

  static const String _author = 'Jane Austen';

  @override
  void initState() {
    super.initState();

    _letterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
      reverseDuration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void dispose() {
    _letterController.dispose();

    super.dispose();
  }

  Future<void> _toggleEnvelope() async {
    if (_isAnimating) return;

    final reduceMotion =
        MediaQuery.disableAnimationsOf(context);

    setState(() {
      _isAnimating = true;
    });

    try {
      if (!_isOpen) {
        await _openEnvelope(reduceMotion);
      } else {
        await _closeEnvelope(reduceMotion);
      }
    } on TickerCanceled {
      return;
    } finally {
      if (mounted) {
        setState(() {
          _isAnimating = false;
        });
      }
    }
  }

  Future<void> _openEnvelope(
    bool reduceMotion,
  ) async {
    setState(() {
      _isOpen = true;
    });

    if (reduceMotion) {
      _letterController.value = 1;
      return;
    }

    // Wait for envelope opening
    await Future.delayed(
      const Duration(milliseconds: 1800),
    );

    if (!mounted) return;

    // Small pause before revealing the letter
    await Future.delayed(
      const Duration(milliseconds: 150),
    );

    if (!mounted) return;

    await _letterController.forward().orCancel;
  }

  Future<void> _closeEnvelope(
    bool reduceMotion,
  ) async {
    if (reduceMotion) {
      _letterController.value = 0;
    } else {
      await _letterController.reverse().orCancel;
    }

    if (!mounted) return;

    setState(() {
      _isOpen = false;
    });

    if (!reduceMotion) {
      await Future.delayed(
        const Duration(milliseconds: 1500),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,

        children: [
          // Paper background
          Image.asset(
            AppAssets.background,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 520,
                ),

                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final height = constraints.maxHeight;

                    return Column(
                      children: [
                        SizedBox(
                          height: height * 0.025,
                        ),

                        // Dearly logo
                        SizedBox(
                          height: height * 0.15,

                          child: Image.asset(
                            AppAssets.logo,
                            width: width * 0.75,
                            fit: BoxFit.contain,
                            filterQuality:
                                FilterQuality.high,
                            semanticLabel: 'Dearly',
                          ),
                        ),

                        // Main content
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, box) {
                              final size = math.min(
                                box.maxWidth,
                                box.maxHeight * 0.89,
                              );

                              return Stack(
                                alignment: Alignment.center,
                                clipBehavior: Clip.none,
                                fit: StackFit.expand,

                                children: [
                                  // Welcome message
                                  Positioned(
                                    top: box.maxHeight * 0.055,
                                    left: 12,
                                    right: 12,

                                    child: AnimatedSlide(
                                      duration:
                                          const Duration(
                                        milliseconds: 400,
                                      ),

                                      curve: Curves.easeInOut,

                                      offset: _isOpen
                                          ? const Offset(
                                              0,
                                              -0.3,
                                            )
                                          : Offset.zero,

                                      child: AnimatedOpacity(
                                        duration:
                                            const Duration(
                                          milliseconds: 350,
                                        ),

                                        opacity: _isOpen
                                            ? 0
                                            : 1,

                                        child: Text(
                                          'You’ve got a letter.',

                                          textAlign:
                                              TextAlign.center,

                                          style: textTheme
                                              .titleLarge,
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Envelope
                                  Center(
                                    child: EnvelopeWidget(
                                      isOpen: _isOpen,
                                      size: size,
                                      onTap: _toggleEnvelope,
                                    ),
                                  ),

                                  // Animated letter
                                  Center(
                                    child: AnimatedLetter(
                                      animation:
                                          _letterController,
                                      size: size,
                                      quote: _quote,
                                      author: _author,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),

                        // Main button
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: width * 0.06,
                          ),

                          child: NewQuoteButton(
                            onPressed: _isAnimating
                                ? null
                                : _toggleEnvelope,
                          ),
                        ),

                        SizedBox(
                          height: height * 0.045,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../widgets/envelope_widget.dart';
import '../widgets/new_quote_button.dart';

class QuoteScreen extends StatefulWidget {
  const QuoteScreen({super.key});

  @override
  State<QuoteScreen> createState() => _QuoteScreenState();
}

class _QuoteScreenState extends State<QuoteScreen> {
  bool _isOpen = false;
  bool _isAnimating = false;

  Future<void> _toggleEnvelope() async {
    if (_isAnimating) return;

    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    setState(() {
      _isAnimating = true;
      _isOpen = !_isOpen;
    });

    if (!reduceMotion) {
      await Future.delayed(Duration(milliseconds: _isOpen ? 1800 : 1500));
    }

    if (!mounted) return;

    setState(() {
      _isAnimating = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,

        children: [
          // Background
          Image.asset(
            AppAssets.background,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),

                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final height = constraints.maxHeight;

                    return Column(
                      children: [
                        SizedBox(height: height * 0.025),

                        // Dearly logo
                        SizedBox(
                          height: height * 0.15,

                          child: Image.asset(
                            AppAssets.logo,
                            width: width * 0.75,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                            semanticLabel: 'Dearly',
                          ),
                        ),

                        // Main content
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, box) {
                              final size = math.min(
                                box.maxWidth,
                                box.maxHeight * 0.92,
                              );

                              return Stack(
                                alignment: Alignment.center,
                                fit: StackFit.expand,

                                children: [
                                  // Welcome message
                                  Positioned(
                                    top: box.maxHeight * 0.055,
                                    left: 12,
                                    right: 12,

                                    child: AnimatedSlide(
                                      duration: const Duration(
                                        milliseconds: 400,
                                      ),

                                      curve: Curves.easeInOut,

                                      offset: _isOpen
                                          ? const Offset(0, -0.3)
                                          : Offset.zero,

                                      child: AnimatedOpacity(
                                        duration: const Duration(
                                          milliseconds: 350,
                                        ),

                                        opacity: _isOpen ? 0 : 1,

                                        child: const Text(
                                          'You’ve got a letter.',
                                          textAlign: TextAlign.center,

                                          style: TextStyle(
                                            fontFamily: 'serif',
                                            fontSize: 24,
                                            fontStyle: FontStyle.italic,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Animated envelope
                                  Center(
                                    child: EnvelopeWidget(
                                      isOpen: _isOpen,
                                      size: size,
                                      onTap: _toggleEnvelope,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),

                        // New quote button
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: width * 0.06,
                          ),

                          child: NewQuoteButton(
                            onPressed: _isAnimating ? null : _toggleEnvelope,
                          ),
                        ),

                        SizedBox(height: height * 0.045),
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

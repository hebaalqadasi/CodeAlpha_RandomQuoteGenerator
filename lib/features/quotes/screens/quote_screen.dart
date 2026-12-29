import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../widgets/new_quote_button.dart';

class QuoteScreen extends StatefulWidget {
  const QuoteScreen({super.key});

  @override
  State<QuoteScreen> createState() => _QuoteScreenState();
}

class _QuoteScreenState extends State<QuoteScreen> {
  bool _isOpen = false;

  void _toggleEnvelope() {
    setState(() {
      _isOpen = !_isOpen;
    });
  }

  @override
  Widget build(BuildContext context) {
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
                            semanticLabel: 'Dearly',
                          ),
                        ),

                        // Envelope area
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, box) {
                              final size = math.min(
                                box.maxWidth,
                                box.maxHeight * 0.92,
                              );

                              return SizedBox.expand(
                                child: Stack(
                                  alignment: Alignment.center,

                                  children: [
                                    // Welcome message
                                    Positioned(
                                      top: box.maxHeight * 0.055,
                                      left: 12,
                                      right: 12,

                                      child: AnimatedOpacity(
                                        opacity: _isOpen ? 0 : 1,

                                        duration: const Duration(
                                          milliseconds: 300,
                                        ),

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

                                    // Envelope
                                    GestureDetector(
                                      onTap: _toggleEnvelope,

                                      child: SizedBox(
                                        width: size,
                                        height: size,

                                        child: Stack(
                                          alignment: Alignment.bottomCenter,

                                          children: [
                                            // Closed envelope
                                            AnimatedOpacity(
                                              opacity: _isOpen ? 0 : 1,

                                              duration: const Duration(
                                                milliseconds: 450,
                                              ),

                                              child: Image.asset(
                                                AppAssets.envelopeClosed,
                                                width: size * 0.91,
                                                fit: BoxFit.contain,
                                                excludeFromSemantics: true,
                                              ),
                                            ),

                                            // Open envelope
                                            AnimatedOpacity(
                                              opacity: _isOpen ? 1 : 0,

                                              duration: const Duration(
                                                milliseconds: 450,
                                              ),

                                              child: Image.asset(
                                                AppAssets.envelopeOpen,
                                                width: size,
                                                fit: BoxFit.contain,
                                                excludeFromSemantics: true,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),

                        // New quote button
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: width * 0.06,
                          ),

                          child: NewQuoteButton(onPressed: _toggleEnvelope),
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

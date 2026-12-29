import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../splash/widgets/splash_overlay.dart';
import '../models/quote_model.dart';
import '../services/quote_service.dart';
import '../widgets/animated_letter.dart';
import '../widgets/envelope_widget.dart';
import '../widgets/new_quote_button.dart';

class QuoteScreen extends StatefulWidget {
  final QuoteService? quoteService;
  final bool showSplash;

  const QuoteScreen({super.key, this.quoteService, this.showSplash = true});

  @override
  State<QuoteScreen> createState() => _QuoteScreenState();
}

class _QuoteScreenState extends State<QuoteScreen>
    with TickerProviderStateMixin {
  late final QuoteService _quoteService;

  late final AnimationController _letterController;

  late final AnimationController _dismissController;

  QuoteModel? _currentQuote;

  bool _isOpen = false;
  bool _isAnimating = false;
  bool _isLoading = true;

  bool _showSplash = true;
  bool _firstLetterStarted = false;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _showSplash = widget.showSplash;

    _quoteService = widget.quoteService ?? QuoteService();

    _letterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _dismissController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initializeQuotes();
      }
    });
  }

  @override
  void dispose() {
    _letterController.dispose();
    _dismissController.dispose();

    super.dispose();
  }

  // Load quotes while the splash is running
  Future<void> _initializeQuotes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _quoteService.loadQuotes();

      if (!mounted) return;

      final firstQuote = _quoteService.getNextQuote();

      setState(() {
        _currentQuote = firstQuote;
        _isLoading = false;
      });

      await _startFirstLetterIfReady();
    } on TickerCanceled {
      return;
    } catch (error) {
      debugPrint('Failed to load quotes: $error');

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isAnimating = false;

        _errorMessage = 'Your letters could not be loaded.\nPlease try again.';
      });
    }
  }

  // Called when the splash finishes or is skipped
  void _onSplashCompleted() {
    if (!mounted || !_showSplash) return;

    setState(() {
      _showSplash = false;
    });

    _startFirstLetterIfReady();
  }

  // Wait until both the data and splash are ready
  Future<void> _startFirstLetterIfReady() async {
    if (!mounted ||
        _showSplash ||
        _isLoading ||
        _currentQuote == null ||
        _firstLetterStarted) {
      return;
    }

    _firstLetterStarted = true;

    setState(() {
      _isAnimating = true;
    });

    try {
      await _openFirstLetter();
    } on TickerCanceled {
      return;
    }
  }

  // Automatically reveal the first quote
  Future<void> _openFirstLetter() async {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    if (reduceMotion) {
      _letterController.value = 1;

      setState(() {
        _isOpen = true;
        _isAnimating = false;
      });

      return;
    }

    // Brief pause before opening
    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;

    setState(() {
      _isOpen = true;
    });

    // Wait for the envelope animation
    await Future.delayed(const Duration(milliseconds: 1950));

    if (!mounted) return;

    // Reveal the letter
    await _letterController.forward(from: 0).orCancel;

    if (!mounted) return;

    setState(() {
      _isAnimating = false;
    });
  }

  // Display a different quote
  Future<void> _showNextQuote() async {
    if (_isAnimating ||
        _isLoading ||
        _showSplash ||
        !_quoteService.canChangeQuote) {
      return;
    }

    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    setState(() {
      _isAnimating = true;
    });

    try {
      if (reduceMotion) {
        setState(() {
          _currentQuote = _quoteService.getNextQuote();
        });

        return;
      }

      // Dismiss the current letter
      await _dismissController.forward(from: 0).orCancel;

      if (!mounted) return;

      _letterController.reset();
      _dismissController.reset();

      setState(() {
        _currentQuote = _quoteService.getNextQuote();
      });

      await Future.delayed(const Duration(milliseconds: 100));

      if (!mounted) return;

      _letterController.duration = const Duration(milliseconds: 1050);

      await _letterController.forward(from: 0).orCancel;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,

        children: [
          // Main background
          Image.asset(
            AppAssets.background,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),

          // Home screen
          ExcludeSemantics(
            excluding: _showSplash,

            child: IgnorePointer(
              ignoring: _showSplash,

              child: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),

                    child: _errorMessage != null
                        ? _buildErrorState()
                        : _buildContent(),
                  ),
                ),
              ),
            ),
          ),

          // Splash screen overlay
          if (_showSplash) SplashOverlay(onCompleted: _onSplashCompleted),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        return Column(
          children: [
            SizedBox(height: height * 0.025),

            // Home logo
            SizedBox(
              height: height * 0.15,

              child: Opacity(
                opacity: _showSplash ? 0 : 1,

                child: Image.asset(
                  AppAssets.logo,
                  width: width * 0.75,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  semanticLabel: 'Dearly',
                ),
              ),
            ),

            // Main content
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  final size = math.min(box.maxWidth, box.maxHeight * 0.89);

                  return Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    fit: StackFit.expand,

                    children: [
                      _buildWelcomeMessage(box),

                      // Envelope
                      Center(
                        child: ExcludeSemantics(
                          child: IgnorePointer(
                            child: EnvelopeWidget(
                              isOpen: _isOpen,
                              size: size,
                              onTap: () {},
                            ),
                          ),
                        ),
                      ),

                      // Animated letter
                      if (_currentQuote != null)
                        Center(child: _buildAnimatedLetter(size)),
                    ],
                  );
                },
              ),
            ),

            // New quote button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.06),

              child: NewQuoteButton(
                onPressed:
                    _isAnimating ||
                        _isLoading ||
                        _showSplash ||
                        !_quoteService.canChangeQuote
                    ? null
                    : _showNextQuote,
              ),
            ),

            SizedBox(height: height * 0.045),
          ],
        );
      },
    );
  }

  Widget _buildWelcomeMessage(BoxConstraints box) {
    return Positioned(
      top: box.maxHeight * 0.055,
      left: 12,
      right: 12,

      child: AnimatedSlide(
        duration: const Duration(milliseconds: 400),

        curve: Curves.easeInOut,

        offset: _isOpen ? const Offset(0, -0.3) : Offset.zero,

        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 350),

          opacity: _isOpen ? 0 : 1,

          child: Text(
            'You’ve got a letter.',

            textAlign: TextAlign.center,

            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedLetter(double size) {
    final quote = _currentQuote!;

    return AnimatedBuilder(
      animation: _dismissController,

      child: AnimatedLetter(
        key: ValueKey(quote.id),
        animation: _letterController,
        size: size,
        quote: quote.text,
        author: quote.author,
      ),

      builder: (context, child) {
        final progress = Curves.easeInOutCubic.transform(
          _dismissController.value,
        );

        return IgnorePointer(
          ignoring: _isAnimating,

          child: Opacity(
            opacity: 1 - progress,

            child: Transform.translate(
              offset: Offset(-size * 0.08 * progress, -size * 0.20 * progress),

              child: Transform.rotate(
                angle: -0.10 * progress,

                child: Transform.scale(
                  scale: 1 - (0.08 * progress),

                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),

      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          Image.asset(AppAssets.logo, width: 230),

          const SizedBox(height: 50),

          const Icon(
            Icons.mark_email_unread_outlined,
            color: AppColors.primary,
            size: 64,
          ),

          const SizedBox(height: 24),

          Text(
            _errorMessage!,

            textAlign: TextAlign.center,

            style: Theme.of(context).textTheme.bodyLarge,
          ),

          const SizedBox(height: 24),

          FilledButton.icon(
            onPressed: _initializeQuotes,

            icon: const Icon(Icons.refresh),

            label: const Text('Try Again'),

            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,

              foregroundColor: AppColors.white,

              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
            ),
          ),
        ],
      ),
    );
  }
}

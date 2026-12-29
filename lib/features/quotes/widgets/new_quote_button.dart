import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import 'winged_envelope_icon.dart';

class NewQuoteButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const NewQuoteButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),

      opacity: onPressed == null ? 0.65 : 1,

      child: Container(
        width: double.infinity,

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),

          gradient: const LinearGradient(
            colors: [
              Color(0xFF49203E),
              Color(0xFF592B50),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),

          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(
                alpha: 0.18,
              ),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),

        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(50),

          child: InkWell(
            onTap: onPressed,

            borderRadius: BorderRadius.circular(50),

            splashColor: Colors.white.withValues(
              alpha: 0.12,
            ),

            highlightColor: Colors.white.withValues(
              alpha: 0.06,
            ),

            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 13,
                horizontal: 20,
              ),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [
                  const WingedEnvelopeIcon(
                    size: 40,
                  ),

                  const SizedBox(width: 13),

                  Flexible(
                    child: Text(
                      'New Quote',
                      textAlign: TextAlign.center,
                      style: textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class NewQuoteButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const NewQuoteButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),

        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),

        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),

      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(50),

        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(50),

          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [
                Icon(
                  Icons.forward_to_inbox_outlined,
                  color: AppColors.white,
                  size: 26,
                ),

                SizedBox(width: 14),

                Flexible(
                  child: Text(
                    'New Quote',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 21,
                      fontWeight: FontWeight.w500,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

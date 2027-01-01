// Member 4 (Task 4) | Screen 16 | Widgets p. 27 (L21) | Mark a job as completed.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

//_________________________IMPORTS_________________________


class SuccessButton extends StatelessWidget
{
  //Button Information
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;

  //Constructor
  const SuccessButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context)
  {
    return SizedBox(
      width: double.infinity,

      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,

        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.success,
        ),

        //Loading or Button Text
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: AppColors.success,
                  strokeWidth: 2,
                ),
              )
            : Text(text),
      ),
    );
  }
}

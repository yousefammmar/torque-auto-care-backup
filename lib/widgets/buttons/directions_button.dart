// Member 4 (Task 4) | Screen 15 | Widgets p. 26 (L23) | Open directions to the customer.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

//_________________________IMPORTS_________________________


class DirectionsButton extends StatelessWidget
{
  //Button Action
  final VoidCallback? onPressed;

  //Constructor
  const DirectionsButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context)
  {
    return ElevatedButton.icon(
      onPressed: onPressed,

      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.ink,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        textStyle: AppTextStyles.label,
      ),

      icon: const Icon(Icons.near_me_outlined, size: 18),
      label: const Text('Directions'),
    );
  }
}

// Joanne (Task 2) | Screens 4, 17 | Widgets pp. 15, 28 (L33) | Confirmation icon, title and message. | Shared with Member 4

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

//_________________________IMPORTS_________________________


class SuccessHeader extends StatelessWidget
{
  //Header Information
  final String title;
  final String message;

  //Constructor
  const SuccessHeader({
    super.key,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context)
  {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //Success Icon
        const CircleAvatar(
          radius: 31,
          backgroundColor: AppColors.lightGreen,
          child: Icon(
            Icons.check,
            color: AppColors.success,
            size: 32,
          ),
        ),

        const SizedBox(height: 20),

        //Title
        Text(title, style: AppTextStyles.heading),

        const SizedBox(height: 6),

        //Message
        Text(message, style: AppTextStyles.description),
      ],
    );
  }
}

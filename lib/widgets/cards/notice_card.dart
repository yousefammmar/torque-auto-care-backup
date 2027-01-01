// Joanne (Task 2) | Screen 2 | Widgets pp. 12–13 (L32) | Appointment confirmation notice.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

//_________________________IMPORTS_________________________


class NoticeCard extends StatelessWidget
{
  //Notice Message
  final String text;

  //Constructor
  const NoticeCard({super.key, required this.text});

  @override
  Widget build(BuildContext context)
  {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Row(
          children: [
            //Notice Icon
            const Icon(
              Icons.error_outline,
              color: AppColors.primary,
              size: 20,
            ),

            const SizedBox(width: 12),

            //Notice Text
            Expanded(
              child: Text(text, style: AppTextStyles.description),
            ),
          ],
        ),
      ),
    );
  }
}

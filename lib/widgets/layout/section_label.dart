// Joanne (Task 2) | Screens 2, 5–7, 9, 11, 14, 17–19 | Widgets pp. 12–13, 16–18, 20, 22, 25, 28–30 (L4, L40) | Section headings and day labels for job history. | Shared with Yousef, Member 3, Member 4

import 'package:flutter/material.dart';

import '../../core/theme/app_text_styles.dart';

//_________________________IMPORTS_________________________


class SectionLabel extends StatelessWidget
{
  //Label Information
  final String text;
  final Color color;

  //Constructor
  const SectionLabel({
    super.key,
    required this.text,
    this.color = const Color(0xFF555B66),
  });

  @override
  Widget build(BuildContext context)
  {
    return Text(
      text.toUpperCase(),
      style: AppTextStyles.label.copyWith(
        fontSize: 13,
        letterSpacing: 0.6,
        color: color,
      ),
    );
  }
}

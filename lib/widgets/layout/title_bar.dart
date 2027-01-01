// Joanne (Task 2) | Screens 2, 6, 9, 11, 15–16, 21 | Widgets pp. 12–13, 17, 20, 22, 26–27, 32 (L2) | Centred title, back button and optional status. | Shared with Yousef, Member 3, Member 4

import 'package:flutter/material.dart';

import '../../core/theme/app_text_styles.dart';
import '../buttons/round_back_button.dart';
import '../status_chip.dart';

//_________________________IMPORTS_________________________


class TitleBar extends StatelessWidget
{
  //Title Information
  final String title;
  final String? status;
  final VoidCallback? onBack;

  //Constructor
  const TitleBar({
    super.key,
    required this.title,
    this.status,
    this.onBack,
  });

  @override
  Widget build(BuildContext context)
  {
    return SizedBox(
      height: 48,

      child: NavigationToolbar(
        //Back Button
        leading: Center(
          widthFactor: 1,
          child: RoundBackButton(onPressed: onBack),
        ),

        //Page Title
        middle: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.title.copyWith(fontSize: 17),
        ),

        //Request Status
        trailing: status == null ? null : Center(
          widthFactor: 1,
          child: StatusChip(status: status!),
        ),

        middleSpacing: 10,
      ),
    );
  }
}

// Joanne (Task 2) | Screens 2, 6, 9, 11, 15–16, 21 | Widgets pp. 12–13, 17, 20, 22, 26–27, 32 (L1) | Circular back control for detail and form pages. | Shared with Yousef, Member 3, Member 4

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'round_icon_button.dart';

//_________________________IMPORTS_________________________


class RoundBackButton extends StatelessWidget
{
  //Custom Back Action
  final VoidCallback? onPressed;

  //Constructor
  const RoundBackButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context)
  {
    return RoundIconButton(
      icon: Icons.chevron_left,
      tooltip: 'Back',
      backgroundColor: AppColors.white,
      iconColor: AppColors.ink,
      iconSize: 26,
      onPressed: onPressed ?? () => Navigator.maybePop(context),
    );
  }


  // اذا الصفحة مفتوحة جوا التاب مش فوقه
  // بنبعث onPressed عشان نرجع للقائمة
  // غير هيك بنرجع للصفحة اللي قبلها بشكل طبيعي
}

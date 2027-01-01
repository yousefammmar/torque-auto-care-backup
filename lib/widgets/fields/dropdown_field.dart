// Joanne (Task 2) | Screen 2 | Widgets pp. 12–13 (L17) | Preferred date and time selectors.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

//_________________________IMPORTS_________________________


class DropdownField extends StatelessWidget
{
  //Field Information
  final String label;
  final String hint;
  final String? value;
  final IconData? icon;
  final VoidCallback? onTap;

  //Constructor
  const DropdownField({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context)
  {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //Label
        Text(label, style: AppTextStyles.label),

        const SizedBox(height: 8),

        //Selected Value
        Card(
          clipBehavior: Clip.antiAlias,

          child: InkWell(
            onTap: onTap,

            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 17,
              ),

              child: Row(
                children: [
                  if(icon != null) ...[
                    Icon(icon, size: 18),
                    const SizedBox(width: 8),
                  ],

                  Expanded(
                    child: Text(
                      value ?? hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: value == null
                          ? AppTextStyles.hint
                          : AppTextStyles.label,
                    ),
                  ),

                  const Icon(
                    Icons.keyboard_arrow_down,
                    size: 20,
                    color: AppColors.ink,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

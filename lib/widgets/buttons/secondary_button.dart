// Joanne (Task 2) | Screen 4 | Widgets p. 15 (L22) | Return to Services after a request is sent.

import 'package:flutter/material.dart';

//_________________________IMPORTS_________________________


class SecondaryButton extends StatelessWidget
{
  //Button Information
  final String text;
  final VoidCallback? onPressed;

  //Constructor
  const SecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context)
  {
    //The white design comes from the app theme
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        child: Text(text),
      ),
    );
  }
}

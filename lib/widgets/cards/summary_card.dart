// Joanne (Task 2) | Screens 4, 17 | Widgets pp. 15, 28 (L13) | Booking confirmation and completed job summaries. | Shared with Member 4

import 'package:flutter/material.dart';

import '../../core/theme/app_text_styles.dart';

//_________________________IMPORTS_________________________


class SummaryCard extends StatelessWidget
{
  //Labels and Values
  final Map<String, String> rows;

  //Constructor
  const SummaryCard({super.key, required this.rows});

  @override
  Widget build(BuildContext context)
  {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),

        child: Column(
          children: [
            for(final row in rows.entries) ...[
              //Divider Between Rows
              if(row.key != rows.keys.first) const Divider(height: 1),

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 13),

                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //Label
                    SizedBox(
                      width: 84,
                      child: Text(
                        row.key,
                        style: AppTextStyles.small.copyWith(fontSize: 13),
                      ),
                    ),

                    //Value
                    Expanded(
                      child: Text(
                        row.value,
                        style: AppTextStyles.title.copyWith(fontSize: 15),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

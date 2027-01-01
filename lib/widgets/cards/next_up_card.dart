// Member 4 (Task 4) | Screen 14 | Widgets p. 25 (L35) | First job of the day with an open-job button.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/service_request.dart';
import '../buttons/round_icon_button.dart';
import '../layout/section_label.dart';
import '../status_chip.dart';

//_________________________IMPORTS_________________________


class NextUpCard extends StatelessWidget
{
  //Job Information
  final ServiceRequest job;
  final VoidCallback onOpen;

  //Constructor
  const NextUpCard({
    super.key,
    required this.job,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context)
  {
    return Card(
      color: AppColors.ink,
      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: onOpen,

        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //Label and Status
              Row(
                children: [
                  const Expanded(
                    child: SectionLabel(
                      text: 'Next up',
                      color: Color(0xFFF0B594),
                    ),
                  ),
                  StatusChip(status: job.status.value),
                ],
              ),

              const SizedBox(height: 16),

              //Service Name
              Text(
                job.serviceName,
                style: AppTextStyles.heading.copyWith(
                  color: AppColors.white,
                ),
              ),

              const SizedBox(height: 4),

              //Vehicle and Plate
              Text(
                '${job.vehicle.shortName} · ${job.vehicle.plate}',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.lightGrey,
                ),
              ),

              const SizedBox(height: 14),

              //Address and Open Job
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.lightGrey,
                    size: 20,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(
                      job.address.fullAddress,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  RoundIconButton(
                    icon: Icons.arrow_forward,
                    tooltip: 'Open job',
                    backgroundColor: AppColors.primary,
                    iconColor: AppColors.white,
                    onPressed: onOpen,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

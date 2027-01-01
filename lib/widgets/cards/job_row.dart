// Member 4 (Task 4) | Screens 14, 17–18 | Widgets pp. 25, 28–29 (L9) | Later jobs, the next job and completed history entries.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/service_request.dart';
import '../service_icon_tile.dart';
import '../status_chip.dart';

//_________________________IMPORTS_________________________


class JobRow extends StatelessWidget
{
  //Job Information
  final ServiceRequest job;
  final VoidCallback? onTap;

  //Show Appointment Time for Upcoming Jobs
  final bool showTime;

  //Constructor
  const JobRow({
    super.key,
    required this.job,
    this.onTap,
    this.showTime = false,
  });

  @override
  Widget build(BuildContext context)
  {
    //Finish Time for Completed Jobs
    final finished = job.completedAt?.toDate();

    //Time Next to the Vehicle
    final time = finished != null
        ? DateFormatter.eventTime(finished)
        : showTime
            ? DateFormatter.appointmentTime(job.preferredAt.toDate())
            : null;

    return Card(
      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: onTap,

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Row(
            children: [
              //Service Icon
              ServiceIconTile(icon: job.serviceIcon),

              const SizedBox(width: 14),

              //Job Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //Service Name
                    Text(job.serviceName, style: AppTextStyles.title),

                    const SizedBox(height: 3),

                    //Vehicle and Time
                    Text(
                      time == null
                          ? job.vehicle.shortName
                          : '${job.vehicle.shortName} · $time',
                      style: AppTextStyles.small,
                    ),

                    //Job Area
                    if(finished == null) ...[
                      const SizedBox(height: 4),

                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 15,
                            color: Color(0xFF555B66),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              job.address.area.isEmpty
                                  ? job.address.fullAddress
                                  : job.address.area,
                              style: AppTextStyles.small,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 8),

              //Open Job or Completed Status
              if(finished == null)
                const Icon(Icons.chevron_right, color: AppColors.toggleGrey)
              else
                StatusChip(status: job.status.value),
            ],
          ),
        ),
      ),
    );
  }


  // اذا الشغل لسا ما خلص بنعرض المنطقة والسهم
  // واذا خلص بنعرض وقت الانتهاء وحالة الطلب
  // عشان هيك بنستخدم نفس السطر بالهيستوري
}

// Joanne (Task 2) | Screens 5, 8, 10 | Widgets pp. 16, 19, 21 (L9) | Request summaries for the customer and manager. | Shared with Member 3

import 'package:flutter/material.dart';

import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/service_request.dart';
import '../service_icon_tile.dart';
import '../status_chip.dart';

//_________________________IMPORTS_________________________


class RequestCard extends StatelessWidget
{
  //Request Information
  final ServiceRequest request;
  final VoidCallback onTap;

  //Manager Card Shows the Customer and Mechanic
  final bool isManager;

  //Constructor
  const RequestCard({
    super.key,
    required this.request,
    required this.onTap,
    this.isManager = false,
  });

  @override
  Widget build(BuildContext context)
  {
    //Appointment Date
    final date = DateFormatter.shortDate(request.preferredAt.toDate());

    //Request Details
    final details = isManager
        ? '${request.customerName} · ${request.vehicle.shortName}'
        : '$date · ${request.mechanicName ?? 'Waiting for a mechanic'}';

    return Card(
      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: onTap,

        child: Padding(
          padding: const EdgeInsets.all(14),

          child: Column(
            children: [
              Row(
                children: [
                  //Service Icon
                  ServiceIconTile(icon: request.serviceIcon),

                  const SizedBox(width: 12),

                  //Service Name and Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(request.serviceName, style: AppTextStyles.title),
                        const SizedBox(height: 3),
                        Text(details, style: AppTextStyles.small),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  //Request Status
                  StatusChip(status: request.status.value),
                ],
              ),

              //Assigned Mechanic and Appointment Date
              if(isManager) ...[
                const Divider(height: 24),

                Row(
                  children: [
                    const Icon(
                      Icons.person_outline,
                      size: 18,
                      color: Color(0xFF555B66),
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: Text(
                        request.mechanicName ?? 'Not assigned yet',
                        style: AppTextStyles.small,
                      ),
                    ),

                    Text(date, style: AppTextStyles.small),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }


  // نفس الكارد بنستخدمه للكستمر والمانجر
  // الكستمر بشوف الموعد واسم الميكانيكي
  // والمانجر بشوف اسم الكستمر والسيارة
  // وتحتهم سطر زيادة فيه الميكانيكي والموعد
}

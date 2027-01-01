// Joanne (Task 2) | Screen 1 | Widgets p. 11 (L7) | Bookable service with icon and estimated duration.

import 'package:flutter/material.dart';

import '../../core/theme/app_text_styles.dart';
import '../../models/service.dart';
import '../service_icon_tile.dart';

//_________________________IMPORTS_________________________


class ServiceCard extends StatelessWidget
{
  //Service Information
  final Service service;
  final VoidCallback onTap;

  //Constructor
  const ServiceCard({
    super.key,
    required this.service,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context)
  {
    return Card(
      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: onTap,

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //Service Icon
              ServiceIconTile(icon: service.icon),

              const Spacer(),

              //Service Name
              Text(
                service.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.title,
              ),

              const SizedBox(height: 2),

              //Estimated Duration
              Text(
                service.durationLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.small,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

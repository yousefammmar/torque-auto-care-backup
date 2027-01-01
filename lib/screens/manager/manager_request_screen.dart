// Member 3 (Task 3) | Screen 11 | Widgets p. 22 | Firebase p. 10 | View an in-progress request, assigned mechanic and timeline.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/service_request.dart';
import '../../services/request_service.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/cards/person_card.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/layout/section_label.dart';
import '../../widgets/layout/title_bar.dart';
import '../../widgets/progress_timeline.dart';

//_________________________IMPORTS_________________________


class ManagerRequestScreen extends StatefulWidget
{
  //Request Information
  final String requestId;
  final VoidCallback? onBack;

  //Constructor
  const ManagerRequestScreen({
    super.key,
    required this.requestId,
    this.onBack,
  });

  @override
  State<ManagerRequestScreen> createState() => _ManagerRequestScreenState();
}


class _ManagerRequestScreenState extends State<ManagerRequestScreen>
{
  //Selected Request
  late final Stream<ServiceRequest?> requestStream =
      RequestService().watchRequest(widget.requestId);


  // BUILD SECTION

  @override
  Widget build(BuildContext context)
  {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: StreamBuilder<ServiceRequest?>(
          stream: requestStream,

          builder: (context, snapshot)
          {
            final request = snapshot.data;

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                //Request Number and Status
                TitleBar(
                  title: request == null
                      ? 'Request'
                      : 'Request ${request.displayNumber}',
                  status: request?.status.value,
                  onBack: widget.onBack,
                ),

                const SizedBox(height: 18),

                //Loading
                if(snapshot.connectionState == ConnectionState.waiting)
                  const Center(child: CircularProgressIndicator())

                //Error
                else if(snapshot.hasError || request == null)
                  const Center(child: Text('Unable to load this request.'))

                //Request Information
                else
                  ...details(request),
              ],
            );
          },
        ),
      ),
    );
  }


  // DETAILS SECTION

  //Request Details
  List<Widget> details(ServiceRequest request)
  {
    return [
      //Service Name
      PageHeading(title: request.serviceName),

      const SizedBox(height: 14),

      //Assigned Mechanic
      if(request.mechanicName != null) ...[
        PersonCard(
          fullName: request.mechanicName!,
          subtitle: 'Assigned mechanic',
        ),
        const SizedBox(height: 10),
      ],

      //Booking Details
      InfoCard(
        children: [
          InfoRow(
            icon: Icons.person_outline,
            label: 'Customer',
            value: request.customerName,
          ),
          InfoRow(
            icon: Icons.directions_car_outlined,
            label: 'Vehicle',
            value: '${request.vehicle.displayName} · ${request.vehicle.plate}',
          ),
          InfoRow(
            icon: Icons.location_on_outlined,
            label: 'Address',
            value: request.address.fullAddress,
          ),
          InfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Preferred date and time',
            value: DateFormatter.appointmentDateTime(
              request.preferredAt.toDate(),
            ),
          ),
        ],
      ),

      const SizedBox(height: 22),

      //Request Progress
      const SectionLabel(text: 'Progress'),

      const SizedBox(height: 10),

      ProgressTimeline(
        request: request,
        view: TimelineView.manager,
      ),
    ];
  }


  // هاي الصفحة للقراءة بس
  // المانجر بتابع فيها وين وصل الطلب
  // وما بقدر يغير الحالة لانه الميكانيكي هو اللي بغيرها
}

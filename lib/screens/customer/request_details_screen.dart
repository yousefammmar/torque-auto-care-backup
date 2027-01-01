// Joanne (Task 2) | Screen 6 | Widgets p. 17 | Firebase p. 10 | Request details, mechanic contact and timeline.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/request_status.dart';
import '../../models/service_request.dart';
import '../../services/launcher_service.dart';
import '../../services/request_service.dart';
import '../../widgets/buttons/round_icon_button.dart';
import '../../widgets/cards/person_card.dart';
import '../../widgets/cards/status_banner.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/layout/section_label.dart';
import '../../widgets/layout/title_bar.dart';
import '../../widgets/progress_timeline.dart';

//_________________________IMPORTS_________________________


class RequestDetailsScreen extends StatefulWidget
{
  //Request Information
  final String requestId;
  final VoidCallback? onBack;

  //Constructor
  const RequestDetailsScreen({
    super.key,
    required this.requestId,
    this.onBack,
  });

  @override
  State<RequestDetailsScreen> createState() => _RequestDetailsScreenState();
}


class _RequestDetailsScreenState extends State<RequestDetailsScreen>
{
  //Services
  final launcher = LauncherService();

  //Selected Request
  late final Stream<ServiceRequest?> requestStream =
      RequestService().watchRequest(widget.requestId);


  // CALL SECTION

  //Call Assigned Mechanic
  Future<void> callMechanic(String phone) async
  {
    final opened = await launcher.callPhone(phone);

    if(opened || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Unable to open the phone app.')),
    );
  }


  // BUILD SECTION

  @override
  Widget build(BuildContext context)
  {
    return Scaffold
    (
      backgroundColor: AppColors.background,

      body: SafeArea
      (
        child: StreamBuilder<ServiceRequest?>
        (
          stream: requestStream,

          builder: (context, snapshot)
          {
            final request = snapshot.data;

            return ListView
            (
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),

              children:
              [
                //Title and Status
                TitleBar
                (
                  title: 'Request details',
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
    final phone = request.mechanicPhone ?? '';

    return
    [
      //Completed Banner or Request Summary
      if(request.status == RequestStatus.completed)
        StatusBanner
        (
          title: 'Service completed',
          subtitle: '${request.serviceName} · ${request.vehicle.shortName}',
          completed: true,
        )
      else
        PageHeading
        (
          title: request.serviceName,
          subtitle: '${request.vehicle.shortName} · '
              '${DateFormatter.appointmentDateTime(request.preferredAt.toDate())}',
        ),

      const SizedBox(height: 12),

      //Assigned Mechanic
      if(request.mechanicName != null)
        PersonCard
        (
          fullName: request.mechanicName!,
          subtitle: 'Your mechanic',

          //Call Mechanic
          trailing: phone.isEmpty ? null : RoundIconButton
          (
            icon: Icons.phone_outlined,
            tooltip: 'Call mechanic',
            onPressed: () => callMechanic(phone),
          ),
        ),

      const SizedBox(height: 22),

      //Request Progress
      const SectionLabel(text: 'Progress'),

      const SizedBox(height: 10),

      ProgressTimeline
      (
        request: request,
        view: TimelineView.customer,
      ),

      const SizedBox(height: 14),

      //Request ID for Support
      Text
      (
        'Request ${request.displayNumber}',
        textAlign: TextAlign.center,
        style: AppTextStyles.small,
      ),
    ];
  }


  // التصميم موجود بس للطلب المكتمل
  // فاذا الطلب لسا ما خلص بنعرض اسم الخدمة والموعد
  // وكرت الميكانيكي بنعرضه بعد ما المانجر يعينه
}

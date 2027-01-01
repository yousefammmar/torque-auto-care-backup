// Joanne (Task 2) | Screen 4 | Widgets p. 15 | Firebase p. 10 | Request sent confirmation and progress.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/service_request.dart';
import '../../services/request_service.dart';
import '../../widgets/buttons/secondary_button.dart';
import '../../widgets/cards/summary_card.dart';
import '../../widgets/layout/success_header.dart';
import '../../widgets/progress_timeline.dart';

//_________________________IMPORTS_________________________


class RequestSentScreen extends StatefulWidget
{
  //Saved Request ID
  final String requestId;

  //Constructor
  const RequestSentScreen({super.key, required this.requestId});

  @override
  State<RequestSentScreen> createState() => _RequestSentScreenState();
}


class _RequestSentScreenState extends State<RequestSentScreen>
{
  //Saved Request
  late final Stream<ServiceRequest?> requestStream =
      RequestService().watchRequest(widget.requestId);


  // BUILD SECTION

  @override
  Widget build(BuildContext context)
  {
    return Scaffold
    (
      backgroundColor: AppColors.background,

      body: SafeArea
      (
        child: Padding
        (
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),

          child: Column
          (
            children:
            [
              Expanded
              (
                child: ListView
                (
                  children:
                  [
                    //Confirmation Message
                    const SuccessHeader
                    (
                      title: 'Request sent',
                      message: 'Torque Auto Care will review it, confirm '
                          'your appointment and assign a mechanic.',
                    ),

                    const SizedBox(height: 24),

                    //Request Summary and Progress
                    StreamBuilder<ServiceRequest?>
                    (
                      stream: requestStream,
                      builder: (context, snapshot) => summary(snapshot),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              //Return to Services
              SecondaryButton
              (
                text: 'Back to services',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }


  // SUMMARY SECTION

  //Request Summary
  Widget summary(AsyncSnapshot<ServiceRequest?> snapshot)
  {
    //Loading
    if(snapshot.connectionState == ConnectionState.waiting)
    {
      return const Center(child: CircularProgressIndicator());
    }

    final request = snapshot.data;

    //Error
    if(snapshot.hasError || request == null)
    {
      return const Text(
        'Your request was sent, but its details could not be loaded. '
        'You can find it in the Requests tab.',
      );
    }

    return Column
    (
      children:
      [
        SummaryCard
        (
          rows:
          {
            'Service': request.serviceName,
            'Vehicle': '${request.vehicle.shortName} · ${request.vehicle.plate}',
            'Address': request.address.fullAddress,
            'Date': DateFormatter.appointmentDateTime(
              request.preferredAt.toDate(),
            ),
          },
        ),

        const SizedBox(height: 12),

        ProgressTimeline
        (
          request: request,
          view: TimelineView.sent,
        ),
      ],
    );
  }


  // هون الطلب صار محفوظ بالفايربيس
  // فاذا صار مشكلة بعرض التفاصيل ما بنحكي انه الطلب فشل
  // عشان الكستمر ما يرجع يبعث نفس الطلب مرتين
}

// Member 4 (Task 4) | Screen 17 | Widgets p. 28 | Firebase p. 10 | Job completed summary, elapsed time and next job.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/duration_formatter.dart';
import '../../models/service_request.dart';
import '../../services/request_service.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/job_row.dart';
import '../../widgets/cards/summary_card.dart';
import '../../widgets/layout/section_label.dart';
import '../../widgets/layout/success_header.dart';
import 'job_screen.dart';

//_________________________IMPORTS_________________________


class JobCompletedScreen extends StatefulWidget
{
  //Completed Job ID
  final String requestId;

  //Constructor
  const JobCompletedScreen({super.key, required this.requestId});

  @override
  State<JobCompletedScreen> createState() => _JobCompletedScreenState();
}


class _JobCompletedScreenState extends State<JobCompletedScreen>
{
  //Services
  final requestService = RequestService();

  //Streams
  late final Stream<ServiceRequest?> jobStream =
      requestService.watchRequest(widget.requestId);

  late final Stream<List<ServiceRequest>> nextJobsStream =
      requestService.watchMechanicJobs();


  // NAVIGATION SECTION

  //Open Next Job
  void openNextJob(String id)
  {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => JobScreen(requestId: id),
      ),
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
                    //Completed Job Summary
                    StreamBuilder<ServiceRequest?>
                    (
                      stream: jobStream,
                      builder: (context, snapshot) => summary(snapshot),
                    ),

                    //Next Job
                    StreamBuilder<List<ServiceRequest>>
                    (
                      stream: nextJobsStream,
                      builder: (context, snapshot) => nextJob(snapshot),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              //Return to My Jobs
              PrimaryButton
              (
                text: 'Back to my jobs',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }


  // SUMMARY SECTION

  //Completed Job Summary
  Widget summary(AsyncSnapshot<ServiceRequest?> snapshot)
  {
    //Loading
    if(snapshot.connectionState == ConnectionState.waiting)
    {
      return const Center(child: CircularProgressIndicator());
    }

    final job = snapshot.data;

    //Error
    if(snapshot.hasError || job == null)
    {
      return const SuccessHeader
      (
        title: 'Job completed',
        message: 'You can find this job in your history.',
      );
    }

    //Job Times
    final started = job.startedAt?.toDate();
    final finished = job.completedAt?.toDate();

    return Column
    (
      crossAxisAlignment: CrossAxisAlignment.start,

      children:
      [
        //Confirmation Message
        SuccessHeader
        (
          title: 'Job completed',
          message: '${job.customerName} and the manager '
              'can now see it as completed.',
        ),

        const SizedBox(height: 24),

        //Job Information
        SummaryCard
        (
          rows:
          {
            'Service': job.serviceName,
            'Vehicle': '${job.vehicle.shortName} · ${job.vehicle.plate}',

            if(started != null)
              'Started': DateFormatter.eventTime(started),

            if(started != null && finished != null)
              'Finished': '${DateFormatter.eventTime(finished)} · '
                  '${DurationFormatter.between(started, finished)} on the job',
          },
        ),
      ],
    );
  }


  // هون بنحسب مدة الشغل من الوقت المخزن بالفايربيس
  // وقت الانتهاء ناقص وقت البداية
  // وما بنعتمد على التايمر اللي كان ظاهر بالصفحة


  // NEXT JOB SECTION

  //Next Job Row
  Widget nextJob(AsyncSnapshot<List<ServiceRequest>> snapshot)
  {
    //Ignore the job that was just completed and the jobs of other days
    final job = (snapshot.data ?? <ServiceRequest>[])
        .where((item) =>
            item.id != widget.requestId &&
            !item.isUpcoming &&
            !item.isMissed)
        .firstOrNull;

    //Hide the section when there is no next job
    if(job == null) return const SizedBox.shrink();

    return Column
    (
      crossAxisAlignment: CrossAxisAlignment.start,

      children:
      [
        const SizedBox(height: 24),

        const SectionLabel(text: 'Next job'),

        const SizedBox(height: 10),

        JobRow
        (
          job: job,
          onTap: () => openNextJob(job.id),
        ),
      ],
    );
  }
}

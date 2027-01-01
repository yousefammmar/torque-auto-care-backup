// Member 4 (Task 4) | Screen 18 | Widgets p. 29 | Firebase p. 10 | Completed job history grouped by day.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/service_request.dart';
import '../../services/request_service.dart';
import '../../widgets/cards/job_row.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/layout/section_label.dart';

//_________________________IMPORTS_________________________


class HistoryScreen extends StatefulWidget
{
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}


class _HistoryScreenState extends State<HistoryScreen>
{
  //Services
  final requestService = RequestService();

  //Completed Jobs
  late Stream<List<ServiceRequest>> historyStream =
      requestService.watchMechanicHistory();


  // BUILD SECTION

  @override
  Widget build(BuildContext context)
  {
    return Scaffold
    (
      backgroundColor: AppColors.background,

      body: SafeArea
      (
        child: StreamBuilder<List<ServiceRequest>>
        (
          stream: historyStream,

          builder: (context, snapshot)
          {
            final jobs = snapshot.data ?? <ServiceRequest>[];

            return ListView
            (
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),

              children:
              [
                //Page Heading
                const PageHeading
                (
                  title: 'History',
                  subtitle: 'Jobs you have completed',
                ),

                //Error
                if(snapshot.hasError)
                  errorMessage()

                //Loading
                else if(!snapshot.hasData)
                  const Padding
                  (
                    padding: EdgeInsets.only(top: 100),
                    child: Center(child: CircularProgressIndicator()),
                  )

                //Empty List
                else if(jobs.isEmpty)
                  const Padding
                  (
                    padding: EdgeInsets.only(top: 100),
                    child: Center(child: Text('No completed jobs yet.')),
                  )

                //Completed Jobs
                else
                  ...groupedJobs(jobs),
              ],
            );
          },
        ),
      ),
    );
  }


  // GROUP SECTION

  //Jobs Grouped by Day
  List<Widget> groupedJobs(List<ServiceRequest> jobs)
  {
    final List<Widget> rows = [];

    String? previousDay;

    for(final job in jobs)
    {
      final finished = job.completedAt?.toDate();

      //Skip a job that has no finish time yet
      if(finished == null) continue;

      final day = DateFormatter.databaseDate(finished);

      //Day Label
      if(day != previousDay)
      {
        rows.add
        (
          Padding
          (
            padding: const EdgeInsets.only(top: 20, bottom: 10),
            child: SectionLabel(text: DateFormatter.historyDate(finished)),
          ),
        );

        previousDay = day;
      }

      //Completed Job
      rows.add
      (
        Padding
        (
          padding: const EdgeInsets.only(bottom: 10),
          child: JobRow(job: job),
        ),
      );
    }

    return rows;
  }


  // الطلبات بتوصلنا مرتبة من الاحدث للاقدم
  // فكل ما يتغير اليوم بنحط عنوان جديد
  // وتحته بنعرض كل الشغل اللي خلص بهداك اليوم


  //Loading Error
  Widget errorMessage()
  {
    return Padding
    (
      padding: const EdgeInsets.only(top: 100),

      child: Column
      (
        children:
        [
          const Text('Unable to load your history.'),

          TextButton
          (
            onPressed: ()
            {
              setState(()
              {
                historyStream = requestService.watchMechanicHistory();
              });
            },
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

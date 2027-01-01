// Jebreel (Task 4) | Screen 14 | Widgets p. 25
// Firebase p. 10 | Display missed, today's and upcoming mechanic jobs

import 'package:flutter/material.dart';

import '../../core/utils/date_formatter.dart';
import '../../models/service_request.dart';
import '../../services/request_service.dart';
import '../../widgets/cards/job_row.dart';
import '../../widgets/cards/next_up_card.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/layout/section_label.dart';

import 'dart:async';

import 'job_screen.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

import '../../models/request_status.dart';

import '../../widgets/status_chip.dart';
import '../../widgets/buttons/round_icon_button.dart';

//_________________________IMPORTS_________________________


class MyJobsScreen extends StatefulWidget
{
  const MyJobsScreen({super.key});

  @override
  State<MyJobsScreen> createState() =>
      _MyJobsScreenState();
}


class _MyJobsScreenState extends State<MyJobsScreen>
    with WidgetsBindingObserver
{
  //Services
  final RequestService requestService =
      RequestService();


  //Streams
  late Stream<List<ServiceRequest>> jobsStream;


  //Variables
  Timer? midnightTimer;

  late String currentDay;


  // INITIALIZATION SECTION

  @override
  void initState()
  {
    super.initState();

    //Listen to Application State
    WidgetsBinding.instance.addObserver(this);

    //Load Mechanic Jobs
    loadJobs();
  }


  //Load Today's Jobs
  void loadJobs()
  {
    //Get Current Date
    currentDay = requestService.today;

    //Get Mechanic Jobs
    jobsStream = requestService.watchMechanicJobs();

    //Schedule Next Day Refresh
    scheduleMidnightRefresh();
  }


  // MIDNIGHT REFRESH SECTION

  //Refresh Jobs at Midnight
  void scheduleMidnightRefresh()
  {
    //Cancel Previous Timer
    midnightTimer?.cancel();

    //Get Current Time
    final now = DateTime.now();

    //Get Tomorrow's Date
    final tomorrow = DateTime(
      now.year,
      now.month,
      now.day + 1,
    );

    //Calculate Remaining Time
    final remaining = tomorrow.difference(now);

    //Start Timer
    midnightTimer = Timer(remaining, ()
    {
      if(!mounted)
      {
        return;
      }

      setState(()
      {
        loadJobs();
      });
    });
  }


  // هون بنحسب قديش ضايل لنص الليل
  // ولما يبلش يوم جديد بنحدث الطلبات
  // بدون ما الميكانيكي يضطر يسكر التطبيق ويفتحه


  // APPLICATION STATE SECTION

  //Check Date When Returning to Application
  @override
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  )
  {
    if(state == AppLifecycleState.resumed &&
        currentDay != requestService.today)
    {
      setState(()
      {
        loadJobs();
      });
    }
  }


  // هون اذا الميكانيكي ترك التطبيق بالخلفية
  // ورجع فتحه باليوم الثاني
  // بنتأكد انه الطلبات المعروضة لليوم الحالي


  // DISPOSE SECTION

  @override
  void dispose()
  {
    //Stop Midnight Timer
    midnightTimer?.cancel();

    //Stop Listening to Application State
    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }


  // NAVIGATION SECTION

  //Open Selected Job
  void openJob(ServiceRequest job)
  {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => JobScreen(requestId: job.id),
      ),
    );
  }


  // اول شغل بالقائمة بنعرضه بالكرت الكبير
  // وباقي الشغل بنعرضه تحت Later today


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
          stream: jobsStream,

          builder: (context, snapshot)
          {
            //Loading
            if(snapshot.connectionState ==
                ConnectionState.waiting)
            {
              return Center
              (
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              );
            }

            //Error
            if(snapshot.hasError)
            {
              return Center
              (
                child: Column
                (
                  mainAxisSize: MainAxisSize.min,

                  children:
                  [
                    Text(
                      'Unable to load your jobs.',
                      style: AppTextStyles.body,
                    ),

                    SizedBox(height: 12),

                    TextButton
                    (
                      onPressed: ()
                      {
                        setState(()
                        {
                          loadJobs();
                        });
                      },

                      child: Text('Try again'),
                    ),
                  ],
                ),
              );
            }

            //Get Jobs
            final allJobs =
                snapshot.data ?? <ServiceRequest>[];

            //Today's Jobs
            final jobs = allJobs
                .where((job) => !job.isUpcoming && !job.isMissed)
                .toList();

            //Jobs Not Started on Their Day
            final missed = allJobs
                .where((job) => job.isMissed)
                .toList();

            //Coming Days
            final upcoming = allJobs
                .where((job) => job.isUpcoming)
                .toList();

            //Get Current Date
            final date = DateFormatter.longDate(DateTime.now());

            return ListView
            (
              padding: EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),

              children:
              [
                //Page Heading
                Text(
                  'My jobs',
                  style: AppTextStyles.heading,
                ),

                SizedBox(height: 6),

                //Date and Job Count
                Text(
                  '$date · ${jobs.length} '
                  '${jobs.length == 1 ? 'job' : 'jobs'}',
                  style: AppTextStyles.description,
                ),

                SizedBox(height: 20),

                //Missed Section
                if(missed.isNotEmpty) ...
                [
                  Text(
                    'Missed',
                    style: AppTextStyles.title.copyWith(
                      color: AppColors.primary,
                    ),
                  ),

                  ...jobsByDay(missed),

                  SizedBox(height: 14),
                ],

                //Empty Jobs
                if(jobs.isEmpty)
                  Center
                  (
                    child: Padding
                    (
                      padding: EdgeInsets.only(
                        top: allJobs.isEmpty ? 100 : 32,
                      ),

                      child: Column
                      (
                        children:
                        [
                          Icon(
                            Icons.work_outline,
                            size: 60,
                            color: AppColors.toggleGrey,
                          ),

                          SizedBox(height: 16),

                          Text(
                            'No jobs today',
                            style: AppTextStyles.title,
                          ),

                          SizedBox(height: 6),

                          Text(
                            upcoming.isEmpty
                                ? 'Your assigned jobs will appear here.'
                                : 'Your upcoming jobs are below.',
                            style: AppTextStyles.small,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),

                //Next Up Card
                if(jobs.isNotEmpty)
                  NextUpCard
                  (
                    job: jobs.first,
                    onOpen: () => openJob(jobs.first),
                  ),

                //Later Today Section
                if(jobs.length > 1) ...
                [
                  SizedBox(height: 24),

                  SectionLabel(text: 'Later today'),

                  SizedBox(height: 10),

                  for(final job in jobs.skip(1))
                    Padding
                    (
                      padding: EdgeInsets.only(bottom: 10),

                      child: JobRow
                      (
                        job: job,
                        onTap: () => openJob(job),
                      ),
                    ),
                ],

                //Upcoming Section
                if(upcoming.isNotEmpty) ...
                [
                  SizedBox(height: 32),

                  Text(
                    'Upcoming',
                    style: AppTextStyles.title,
                  ),

                  ...jobsByDay(upcoming),
                ],
              ],
            );
          },
        ),
      ),
    );
  }


  // OTHER DAYS SECTION

  //Missed or Upcoming Jobs Grouped by Day
  List<Widget> jobsByDay(List<ServiceRequest> jobs)
  {
    final List<Widget> rows = [];

    String? previousDay;

    for(final job in jobs)
    {
      //Day Label
      if(job.preferredDay != previousDay)
      {
        rows.add
        (
          Padding
          (
            padding: EdgeInsets.only(top: 14, bottom: 10),

            child: SectionLabel(
              text: DateFormatter.shortDate(job.preferredAt.toDate()),
            ),
          ),
        );

        previousDay = job.preferredDay;
      }

      //Job Row
      rows.add
      (
        Padding
        (
          padding: EdgeInsets.only(bottom: 10),

          child: JobRow
          (
            job: job,
            showTime: true,
            onTap: () => openJob(job),
          ),
        ),
      );
    }

    return rows;
  }


  // الشغل بوصلنا مرتب حسب الوقت
  // فكل ما يتغير اليوم بنحط عنوان جديد
  // وتحته شغل هداك اليوم مع الساعة
}
// Member 4 (Task 4) | Screens 15–16 | Widgets pp. 26–27 | Firebase pp. 7, 10 | Assigned job and in-progress view with timer, start and finish actions.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/duration_formatter.dart';
import '../../models/address.dart';
import '../../models/request_status.dart';
import '../../models/service_request.dart';
import '../../services/launcher_service.dart';
import '../../services/request_service.dart';
import '../../services/user_service.dart';
import '../../widgets/buttons/directions_button.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/buttons/round_icon_button.dart';
import '../../widgets/buttons/success_button.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/cards/notice_card.dart';
import '../../widgets/cards/status_banner.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/layout/title_bar.dart';
import 'job_completed_screen.dart';

//_________________________IMPORTS_________________________


class JobScreen extends StatefulWidget
{
  //Selected Job ID
  final String requestId;

  //Constructor
  const JobScreen({super.key, required this.requestId});

  @override
  State<JobScreen> createState() => _JobScreenState();
}


class _JobScreenState extends State<JobScreen>
{
  //Services
  final requestService = RequestService();
  final userService = UserService();
  final launcher = LauncherService();

  //Selected Job
  late final Stream<ServiceRequest?> jobStream =
      requestService.watchRequest(widget.requestId);

  //Variables
  Timer? clock;
  bool busy = false;


  // TIMER SECTION

  @override
  void initState()
  {
    super.initState();

    //Refresh the Running Minutes
    clock = Timer.periodic(const Duration(seconds: 15), (_)
    {
      if(mounted) setState(() {});
    });
  }


  // التايمر هون بس بحدث الشاشة
  // ومدة الشغل بنحسبها من startedAt الموجود بالفايربيس
  // عشان لو الميكانيكي سكر التطبيق ورجع فتحه
  // يضل الوقت صحيح وما يبلش من الصفر


  // DISPOSE SECTION

  @override
  void dispose()
  {
    clock?.cancel();

    super.dispose();
  }


  // JOB ACTIONS SECTION

  //Start Assigned Job
  Future<void> startJob() async
  {
    await runAction(
      () => requestService.startService(widget.requestId),
      'Unable to start this job. Please try again.',
    );
  }


  //Complete Active Job
  Future<void> completeJob() async
  {
    final completed = await runAction(
      () => requestService.completeService(widget.requestId),
      'Unable to complete this job. Please try again.',
    );

    if(!completed || !mounted) return;

    //Open Job Summary
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => JobCompletedScreen(requestId: widget.requestId),
      ),
    );
  }


  //Run Job Action
  Future<bool> runAction(
    Future<void> Function() action,
    String failure,
  ) async
  {
    if(busy) return false;

    setState(() => busy = true);

    try
    {
      await action();

      return true;
    }
    on StateError catch(error)
    {
      showMessage(error.message);
    }
    catch(error)
    {
      showMessage(failure);
    }
    finally
    {
      if(mounted) setState(() => busy = false);
    }

    return false;
  }


  // استخدمنا busy عشان نوقف الكبسة وقت التحديث
  // وما يقدر الميكانيكي يبلش او يخلص الشغل مرتين


  // CONTACT SECTION

  //Call Customer
  Future<void> callCustomer(String phone) async
  {
    final opened = await launcher.callPhone(phone);

    if(!opened) showMessage('Unable to open the phone app.');
  }


  //Open Directions to the Customer
  Future<void> openDirections(Address address) async
  {
    String? navigationApp;

    try
    {
      //Get Preferred Navigation App
      final user = await userService.getCurrentUser();

      navigationApp = user?.navigationApp;
    }
    catch(error)
    {
      //Google Maps is used when the preference is not available
      debugPrint('Unable to load the navigation preference');
    }

    final opened = await launcher.openDirections(
      address,
      navigationApp: navigationApp,
    );

    if(!opened) showMessage('Unable to open directions.');
  }


  //Show Message
  void showMessage(String text)
  {
    if(!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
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
          stream: jobStream,

          builder: (context, snapshot)
          {
            final job = snapshot.data;

            return Column
            (
              children:
              [
                Expanded
                (
                  child: ListView
                  (
                    padding: const EdgeInsets.all(20),

                    children:
                    [
                      //Title and Status
                      TitleBar
                      (
                        title: 'Job',
                        status: job?.status.value,
                      ),

                      const SizedBox(height: 18),

                      //Loading
                      if(snapshot.connectionState == ConnectionState.waiting)
                        const Center(child: CircularProgressIndicator())

                      //Error
                      else if(snapshot.hasError || job == null)
                        const Center(child: Text('Unable to load this job.'))

                      //Job Information
                      else
                        ...details(job),
                    ],
                  ),
                ),

                //Start or Complete Job
                if(job != null)
                  Padding
                  (
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: actionButton(job),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }


  // DETAILS SECTION

  //Job Details
  List<Widget> details(ServiceRequest job)
  {
    final isAssigned = job.status == RequestStatus.assigned;

    final started = job.startedAt?.toDate();

    //Customer Information
    final customer = InfoRow
    (
      icon: Icons.person_outline,
      label: 'Customer',
      value: job.customerName,

      //Call Customer Before the Job Starts
      trailing: !isAssigned ? null : RoundIconButton
      (
        icon: Icons.phone_outlined,
        tooltip: 'Call customer',
        onPressed: () => callCustomer(job.contactPhone),
      ),
    );

    //Address Information
    final address = InfoRow
    (
      icon: Icons.location_on_outlined,
      label: 'Address',
      value: job.address.fullAddress,

      //Open Directions Before the Job Starts
      trailing: !isAssigned ? null : DirectionsButton
      (
        onPressed: () => openDirections(job.address),
      ),
    );

    //Vehicle Information
    final vehicle = InfoRow
    (
      icon: Icons.directions_car_outlined,
      label: 'Vehicle',
      value: '${job.vehicle.displayName} · ${job.vehicle.plate}',
    );

    return
    [
      //Service Name
      PageHeading(title: job.serviceName),

      const SizedBox(height: 14),

      //Running Timer
      if(job.status == RequestStatus.inProgress && started != null) ...
      [
        StatusBanner
        (
          title: 'Service in progress',
          subtitle: 'Started at ${DateFormatter.eventTime(started)}',
          duration: DurationFormatter.between(started, DateTime.now()),
          completed: false,
        ),
        const SizedBox(height: 12),
      ],

      //Job Information
      InfoCard
      (
        children: isAssigned
            ?
            [
              customer,
              address,
              vehicle,
              InfoRow
              (
                icon: Icons.calendar_today_outlined,
                label: 'Date and time',
                value: DateFormatter.appointmentDateTime(
                  job.preferredAt.toDate(),
                ),
              ),
            ]
            : [customer, vehicle, address],
      ),
    ];
  }


  // نفس الصفحة بنستخدمها قبل وبعد ما يبلش الشغل
  // قبل ما يبلش بنعرض الاتصال والاتجاهات والموعد
  // وبعد ما يبلش بنخفيهم وبنعرض التايمر بدالهم


  // ACTION BUTTON SECTION

  //Start or Complete Button
  Widget actionButton(ServiceRequest job)
  {
    switch(job.status)
    {
      //Start Assigned Job
      case RequestStatus.assigned:
        //Upcoming jobs cannot be started before their day
        if(job.isUpcoming)
        {
          return NoticeCard
          (
            text: 'You can start this job on '
                '${DateFormatter.shortDate(job.preferredAt.toDate())}.',
          );
        }

        return PrimaryButton
        (
          text: 'Start service',
          isLoading: busy,
          onPressed: startJob,
        );

      //Complete Active Job
      case RequestStatus.inProgress:
        return Column
        (
          children:
          [
            SuccessButton
            (
              text: 'Mark as completed',
              isLoading: busy,
              onPressed: completeJob,
            ),

            const SizedBox(height: 10),

            Text
            (
              'The manager and the customer will see the update.',
              textAlign: TextAlign.center,
              style: AppTextStyles.small,
            ),
          ],
        );

      //No Action Needed
      default:
        return const SizedBox.shrink();
    }
  }


  // الشغل اللي موعده بيوم ثاني بنعرض تفاصيله بس
  // لانه اذا كبس Start بالغلط ما بنقدر نرجعه
  // والكستمر بوصله انه الشغل بلش
}

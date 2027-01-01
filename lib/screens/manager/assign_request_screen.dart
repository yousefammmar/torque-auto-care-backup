// Member 3 (Task 3) | Screen 9 | Widgets p. 20 | Firebase pp. 7, 10 | Review a request and assign an available mechanic.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/app_user.dart';
import '../../models/request_status.dart';
import '../../models/service_request.dart';
import '../../services/request_service.dart';
import '../../services/user_service.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/cards/mechanic_select_card.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/layout/section_label.dart';
import '../../widgets/layout/title_bar.dart';

//_________________________IMPORTS_________________________


class AssignRequestScreen extends StatefulWidget
{
  //Selected Request ID
  final String requestId;

  //Constructor
  const AssignRequestScreen({super.key, required this.requestId});

  @override
  State<AssignRequestScreen> createState() => _AssignRequestScreenState();
}


class _AssignRequestScreenState extends State<AssignRequestScreen>
{
  //Services
  final requestService = RequestService();
  final userService = UserService();

  //Streams
  late final Stream<ServiceRequest?> requestStream =
      requestService.watchRequest(widget.requestId);

  late final Stream<List<AppUser>> mechanicsStream =
      userService.watchMechanics();

  //Requests on the Appointment Day
  Stream<List<ServiceRequest>>? dayStream;
  String? watchedDay;

  //Selected Mechanic
  String? selectedId;
  bool assigning = false;


  // WORKLOAD SECTION

  //Watch Requests on the Appointment Day
  Stream<List<ServiceRequest>> watchDay(String day)
  {
    //Keep the same stream when the screen rebuilds
    if(dayStream == null || watchedDay != day)
    {
      watchedDay = day;
      dayStream = requestService.watchRequestsOnDay(day);
    }

    return dayStream!;
  }


  // هون بنجيب كل الطلبات بنفس يوم الموعد
  // عشان نحسب كم شغل عند كل ميكانيكي بهداك اليوم
  // والمانجر يقدر يوزع الشغل عليهم بشكل متساوي


  // ASSIGN SECTION

  //Assign Selected Mechanic
  Future<void> assign(AppUser mechanic) async
  {
    if(assigning) return;

    setState(() => assigning = true);

    try
    {
      await requestService.assignMechanic(widget.requestId, mechanic);

      if(!mounted) return;

      //Return to the Previous Screen
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Request assigned to ${mechanic.fullName}')),
      );

      Navigator.pop(context);
    }
    on StateError catch(error)
    {
      showError(error.message);
    }
    catch(error)
    {
      showError('Unable to assign this request. Please try again.');
    }
  }


  //Show Assignment Error
  void showError(String text)
  {
    if(!mounted) return;

    setState(() => assigning = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }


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

            //Loading or Error
            if(request == null)
            {
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const TitleBar(title: 'Request'),

                    const SizedBox(height: 40),

                    if(snapshot.connectionState == ConnectionState.waiting)
                      const CircularProgressIndicator()
                    else
                      const Text('Unable to load this request.'),
                  ],
                ),
              );
            }

            return StreamBuilder<List<AppUser>>(
              stream: mechanicsStream,

              builder: (context, mechanics) =>
                  StreamBuilder<List<ServiceRequest>>(
                stream: watchDay(request.preferredDay),

                builder: (context, dayRequests) => content(
                  request,
                  mechanics,
                  dayRequests,
                ),
              ),
            );
          },
        ),
      ),
    );
  }


  //Request and Mechanics
  Widget content(
    ServiceRequest request,
    AsyncSnapshot<List<AppUser>> mechanics,
    AsyncSnapshot<List<ServiceRequest>> dayRequests,
  )
  {
    //Appointment Day
    final day = request.preferredAt.toDate();

    //Hide mechanics who are off on the requested day
    final available = (mechanics.data ?? <AppUser>[]).where((mechanic)
    {
      return MechanicSelectCard.availableOn(mechanic, day);
    }).toList();

    //Get Selected Mechanic
    final selected = available
        .where((mechanic) => mechanic.uid == selectedId)
        .firstOrNull;

    final canAssign = selected != null &&
        request.status == RequestStatus.newRequest;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              //Request Number and Status
              TitleBar(
                title: 'Request ${request.displayNumber}',
                status: request.status.value,
              ),

              const SizedBox(height: 18),

              //Service Name
              PageHeading(title: request.serviceName),

              const SizedBox(height: 14),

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
                    value: '${request.vehicle.displayName} · '
                        '${request.vehicle.plate}',
                  ),
                  InfoRow(
                    icon: Icons.location_on_outlined,
                    label: 'Address',
                    value: request.address.fullAddress,
                  ),
                  InfoRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Preferred date and time',
                    value: DateFormatter.appointmentDateTime(day),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              //Available Mechanics
              const SectionLabel(text: 'Assign a mechanic'),

              const SizedBox(height: 10),

              //Error
              if(mechanics.hasError || dayRequests.hasError)
                const Text('Unable to load the mechanics.')

              //Loading
              else if(!mechanics.hasData || !dayRequests.hasData)
                const Center(child: CircularProgressIndicator())

              //Empty List
              else if(available.isEmpty)
                const Text('No mechanics are available on this day.')

              //Mechanics List
              else
                for(final mechanic in available)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: MechanicSelectCard(
                      mechanic: mechanic,
                      requestedDay: day,
                      dayLabel: DateFormatter.shortDate(day),

                      //Count Jobs on the Appointment Day
                      jobCount: dayRequests.data!.where((item)
                      {
                        return item.mechanicId == mechanic.uid;
                      }).length,

                      selected: mechanic.uid == selectedId,
                      onTap: () => setState(() => selectedId = mechanic.uid),
                    ),
                  ),
            ],
          ),
        ),

        //Assign Button
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: PrimaryButton(
            text: selected == null
                ? 'Assign a mechanic'
                : 'Assign to ${selected.fullName.trim().split(' ').first}',
            isLoading: assigning,
            onPressed: canAssign ? () => assign(selected) : null,
          ),
        ),
      ],
    );
  }


  // الكبسة بتضل مسكرة لحد ما المانجر يختار ميكانيكي
  // واذا مانجر ثاني عين ميكانيكي لنفس الطلب
  // بتتغير الحالة لحالها وبتسكر الكبسة
}

// Joanne (Task 2) | Screen 5 | Widgets p. 16 | Firebase p. 10 | My requests grouped into active and past bookings.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/request_status.dart';
import '../../models/service_request.dart';
import '../../services/request_service.dart';
import '../../widgets/cards/request_card.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/layout/section_label.dart';

//_________________________IMPORTS_________________________


class MyRequestsScreen extends StatefulWidget
{
  //Open Request Details
  final ValueChanged<String> onOpenRequest;

  //Constructor
  const MyRequestsScreen({super.key, required this.onOpenRequest});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}


class _MyRequestsScreenState extends State<MyRequestsScreen>
{
  //Services
  final requestService = RequestService();

  //Customer Requests
  late Stream<List<ServiceRequest>> requestsStream =
      requestService.watchCustomerRequests();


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
          stream: requestsStream,

          builder: (context, snapshot)
          {
            final requests = snapshot.data ?? <ServiceRequest>[];

            //Split Active and Past Requests
            final active = requests.where((request)
            {
              return request.status != RequestStatus.completed;
            }).toList();

            final past = requests.where((request)
            {
              return request.status == RequestStatus.completed;
            }).toList();

            return ListView
            (
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),

              children:
              [
                //Page Heading
                const PageHeading(title: 'My requests'),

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
                else if(requests.isEmpty)
                  const Padding
                  (
                    padding: EdgeInsets.only(top: 100),
                    child: Center
                    (
                      child: Text('Your service requests will appear here.'),
                    ),
                  )

                //Active and Past Requests
                else ...
                [
                  ...section('Active', active),
                  ...section('Past', past),
                ],
              ],
            );
          },
        ),
      ),
    );
  }


  // REQUESTS SECTION

  //Requests Group
  List<Widget> section(String title, List<ServiceRequest> requests)
  {
    //Hide Empty Groups
    if(requests.isEmpty) return [];

    return
    [
      Padding
      (
        padding: const EdgeInsets.only(top: 22, bottom: 10),
        child: SectionLabel(text: title),
      ),

      for(final request in requests)
        Padding
        (
          padding: const EdgeInsets.only(bottom: 10),

          child: RequestCard
          (
            request: request,
            onTap: () => widget.onOpenRequest(request.id),
          ),
        ),
    ];
  }


  // الطلبات اللي لسا ما خلصت بنعرضها تحت Active
  // والطلبات المكتملة بنعرضها تحت Past
  // واذا ما في طلبات بالقسم بنخفي العنوان تاعه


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
          const Text('Unable to load your requests.'),

          TextButton
          (
            onPressed: ()
            {
              setState(()
              {
                requestsStream = requestService.watchCustomerRequests();
              });
            },
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

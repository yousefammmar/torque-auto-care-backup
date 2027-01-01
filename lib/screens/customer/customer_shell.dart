// Joanne (Task 2) | Screens 1, 5–7 | Widgets pp. 11, 16–18 (L5) | Customer tabs for Services, Requests and Profile. | Shared with Yousef

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'customer_profile_screen.dart';
import 'my_requests_screen.dart';
import 'request_details_screen.dart';
import 'services_screen.dart';

//_________________________IMPORTS_________________________


class CustomerShell extends StatefulWidget
{
  const CustomerShell({super.key});

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}


class _CustomerShellState extends State<CustomerShell>
{
  //Current Selected Page
  int currentIndex = 0;

  //Request Opened Inside the Requests Tab
  String? openedRequestId;


  // NAVIGATION SECTION

  //Change Selected Page
  void changePage(int index)
  {
    setState(()
    {
      //Pressing Requests again returns to the list
      if(index == 1 && currentIndex == 1)
      {
        openedRequestId = null;
      }

      currentIndex = index;
    });
  }


  //Open Request Details
  void openRequest(String id)
  {
    setState(()
    {
      openedRequestId = id;
    });
  }


  //Return to My Requests
  void closeRequest()
  {
    setState(()
    {
      openedRequestId = null;
    });
  }


  // تفاصيل الطلب بنفتحها جوا تاب الطلبات
  // مش بصفحة جديدة فوق التطبيق
  // عشان النافيجيشن بار يضل ظاهر زي التصميم


  // BUILD SECTION

  @override
  Widget build(BuildContext context)
  {
    final requestId = openedRequestId;

    final detailsOpen = currentIndex == 1 && requestId != null;

    return PopScope
    (
      //Android back button closes the details first
      canPop: !detailsOpen,

      onPopInvokedWithResult: (didPop, result)
      {
        if(!didPop) closeRequest();
      },

      child: Scaffold
      (
        backgroundColor: AppColors.background,

        //Display Selected Page
        body: IndexedStack
        (
          index: currentIndex,

          children:
          [
            //Services Screen
            ServicesScreen(onOpenProfile: () => changePage(2)),

            //Requests Screen
            IndexedStack
            (
              index: requestId == null ? 0 : 1,

              children:
              [
                MyRequestsScreen(onOpenRequest: openRequest),

                if(requestId != null)
                  RequestDetailsScreen
                  (
                    key: ValueKey(requestId),
                    requestId: requestId,
                    onBack: closeRequest,
                  ),
              ],
            ),

            //Profile Screen
            const CustomerProfileScreen(),
          ],
        ),


        // BOTTOM NAVIGATION BAR

        bottomNavigationBar: BottomNavigationBar
        (
          //Selected Page
          currentIndex: currentIndex,

          //Change Page
          onTap: changePage,

          //Navigation Styling
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          iconSize: 26,

          //Navigation Items
          items: const
          [
            //Services
            BottomNavigationBarItem
            (
              icon: Icon(Icons.grid_view),
              label: 'Services',
            ),

            //Requests
            BottomNavigationBarItem
            (
              icon: Icon(Icons.list),
              label: 'Requests',
            ),

            //Profile
            BottomNavigationBarItem
            (
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

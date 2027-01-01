// Member 3 (Task 3) | Screens 8, 10–13 | Widgets pp. 19, 21–24 (L5) | Manager tabs for Dashboard, Requests, Team and Services.

import 'package:flutter/material.dart';

import '../../models/request_status.dart';
import '../../models/service_request.dart';
import 'assign_request_screen.dart';
import 'dashboard_screen.dart';
import 'manage_services_screen.dart';
import 'manager_request_screen.dart';
import 'manager_requests_screen.dart';
import 'team_screen.dart';

//_________________________IMPORTS_________________________


class ManagerShell extends StatefulWidget
{
    const ManagerShell({super.key});

    State<ManagerShell> createState() => _ManagerShellState();
}


class _ManagerShellState extends State<ManagerShell>
{
    // VARIABLES SECTION

    //Selected Tab
    int selectedIndex = 0;

    //Selected Request Filter
    String requestFilter = "all";

    //Request Opened Inside the Requests Tab
    String? openedRequestId;


    // هون بنخزن رقم الصفحة اللي المانجر فاتحها حاليا
    // وبنخزن الفلتر اللي اختاره عشان نستخدمه
    // لما ينتقل لصفحة الطلبات


    // NAVIGATION SECTION

    //Change Selected Tab
    void changeTab(int index)
    {
        setState(() {

          //Pressing Requests Again Returns to the List
          if(index == 1 && selectedIndex == 1)
          {
            openedRequestId = null;
          }

          selectedIndex = index;
        });
    }


    // هون بنغير الصفحة المعروضة حسب الايقونة
    // اللي المانجر بكبس عليها بالنافيجيشن بار
    // 0 Dashboard
    // 1 Requests
    // 2 Team
    // 3 Services


    // REQUEST FILTER SECTION

    //Open Requests Tab with Selected Filter
    void viewRequests(String filter)
    {
        setState(() {

         //Update Selected Filter
          requestFilter = filter;

         //Show the List Instead of an Opened Request
          openedRequestId = null;

         //Navigate to Requests Tab
          selectedIndex = 1;
        });
    }


    // هون لما المانجر يكبس على احصائية
    // من صفحة الداشبورد بنحفظ الفلتر اللي اختاره
    // وبننتقل لصفحة الطلبات مباشرة

    // مثلا اذا كبس على New Requests
    // بنفتح صفحة الطلبات وبنعرض الطلبات الجديدة فقط


    // REQUEST DETAILS SECTION

    //Open New Request to Assign a Mechanic
    void assignRequest(String id)
    {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => AssignRequestScreen(requestId: id),
          ),
        );
    }


    //Open Selected Request
    void openRequest(ServiceRequest request)
    {
        //New Requests Need a Mechanic First
        if(request.status == RequestStatus.newRequest)
        {
          assignRequest(request.id);
          return;
        }

        setState(() {
          openedRequestId = request.id;
        });
    }


    //Return to Requests List
    void closeRequest()
    {
        setState(() {
          openedRequestId = null;
        });
    }


    // هون بنفتح الطلب حسب حالته
    // اذا الطلب جديد بنفتح صفحة تعيين الميكانيكي
    // وهاي الصفحة ما فيها نافيجيشن بار بالتصميم

    // واذا الطلب معين او بلش فيه او خلص
    // بنفتح صفحة المتابعة جوا تاب الطلبات
    // عشان النافيجيشن بار يضل ظاهر


    // BUILD SECTION

    Widget build(BuildContext context)
    {
        return Scaffold(

          //Manager Screens
          body: IndexedStack(

            //Currently Selected Screen
            index: selectedIndex,

            children: [

              //Dashboard Screen
              DashboardScreen(

                //Open Filtered Requests
                onViewRequests: viewRequests,

                //Open Request Details
                onOpenRequest: assignRequest,
              ),

              //Requests Screen
              IndexedStack(
                index: openedRequestId == null ? 0 : 1,

                children: [

                  //Requests List
                  Scaffold(
                    body: ManagerRequestsScreen(
                      selectedFilter: requestFilter,
                      onOpenRequest: openRequest,

                      //Change Selected Filter
                      onFilterChanged: (filter) {
                        setState(() {
                          requestFilter = filter;
                        });
                      },
                    ),
                  ),

                  //Opened Request
                  if(openedRequestId != null)
                    PopScope(
                      //Android Back Button Returns to the List
                      canPop: selectedIndex != 1,
                      onPopInvokedWithResult: (didPop, result) {
                        if(!didPop) closeRequest();
                      },

                      child: ManagerRequestScreen(
                        key: ValueKey(openedRequestId),
                        requestId: openedRequestId!,
                        onBack: closeRequest,
                      ),
                    ),
                ],
              ),

              //Team Screen
              const TeamScreen(),

              //Services Screen
              const ManageServicesScreen(),
            ],
          ),


          // هون استخدمنا IndexedStack
          // عشان نحافظ على حالة كل صفحة
          // لما المانجر يتنقل بين الصفحات

          // مثلا اذا كان المانجر عامل سكرول
          // وانتقل لصفحة ثانية ورجع
          // بتضل الصفحة الاولى محتفظة بمكانها


          // BOTTOM NAVIGATION BAR SECTION

          //Bottom Navigation Bar
          bottomNavigationBar: BottomNavigationBar(

            //Currently Selected Tab
            currentIndex: selectedIndex,

            //Change Tab When Pressed
            onTap: changeTab,

            //Keep Navigation Items Fixed
            type: BottomNavigationBarType.fixed,

            //Navigation Items
            items: const [

              //Dashboard Tab
              BottomNavigationBarItem(
                icon: Icon(Icons.grid_view),
                label: "Dashboard",
              ),

              //Requests Tab
              BottomNavigationBarItem(
                icon: Icon(Icons.list),
                label: "Requests",
              ),

              //Team Tab
              BottomNavigationBarItem(
                icon: Icon(Icons.people_outline),
                label: "Team",
              ),

              //Services Tab
              BottomNavigationBarItem(
                icon: Icon(Icons.build_outlined),
                label: "Services",
              ),
            ]
          ),


          // هون بنربط كل ايقونة بالصفحة الخاصة فيها
          // عن طريق ترتيبها داخل القائمة
          // عشان هيك لازم ترتيب الايقونات يكون نفس
          // ترتيب الصفحات الموجودة داخل IndexedStack


        );
    }
}
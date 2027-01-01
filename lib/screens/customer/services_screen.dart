// Joanne (Task 2) | Screen 1 | Widgets p. 11 | Firebase p. 10 | Services home and service selection.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/app_user.dart';
import '../../models/service.dart';
import '../../services/catalog_service.dart';
import '../../services/user_service.dart';
import '../../widgets/avatar.dart';
import '../../widgets/cards/service_card.dart';
import '../../widgets/layout/logo_lockup.dart';
import '../../widgets/layout/page_heading.dart';
import 'new_request_screen.dart';

//_________________________IMPORTS_________________________


class ServicesScreen extends StatefulWidget
{
  //Open Profile Tab
  final VoidCallback onOpenProfile;

  //Constructor
  const ServicesScreen({super.key, required this.onOpenProfile});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}


class _ServicesScreenState extends State<ServicesScreen>
{
  //Services
  final users = UserService();
  final catalog = CatalogService();

  //Streams
  late final Stream<AppUser?> profileStream =
      users.getUserStream(users.currentUserId);

  late Stream<List<Service>> servicesStream = catalog.watchEnabledServices();


  // NAVIGATION SECTION

  //Start New Request
  void openService(Service service)
  {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NewRequestScreen(service: service),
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
        child: CustomScrollView
        (
          slivers:
          [
            //Logo, Profile and Page Heading
            SliverPadding
            (
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),

              sliver: SliverToBoxAdapter
              (
                child: Column
                (
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children:
                  [
                    Row
                    (
                      children:
                      [
                        Expanded(child: LogoLockup()),

                        //Customer Initials
                        profileButton(),
                      ],
                    ),

                    const SizedBox(height: 26),

                    const PageHeading
                    (
                      title: 'What does your car need?',
                      subtitle: 'A mechanic comes to you. '
                          'Pick a service to start a request.',
                    ),
                  ],
                ),
              ),
            ),

            //Available Services
            StreamBuilder<List<Service>>
            (
              stream: servicesStream,
              builder: (context, snapshot) => servicesGrid(snapshot),
            ),
          ],
        ),
      ),
    );
  }


  // PROFILE SECTION

  //Customer Initials Button
  Widget profileButton()
  {
    return StreamBuilder<AppUser?>
    (
      stream: profileStream,

      builder: (context, snapshot)
      {
        return Tooltip
        (
          message: 'Open profile',

          child: InkWell
          (
            customBorder: const CircleBorder(),
            onTap: widget.onOpenProfile,

            child: Avatar
            (
              fullName: snapshot.data?.fullName ?? '',
              size: 46,
              backgroundColor: const Color(0xFFE9E5DA),
              textColor: AppColors.ink,
            ),
          ),
        );
      },
    );
  }


  // SERVICES SECTION

  //Services Grid
  Widget servicesGrid(AsyncSnapshot<List<Service>> snapshot)
  {
    //Error
    if(snapshot.hasError)
    {
      return SliverToBoxAdapter
      (
        child: Column
        (
          children:
          [
            const Text('Unable to load services.'),

            TextButton
            (
              onPressed: ()
              {
                setState(()
                {
                  servicesStream = catalog.watchEnabledServices();
                });
              },
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    //Loading
    if(!snapshot.hasData)
    {
      return const SliverToBoxAdapter
      (
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final services = snapshot.data!;

    //Empty List
    if(services.isEmpty)
    {
      return const SliverToBoxAdapter
      (
        child: Center(child: Text('No services available right now.')),
      );
    }

    return SliverPadding
    (
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),

      sliver: SliverGrid.builder
      (
        itemCount: services.length,

        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount
        (
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,

          //Give large device text enough space
          mainAxisExtent: 104 + MediaQuery.textScalerOf(context).scale(56),
        ),

        itemBuilder: (context, index)
        {
          final service = services[index];

          return ServiceCard
          (
            service: service,
            onTap: () => openService(service),
          );
        },
      ),
    );
  }


  // الكستمر بشوف بس الخدمات المفعلة
  // واذا المانجر سكر خدمة من صفحته
  // بتختفي من هون مباشرة بدون ما نعمل refresh
}

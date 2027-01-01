// Member 3 (Task 3) | Screen 12 | Widgets p. 23 | Firebase pp. 7, 10–11 | Team availability, workload and new mechanic accounts.

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/validators.dart';
import '../../models/app_user.dart';
import '../../models/request_status.dart';
import '../../models/service_request.dart';
import '../../services/request_service.dart';
import '../../services/user_service.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/buttons/round_icon_button.dart';
import '../../widgets/cards/mechanic_select_card.dart';
import '../../widgets/cards/person_card.dart';
import '../../widgets/fields/app_text_field.dart';
import '../../widgets/fields/password_field.dart';
import '../../widgets/fields/phone_field.dart';
import '../../widgets/layout/page_heading.dart';

//_________________________IMPORTS_________________________


class TeamScreen extends StatefulWidget
{
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}


class _TeamScreenState extends State<TeamScreen>
{
  //Services
  final users = UserService();

  //Streams
  late final Stream<List<AppUser>> mechanicsStream = users.watchMechanics();

  late final Stream<List<ServiceRequest>> requestsStream =
      RequestService().watchRequests();


  // ADD MECHANIC SECTION

  //Open Add Mechanic Form
  Future<void> addMechanic() async
  {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.background,
      builder: (context) => _MechanicForm(service: users),
    );

    if(added != true || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mechanic added successfully')),
    );
  }


  // AVAILABILITY SECTION

  //Get Mechanic Status and Details
  (String, String) availability(
    AppUser mechanic,
    List<ServiceRequest> requests,
  )
  {
    final now = DateTime.now();

    //Off Today
    if(!MechanicSelectCard.availableOn(mechanic, now))
    {
      final back = DateTime.tryParse(mechanic.offUntil ?? '');

      return (
        'off_today',
        back == null
            ? 'Not working today'
            : 'Back on ${DateFormatter.shortDate(back)}',
      );
    }

    final jobs = requests.where((request)
    {
      return request.mechanicId == mechanic.uid;
    });

    //On a Job
    final current = jobs.where((job)
    {
      return job.status == RequestStatus.inProgress;
    }).firstOrNull;

    if(current != null)
    {
      final started = current.startedAt?.toDate();

      return (
        'on_a_job',
        started == null
            ? current.serviceName
            : '${current.serviceName} · started '
              '${DateFormatter.eventTime(started)}',
      );
    }

    //Available
    final today = DateFormatter.databaseDate(now);
    final count = jobs.where((job) => job.preferredDay == today).length;

    final label = count == 0 ? 'No jobs'
        : count == 1 ? '1 job' : '$count jobs';

    return ('available', '$label on ${DateFormatter.shortDate(now)}');
  }


  // عنا ثلاث حالات للميكانيكي
  // مجاز اليوم وبنعرض متى برجع
  // او بشتغل هسا على طلب وبنعرض اسم الخدمة ووقت البداية
  // او متاح وبنعرض كم شغل عنده اليوم


  // BUILD SECTION

  @override
  Widget build(BuildContext context)
  {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: StreamBuilder<List<AppUser>>(
          stream: mechanicsStream,

          builder: (context, mechanics) => StreamBuilder<List<ServiceRequest>>(
            stream: requestsStream,
            builder: (context, requests) => teamList(mechanics, requests),
          ),
        ),
      ),
    );
  }


  //Mechanics List
  Widget teamList(
    AsyncSnapshot<List<AppUser>> mechanics,
    AsyncSnapshot<List<ServiceRequest>> requests,
  )
  {
    final team = mechanics.data;
    final ready = team != null && requests.hasData;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        //Page Heading and Add Mechanic
        PageHeading(
          title: 'Team',
          subtitle: team == null ? null
              : '${team.length} ${team.length == 1 ? 'mechanic' : 'mechanics'}',
          trailing: RoundIconButton(
            icon: Icons.add,
            tooltip: 'Add mechanic',
            backgroundColor: AppColors.primary,
            iconColor: AppColors.white,
            iconSize: 24,
            onPressed: addMechanic,
          ),
        ),

        const SizedBox(height: 18),

        //Error
        if(mechanics.hasError || requests.hasError)
          const Center(child: Text('Unable to load the team.'))

        //Loading
        else if(!ready)
          const Center(child: CircularProgressIndicator())

        //Empty List
        else if(team.isEmpty)
          const Center(child: Text('No mechanics yet.'))

        //Mechanics
        else
          for(final mechanic in team)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: mechanicCard(mechanic, requests.data!),
            ),
      ],
    );
  }


  //Mechanic Card
  Widget mechanicCard(AppUser mechanic, List<ServiceRequest> requests)
  {
    final (status, details) = availability(mechanic, requests);

    return PersonCard(
      fullName: mechanic.fullName,
      subtitle: details,
      status: status,
    );
  }
}


//Add Mechanic Form
class _MechanicForm extends StatefulWidget
{
  final UserService service;

  const _MechanicForm({required this.service});

  @override
  State<_MechanicForm> createState() => _MechanicFormState();
}


class _MechanicFormState extends State<_MechanicForm>
{
  //Form
  final formKey = GlobalKey<FormState>();

  //Controllers
  final fullName = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();

  //Form Status
  bool saving = false;
  String? errorText;


  // DISPOSE SECTION

  @override
  void dispose()
  {
    fullName.dispose();
    email.dispose();
    phone.dispose();
    password.dispose();

    super.dispose();
  }


  // SAVE SECTION

  //Create Mechanic Account
  Future<void> save() async
  {
    if(saving || !formKey.currentState!.validate()) return;

    setState(()
    {
      saving = true;
      errorText = null;
    });

    try
    {
      await widget.service.createMechanic(
        fullName: fullName.text,
        email: email.text,
        phone: '+962${phone.text.trim()}',
        password: password.text,
      );

      if(mounted) Navigator.pop(context, true);
    }
    on FirebaseFunctionsException catch(error)
    {
      showError(switch(error.code)
      {
        'already-exists' => 'This email already has an account.',
        'permission-denied' => 'Only an active manager can add mechanics.',
        'invalid-argument' => 'Please check the mechanic details.',
        'not-found' => 'Adding mechanics is not available on this project yet.',
        _ => 'Unable to add this mechanic. Please try again.',
      });
    }
    catch(error)
    {
      showError('Unable to add this mechanic. Please try again.');
    }
  }


  // الديمو على Spark ما فيه Cloud Functions
  // فاذا الفنكشن مش موجودة بنوضح للمانجر السبب
  // وبنستخدم حسابات الميكانيكي الموجودة


  //Show Form Error
  void showError(String text)
  {
    if(!mounted) return;

    setState(()
    {
      saving = false;
      errorText = text;
    });
  }


  // BUILD SECTION

  @override
  Widget build(BuildContext context)
  {
    return PopScope(
      canPop: !saving,

      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 24),

        child: Form(
          key: formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //Form Title
              Text(
                'Add a mechanic',
                style: AppTextStyles.heading.copyWith(fontSize: 21),
              ),

              const SizedBox(height: 18),

              //Full Name
              AppTextField(
                label: 'Full name',
                hint: 'Mechanic name',
                controller: fullName,
                validator: Validators.fullName,
              ),

              const SizedBox(height: 14),

              //Email
              AppTextField(
                label: 'Email',
                hint: 'name@example.com',
                controller: email,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),

              const SizedBox(height: 14),

              //Phone Number
              PhoneField(controller: phone),

              const SizedBox(height: 14),

              //Temporary Password
              PasswordField(
                label: 'Password',
                hint: 'At least 8 characters',
                controller: password,
                validator: Validators.newPassword,
              ),

              //Form Error
              if(errorText != null) ...[
                const SizedBox(height: 14),
                Text(
                  errorText!,
                  style: AppTextStyles.label.copyWith(color: Colors.red),
                ),
              ],

              const SizedBox(height: 20),

              //Save Mechanic
              PrimaryButton(
                text: 'Add mechanic',
                isLoading: saving,
                onPressed: save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

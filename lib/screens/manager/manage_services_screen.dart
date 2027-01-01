// Member 3 (Task 3) | Screen 13 | Widgets p. 24 | Firebase p. 10 | Manager service list, switches and add action.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/service_icons.dart';
import '../../core/utils/validators.dart';
import '../../models/service.dart';
import '../../services/catalog_service.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/service_switch_row.dart';
import '../../widgets/fields/app_text_field.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/service_icon_tile.dart';

//_________________________IMPORTS_________________________


class ManageServicesScreen extends StatefulWidget
{
  const ManageServicesScreen({super.key});

  @override
  State<ManageServicesScreen> createState() => _ManageServicesScreenState();
}


class _ManageServicesScreenState extends State<ManageServicesScreen>
{
  //Services
  final catalog = CatalogService();

  //All Services
  late final Stream<List<Service>> servicesStream = catalog.watchServices();

  //Services Being Updated
  final Set<String> updating = {};


  // SWITCH SECTION

  //Enable or Disable Service
  Future<void> toggleService(Service service, bool enabled) async
  {
    setState(() => updating.add(service.id));

    try
    {
      await catalog.toggleService(service.id, enabled);
    }
    catch(error)
    {
      showMessage('Unable to update ${service.name}.');
    }
    finally
    {
      if(mounted) setState(() => updating.remove(service.id));
    }
  }


  // بنوقف السويتش لحد ما يخلص التحديث
  // عشان المانجر ما يكبس عليه كذا مرة ورا بعض


  // ADD SERVICE SECTION

  //Open Add Service Form
  Future<void> addService(List<Service> services) async
  {
    //Add the new service at the end of the list
    final nextOrder = services.isEmpty ? 1 : services.last.sortOrder + 1;

    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.background,
      builder: (context) => _ServiceForm(
        catalog: catalog,
        sortOrder: nextOrder,
      ),
    );

    if(added == true) showMessage('Service added successfully');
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
    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: StreamBuilder<List<Service>>(
          stream: servicesStream,

          builder: (context, snapshot)
          {
            final services = snapshot.data;

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    children: [
                      //Page Heading
                      const PageHeading(
                        title: 'Services',
                        subtitle: 'Customers can book the services '
                            'that are switched on.',
                      ),

                      const SizedBox(height: 18),

                      //Error
                      if(snapshot.hasError)
                        const Center(child: Text('Unable to load services.'))

                      //Loading
                      else if(services == null)
                        const Center(child: CircularProgressIndicator())

                      //Empty List
                      else if(services.isEmpty)
                        const Center(child: Text('No services yet.'))

                      //Services List
                      else
                        for(final service in services)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: ServiceSwitchRow(
                              service: service,
                              leading: ServiceIconTile(icon: service.icon),
                              onChanged: updating.contains(service.id)
                                  ? null
                                  : (value) => toggleService(service, value),
                            ),
                          ),
                    ],
                  ),
                ),

                //Add Service Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: PrimaryButton(
                    text: 'Add a service',
                    onPressed: services == null
                        ? null
                        : () => addService(services),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}


//Add Service Form
class _ServiceForm extends StatefulWidget
{
  final CatalogService catalog;
  final int sortOrder;

  const _ServiceForm({required this.catalog, required this.sortOrder});

  @override
  State<_ServiceForm> createState() => _ServiceFormState();
}


class _ServiceFormState extends State<_ServiceForm>
{
  //Form
  final formKey = GlobalKey<FormState>();

  //Controllers
  final name = TextEditingController();
  final duration = TextEditingController();

  //Selected Icon
  String icon = ServiceIcons.all.keys.first;

  //Form Status
  bool saving = false;
  String? errorText;


  // DISPOSE SECTION

  @override
  void dispose()
  {
    name.dispose();
    duration.dispose();

    super.dispose();
  }


  // SAVE SECTION

  //Validate Service Duration
  String? validateDuration(String? value)
  {
    final minutes = int.tryParse(value?.trim() ?? '');

    if(minutes == null || minutes < 1 || minutes > 1440)
    {
      return 'Enter the duration in minutes';
    }

    return null;
  }


  //Save New Service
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
      await widget.catalog.addService(
        Service(
          id: '',
          name: name.text.trim(),
          icon: icon,
          durationMin: int.parse(duration.text.trim()),
          enabled: true,
          sortOrder: widget.sortOrder,
        ),
      );

      if(mounted) Navigator.pop(context, true);
    }
    catch(error)
    {
      if(!mounted) return;

      setState(()
      {
        saving = false;
        errorText = 'Unable to add this service. Please try again.';
      });
    }
  }


  // الخدمة الجديدة بتنضاف مفعلة وباخر القائمة
  // واذا المانجر ما بده الكستمر يشوفها هسا
  // بقدر يسكرها من السويتش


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
                'Add a service',
                style: AppTextStyles.heading.copyWith(fontSize: 21),
              ),

              const SizedBox(height: 18),

              //Service Name
              AppTextField(
                label: 'Service name',
                hint: 'Oil change',
                controller: name,
                validator: Validators.requiredField,
              ),

              const SizedBox(height: 14),

              //Estimated Duration
              AppTextField(
                label: 'Duration in minutes',
                hint: '45',
                controller: duration,
                keyboardType: TextInputType.number,
                validator: validateDuration,
              ),

              const SizedBox(height: 14),

              //Service Icon
              Text('Icon', style: AppTextStyles.label),

              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                children: [
                  for(final item in ServiceIcons.all.entries)
                    IconButton(
                      tooltip: item.key,
                      isSelected: item.key == icon,
                      onPressed: () => setState(() => icon = item.key),

                      //Selected Icon Colors
                      style: IconButton.styleFrom(
                        backgroundColor: item.key == icon
                            ? AppColors.ink : AppColors.peach,
                        foregroundColor: item.key == icon
                            ? AppColors.white : AppColors.primary,
                      ),

                      icon: Icon(item.value),
                    ),
                ],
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

              //Save Service
              PrimaryButton(
                text: 'Add service',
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

// Yousef (Task 1) | Screen 7 | Widgets p. 18 | Firebase pp. 4, 10 | Customer profile, vehicles, addresses, notifications and sign out.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
import '../../models/address.dart';
import '../../models/app_user.dart';
import '../../models/vehicle.dart';
import '../../services/address_service.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../services/vehicle_service.dart';
import '../../widgets/avatar.dart';
import '../../widgets/layout/menu_row.dart';
import '../../services/notification_service.dart';

class CustomerProfileScreen extends StatefulWidget
{
  const CustomerProfileScreen({super.key});

  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen>
{
  //Services
  final auth = AuthService();
  final users = UserService();
  final vehicles = VehicleService();
  final addresses = AddressService();
  final notificationService = NotificationService();

  // Keep the same subscriptions when the screen rebuilds.
  late final Stream<AppUser?> profileStream;
  late final Stream<List<Vehicle>> vehicleStream;
  late final Stream<List<Address>> addressStream;
  bool signingOut = false;

  @override
  void initState()
  {
    super.initState();
    profileStream = users.getUserStream(users.currentUserId);
    vehicleStream = vehicles.watchVehicles();
    addressStream = addresses.watchAddresses();
  }

  void message(String text)
  {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> signOut() async
  {
    if (signingOut) return;
    setState(() => signingOut = true);
    try
    {
      // RoleGate returns to Sign In when the session ends.
      await auth.signOut();
    }
    catch (error)
    {
      if (!mounted) return;
      setState(() => signingOut = false);
      message('Unable to sign out. Please try again.');
    }
  }

  //Add or Edit Vehicle
  Future<void> addVehicle([Vehicle? vehicle]) async
  {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _VehicleForm(
        service: vehicles,
        vehicle: vehicle,
      ),
    );

    if(saved == true)
    {
      message(
        vehicle == null
            ? 'Vehicle added successfully'
            : 'Vehicle updated successfully',
      );
    }
  }

  //Add or Edit Address
  Future<void> addAddress([Address? address]) async
  {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AddressForm(
        service: addresses,
        address: address,
      ),
    );

    if(saved == true)
    {
      message(
        address == null
            ? 'Address added successfully'
            : 'Address updated successfully',
      );
    }
  }

  //Delete Vehicle
  Future<void> deleteVehicle(Vehicle vehicle) async
  {
    final confirmed = await confirmDelete(
      'Delete vehicle?',
      '${vehicle.displayName}?\n\nPlate: ${vehicle.plate}',
    );

    if(!confirmed) return;

    try
    {
      await vehicles.deleteVehicle(vehicle.id);

      message('Vehicle deleted successfully');
    }
    catch(error)
    {
      message('Unable to delete vehicle');
    }
  }

  //Delete Address
  Future<void> deleteAddress(Address address) async
  {
    final confirmed = await confirmDelete(
      'Delete address?',
      '${address.label}?\n\n${address.fullAddress}',
    );

    if(!confirmed) return;

    try
    {
      await addresses.deleteAddress(address.id);

      message('Address deleted successfully');
    }
    catch(error)
    {
      message('Unable to delete address');
    }
  }

  // الطلبات القديمة ما بتتأثر لما نحذف العنوان
  // لانه كل طلب فيه نسخة خاصة من العنوان

  //Confirm Delete
  Future<bool> confirmDelete(String title, String details) async
  {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context)
      {
        return AlertDialog
        (
          title: Text(title),

          content: Text(
            'Are you sure you want to delete $details\n\n'
            'This action cannot be undone.',
          ),

          actions:
          [
            //Cancel
            TextButton(
              onPressed: ()
              {
                Navigator.pop(context, false);
              },
              child: Text('Cancel'),
            ),

            //Delete
            TextButton(
              onPressed: ()
              {
                Navigator.pop(context, true);
              },
              child: Text(
                'Delete',
                style: TextStyle(
                  color: Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );

    return confirmed == true && mounted;
  }

  //Edit and Delete Menu
  Widget optionsMenu({
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  })
  {
    return PopupMenuButton<String>
    (
      icon: Icon(
        Icons.more_vert,
        color: AppColors.ink,
      ),

      onSelected: (value)
      {
        if(value == 'edit')
        {
          onEdit();
        }
        else if(value == 'delete')
        {
          onDelete();
        }
      },

      itemBuilder: (context)
      {
        return
        [
          //Edit Option
          PopupMenuItem(
            value: 'edit',
            child: Row(
              children:
              [
                Icon(Icons.edit_outlined),
                SizedBox(width: 12),
                Text('Edit'),
              ],
            ),
          ),

          //Delete Option
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children:
              [
                Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                SizedBox(width: 12),
                Text(
                  'Delete',
                  style: TextStyle(
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ),
        ];
      },
    );
  }

  Future<void> notifications(bool current) async
  {
    final value = await showModalBottomSheet<bool>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: SwitchListTile(
            title: Text('Notifications', style: AppTextStyles.title),
            subtitle: const Text('Receive updates about your requests.'),
            value: current,
            onChanged: (enabled) => Navigator.pop(context, enabled),
          ),
        ),
      ),
    );
    if (!mounted || value == null || value == current) return;
    try
    {
      //Enable Notifications
      if(value)
      {
        final enabled = await notificationService.enableNotifications();
        if(!enabled)
        {
          message('Unable to enable notifications. '
              'Check your device permissions.');
          return;
        }
        message('Notifications enabled successfully.');

      }
      //Disable Notifications
      else
      {
        await notificationService.disableNotifications();
        message('Notifications disabled successfully.');
      }
    }
    catch (error)
    {
      message('Could not update notification settings.');
    }
  }
  // هون حسب القيمة اللي اختارها اليوزر
  // بنحدد اذا بدنا نفعل الاشعارات او نوقفها
  // اذا فعلهم بنسجل الجهاز بالفايربيس
  // واذا سكرهم بنحذف تسجيل الجهاز
  // وبالحالتين بنحدث اعدادات الحساب

  @override
  Widget build(BuildContext context)
  {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: StreamBuilder<AppUser?>(
          stream: profileStream,
          builder: (context, snapshot)
          {
            if (signingOut || snapshot.connectionState == ConnectionState.waiting)
            {
              return const Center(child: CircularProgressIndicator());
            }

            final user = snapshot.data;
            if (snapshot.hasError || user == null || !user.active)
            {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Unable to load your profile.'),
                    TextButton(onPressed: signOut, child: const Text('Sign out')),
                  ],
                ),
              );
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                Row(
                  children: [
                    Avatar(
                      fullName: user.fullName,
                      size: 64,
                      backgroundColor: const Color(0xFFE9E5DA),
                      textColor: AppColors.ink,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.fullName,
                            style: AppTextStyles.title.copyWith(fontSize: 22)),
                          const SizedBox(height: 3),
                          Text(user.email, style: AppTextStyles.small),
                        ],
                      ),
                    ),
                  ],
                ),

                section('MY VEHICLES'),
                records<Vehicle>(
                  stream: vehicleStream,
                  name: 'vehicles',
                  row: (vehicle) => detail(
                    Icons.directions_car_outlined,
                    'Plate ${vehicle.plate}',
                    vehicle.displayName,
                    trailing: optionsMenu(
                      onEdit: () => addVehicle(vehicle),
                      onDelete: () => deleteVehicle(vehicle),
                    ),
                  ),
                  action: addRow('Add a vehicle', () => addVehicle()),
                ),

                section('SAVED ADDRESSES'),
                records<Address>(
                  stream: addressStream,
                  name: 'addresses',
                  row: (address) => detail(
                    Icons.location_on_outlined,
                    address.label,
                    address.fullAddress,
                    trailing: optionsMenu(
                      onEdit: () => addAddress(address),
                      onDelete: () => deleteAddress(address),
                    ),
                  ),
                  action: addRow('Add an address', () => addAddress()),
                ),

                const SizedBox(height: 16),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      MenuRow(
                        icon: Icons.notifications_none_outlined,
                        title: 'Notifications',
                        onTap: () => notifications(user.notificationsOn),
                      ),
                      MenuRow(
                        icon: Icons.logout,
                        title: 'Sign out',
                        isSignOut: true,
                        showDivider: false,
                        trailing: const Icon(Icons.chevron_right,
                          color: AppColors.toggleGrey),
                        onTap: signOut,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget section(String title)
  {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(title, style: AppTextStyles.label.copyWith(
        fontSize: 13, letterSpacing: 0.6, color: const Color(0xFF555B66))),
    );
  }

  Widget detail(IconData icon, String label, String value, {Widget? trailing})
  {
    return ListTile
    (
      leading: Icon(
        icon,
        color: const Color(0xFF555B66),
      ),

      minLeadingWidth: 20,

      title: Text(
        label,
        style: AppTextStyles.small,
      ),

      subtitle: Text(
        value,
        style: AppTextStyles.title,
      ),

      trailing: trailing,
    );
  }

  //Add Button Under the List
  Widget addRow(String text, VoidCallback onTap)
  {
    return ListTile(
      onTap: onTap,
      leading: const Icon(Icons.add, color: AppColors.primary),
      minLeadingWidth: 20,
      title: Text(text,
        style: AppTextStyles.title.copyWith(color: AppColors.primary)),
    );
  }

  // Each list can load or fail independently.
  Widget records<T>({
    required Stream<List<T>> stream,
    required String name,
    required Widget Function(T) row,
    Widget? action,
  })
  {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: StreamBuilder<List<T>>(
        stream: stream,
        builder: (context, snapshot)
        {
          final items = snapshot.data ?? <T>[];
          return Column(
            children: [
              if (snapshot.hasError)
                ListTile(title: Text('Could not load your $name.'))
              else if (!snapshot.hasData)
                const LinearProgressIndicator()
              else if (items.isEmpty)
                ListTile(title: Text('No saved $name yet.'))
              else
                for (final item in items) ...[
                  row(item),
                  if (item != items.last || action != null)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                ],
              if (action != null) action,
            ],
          );
        },
      ),
    );
  }
}

class _VehicleForm extends StatefulWidget
{
  final VehicleService service;
  final Vehicle? vehicle;

  const _VehicleForm({required this.service, this.vehicle});

  @override
  State<_VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends State<_VehicleForm>
{
  final formKey = GlobalKey<FormState>();
  final values = <String, String>{};
  bool saving = false;
  String? errorText;

  //Load Vehicle Information
  @override
  void initState()
  {
    super.initState();

    final vehicle = widget.vehicle;

    if(vehicle != null)
    {
      values['Make'] = vehicle.make;
      values['Model'] = vehicle.model;
      values['Year'] = vehicle.year.toString();
      values['Plate'] = vehicle.plate;
    }
  }

  //Add or Update Vehicle
  Future<void> save() async
  {
    if (saving || !formKey.currentState!.validate()) return;
    formKey.currentState!.save();
    setState(()
    {
      saving = true;
      errorText = null;
    });

    try
    {
      final vehicle = Vehicle(
        id: widget.vehicle?.id ?? '',
        make: values['Make']!,
        model: values['Model']!,
        year: int.parse(values['Year']!),
        plate: values['Plate']!,
      );

      if(widget.vehicle == null)
      {
        await widget.service.addVehicle(vehicle);
      }
      else
      {
        await widget.service.updateVehicle(vehicle);
      }

      if (mounted) Navigator.pop(context, true);
    }
    catch (error)
    {
      if (!mounted) return;
      setState(()
      {
        saving = false;
        errorText = 'Could not save this vehicle. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context)
  {
    return PopScope(
      canPop: !saving,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20, 24, 20, MediaQuery.viewInsetsOf(context).bottom + 24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.vehicle == null ? 'Add a vehicle' : 'Edit vehicle',
                  style: AppTextStyles.title,
                ),
                for (final label in ['Make', 'Model', 'Year', 'Plate']) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    initialValue: values[label],
                    enabled: !saving,
                    decoration: InputDecoration(labelText: label),
                    keyboardType: label == 'Year'
                        ? TextInputType.number : TextInputType.text,
                    textInputAction: label == 'Plate'
                        ? TextInputAction.done : TextInputAction.next,
                    validator: (input)
                    {
                      final value = input?.trim() ?? '';
                      if (value.isEmpty) return 'Enter the ${label.toLowerCase()}.';
                      if (value.length > 300) return 'Use 300 characters or fewer.';
                      if (label == 'Year')
                      {
                        final year = int.tryParse(value);
                        if (year == null || year < 1886 || year > DateTime.now().year + 1)
                        {
                          return 'Enter a valid model year.';
                        }
                      }
                      return null;
                    },
                    onSaved: (value) => values[label] = value!.trim(),
                  ),
                ],
                if (errorText != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(errorText!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: saving ? null : save,
                  child: Text(
                    saving ? 'Saving…' :
                    widget.vehicle == null ? 'Save vehicle' : 'Save changes',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddressForm extends StatefulWidget
{
  final AddressService service;
  final Address? address;

  const _AddressForm({required this.service, this.address});

  @override
  State<_AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<_AddressForm>
{
  final formKey = GlobalKey<FormState>();
  bool saving = false;
  String? errorText;

  //Load Address Information
  late final label = TextEditingController(text: widget.address?.label);
  late final house = TextEditingController(text: widget.address?.house);
  late final street = TextEditingController(text: widget.address?.streetLine);

  @override
  void dispose()
  {
    label.dispose();
    house.dispose();
    street.dispose();
    super.dispose();
  }

  //Add or Update Address
  Future<void> save() async
  {
    if (saving || !formKey.currentState!.validate()) return;
    setState(()
    {
      saving = true;
      errorText = null;
    });

    try
    {
      final old = widget.address;
      final entered = Address.fromInput(house: house.text, street: street.text);

      final address = Address(
        id: old?.id ?? '',
        label: label.text.trim(),
        house: entered.house,
        street: entered.street,
        area: entered.area,

        //Keep the map location when only the label changed
        geo: entered.fullAddress == old?.fullAddress ? old?.geo : null,
      );

      if(old == null)
      {
        await widget.service.addAddress(address);
      }
      else
      {
        await widget.service.updateAddress(address);
      }

      if (mounted) Navigator.pop(context, true);
    }
    catch (error)
    {
      if (!mounted) return;
      setState(()
      {
        saving = false;
        errorText = 'Could not save this address. Please try again.';
      });
    }
  }

  //Address Field
  Widget field(
    String title,
    String hint,
    TextEditingController controller, {
    String? Function(String?) validator = Validators.requiredField,
    bool last = false,
  })
  {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: TextFormField(
        controller: controller,
        enabled: !saving,
        decoration: InputDecoration(labelText: title, hintText: hint),
        textCapitalization: TextCapitalization.words,
        textInputAction: last ? TextInputAction.done : TextInputAction.next,
        validator: (value) => (value ?? '').trim().length > 300
            ? 'Use 300 characters or fewer.'
            : validator(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context)
  {
    return PopScope(
      canPop: !saving,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20, 24, 20, MediaQuery.viewInsetsOf(context).bottom + 24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.address == null ? 'Add an address' : 'Edit address',
                  style: AppTextStyles.title,
                ),
                field('Label', 'Home or Work', label),
                field('House', 'Building 12', house),
                field(
                  'Street and area',
                  'Rainbow Street, Jabal Amman',
                  street,
                  validator: Validators.streetAndArea,
                  last: true,
                ),
                if (errorText != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(errorText!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: saving ? null : save,
                  child: Text(
                    saving ? 'Saving…' :
                    widget.address == null ? 'Save address' : 'Save changes',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// نفس فكرة فورم السيارة
// والشارع والمنطقة بنفس الخانة مثل صفحة الطلب
// عشان العنوان المحفوظ يعبي الطلب بدون ما الكستمر يكتب اشي

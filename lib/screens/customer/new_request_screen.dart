// Joanne (Task 2) | Screen 2 | Widgets pp. 12–13 | Firebase pp. 7, 10 | New request with vehicle, address, phone and appointment fields.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/validators.dart';
import '../../models/address.dart';
import '../../models/service.dart';
import '../../models/vehicle.dart';
import '../../services/address_service.dart';
import '../../services/request_service.dart';
import '../../services/user_service.dart';
import '../../services/vehicle_service.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/cards/notice_card.dart';
import '../../widgets/date_sheet.dart';
import '../../widgets/fields/app_text_field.dart';
import '../../widgets/fields/dropdown_field.dart';
import '../../widgets/fields/phone_field.dart';
import '../../widgets/filter_chip_row.dart';
import '../../widgets/layout/section_label.dart';
import '../../widgets/layout/title_bar.dart';
import '../../widgets/service_icon_tile.dart';
import 'request_sent_screen.dart';

//_________________________IMPORTS_________________________


class NewRequestScreen extends StatefulWidget
{
  //Selected Service
  final Service service;

  //Constructor
  const NewRequestScreen({super.key, required this.service});

  @override
  State<NewRequestScreen> createState() => _NewRequestScreenState();
}


class _NewRequestScreenState extends State<NewRequestScreen>
{
  //Services
  final requestService = RequestService();
  final vehicleService = VehicleService();
  final addressService = AddressService();
  final userService = UserService();

  //Form
  final formKey = GlobalKey<FormState>();

  //Vehicle Controllers
  final make = TextEditingController();
  final model = TextEditingController();
  final year = TextEditingController();
  final plate = TextEditingController();

  //Location Controllers
  final house = TextEditingController();
  final street = TextEditingController();
  final phone = TextEditingController();
  final addressLabel = TextEditingController();

  //Saved Customer Information
  List<Vehicle> vehicles = [];
  List<Address> addresses = [];
  Vehicle? selectedVehicle;
  Address? selectedAddress;
  bool saveAddress = false;

  //Appointment
  DateTime? day;
  int? hour;

  //Form Status
  bool loading = true;
  bool sending = false;


  //Appointment Hours
  //TODO: Confirm the working hours with the team
  static const int firstHour = 9;
  static const int lastHour = 17;


  // الاوقات مش موجودة بالتصميم
  // فحطينا مواعيد كل ساعة من 9 الصبح لحد 5 المسا
  // واذا اتفقنا على اوقات ثانية بنغيرها من هون بس


  // INITIALIZATION SECTION

  @override
  void initState()
  {
    super.initState();

    loadSavedInformation();
  }


  //Load Saved Vehicles, Addresses and Phone
  Future<void> loadSavedInformation() async
  {
    try
    {
      final (savedVehicles, savedAddresses, user) = await
      (
        vehicleService.getVehicles(),
        addressService.getAddresses(),
        userService.getCurrentUser(),
      ).wait;

      if(!mounted) return;

      vehicles = savedVehicles;
      addresses = savedAddresses;

      if(vehicles.isNotEmpty) useVehicle(vehicles.first);
      if(addresses.isNotEmpty) useAddress(addresses.first);

      //Phone field shows the number without the country code
      phone.text = (user?.phone ?? '').replaceFirst(RegExp(r'^(\+962|0)'), '');
    }
    catch(error)
    {
      showMessage('Unable to load your saved details. You can type them.');
    }
    finally
    {
      if(mounted) setState(() => loading = false);
    }
  }


  // هون بنعبي الفورم من معلومات الكستمر المحفوظة
  // واذا صار مشكلة بالتحميل ما بنوقفه
  // بنخليه يعبي المعلومات بايده ويكمل الطلب


  // DISPOSE SECTION

  @override
  void dispose()
  {
    for(final controller in [make, model, year, plate, house, street, phone, addressLabel])
    {
      controller.dispose();
    }

    super.dispose();
  }


  // SAVED INFORMATION SECTION

  //Fill Vehicle Fields
  void useVehicle(Vehicle vehicle)
  {
    selectedVehicle = vehicle;

    make.text = vehicle.make;
    model.text = vehicle.model;
    year.text = '${vehicle.year}';
    plate.text = vehicle.plate;
  }


  //Fill Address Fields
  void useAddress(Address address)
  {
    selectedAddress = address;

    house.text = address.house;
    street.text = address.streetLine;
  }


  //Get Entered Address
  Address get enteredAddress
  {
    final saved = selectedAddress;

    //Keep the map location when the saved address was not edited
    if(saved != null &&
        house.text == saved.house &&
        street.text == saved.streetLine)
    {
      return saved;
    }

    return Address.fromInput(house: house.text, street: street.text);
  }


  //Check if the Address is Not Saved Yet
  bool get isNewAddress
  {
    final entered = enteredAddress.fullAddress;

    return !addresses.any((item) => item.fullAddress == entered);
  }


  //Save Address for Next Time
  Future<void> saveNewAddress(Address address) async
  {
    final messenger = ScaffoldMessenger.of(context);

    try
    {
      await addressService.addAddress(
        Address(
          id: '',
          label: addressLabel.text.trim(),
          house: address.house,
          street: address.street,
          area: address.area,
        ),
      );
    }
    catch(error)
    {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Your request was sent, but the address was not saved.'),
        ),
      );
    }
  }


  // بنحفظ العنوان بعد ما ينبعث الطلب
  // واذا ما انحفظ الطلب بضل مبعوث عادي


  // اذا الكستمر عدل العنوان المحفوظ
  // ما بنبعث احداثيات العنوان القديم
  // عشان الميكانيكي ما يروح على مكان غلط


  // APPOINTMENT SECTION

  //Available Hours on the Selected Day
  List<int> get availableHours
  {
    final now = DateTime.now();

    return
    [
      for(int value = firstHour; value <= lastHour; value++)
        if(day == null || day!.copyWith(hour: value).isAfter(now)) value,
    ];
  }


  //Format Selected Hour
  String hourLabel(int value)
  {
    return DateFormatter.appointmentTime(DateTime(2026, 1, 1, value));
  }


  //Choose Preferred Date
  Future<void> chooseDate() async
  {
    final selected = await showDateSheet(context, selected: day);

    if(selected == null || !mounted) return;

    setState(()
    {
      day = selected;

      //Remove a time that already passed
      if(!availableHours.contains(hour)) hour = null;
    });
  }


  //Choose Preferred Time
  Future<void> chooseTime() async
  {
    final hours = availableHours;

    if(hours.isEmpty)
    {
      showMessage('No times left on this day. Choose another date.');
      return;
    }

    final selected = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: AppColors.white,

      builder: (context) => ListView
      (
        shrinkWrap: true,
        children:
        [
          ListTile(title: Text('Preferred time', style: AppTextStyles.title)),

          for(final value in hours)
            ListTile
            (
              title: Text(hourLabel(value)),
              selected: value == hour,
              trailing: value == hour ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, value),
            ),
        ],
      ),
    );

    if(selected == null || !mounted) return;

    setState(() => hour = selected);
  }


  // SUBMIT SECTION

  //Send Request
  Future<void> submit() async
  {
    if(sending) return;

    //Check Form Fields
    if(!formKey.currentState!.validate())
    {
      showMessage('Please check the highlighted fields.');
      return;
    }

    //Check Appointment
    if(day == null || hour == null)
    {
      showMessage('Please choose a preferred date and time.');
      return;
    }

    //The time may pass while the form is open
    if(!availableHours.contains(hour))
    {
      setState(() => hour = null);
      showMessage('This time has passed. Please choose another one.');
      return;
    }

    setState(() => sending = true);

    final address = enteredAddress;
    final shouldSave = saveAddress && isNewAddress;

    try
    {
      final id = await requestService.createRequest(
        service: widget.service,

        vehicle: Vehicle(
          id: '',
          make: make.text.trim(),
          model: model.text.trim(),
          year: int.parse(year.text.trim()),
          plate: plate.text.trim(),
        ),

        address: address,
        contactPhone: '+962${phone.text.trim()}',
        preferredAt: day!.copyWith(hour: hour),
      );

      if(!mounted) return;

      //Do not keep the customer waiting for this
      if(shouldSave) saveNewAddress(address);

      //Open Confirmation Screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => RequestSentScreen(requestId: id),
        ),
      );
    }
    on StateError catch(error)
    {
      if(!mounted) return;
      setState(() => sending = false);
      showMessage(error.message);
    }
    on FirebaseException catch(error)
    {
      //Show the Reason in the Console
      debugPrint('Unable to send request: ${error.code}');

      if(!mounted) return;
      setState(() => sending = false);
      showMessage(switch(error.code)
      {
        'permission-denied' =>
          'Firebase did not allow this request (permission denied).',
        'unavailable' =>
          'No connection. Please check your internet and try again.',
        _ => 'Unable to send your request (${error.code}).',
      });
    }
    catch(error)
    {
      if(!mounted) return;
      setState(() => sending = false);
      showMessage('Unable to send your request. Please try again.');
    }
  }


  // استخدمنا pushReplacement بدل push
  // عشان لما يكبس رجوع من صفحة التأكيد
  // يرجع على الخدمات وما يرجع على الفورم ويبعث الطلب مرة ثانية


  //Show Message
  void showMessage(String text)
  {
    if(!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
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
        child: Form
        (
          key: formKey,

          child: SingleChildScrollView
          (
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),

            child: Column
            (
              crossAxisAlignment: CrossAxisAlignment.start,

              children:
              [
                //Page Title
                const TitleBar(title: 'New request'),

                const SizedBox(height: 18),

                //Loading
                if(loading)
                  const Center(child: CircularProgressIndicator())
                else ...
                [
                  selectedService(),
                  ...vehicleSection(),
                  ...locationSection(),
                  ...appointmentSection(),

                  const SizedBox(height: 24),

                  //Submit Request
                  PrimaryButton
                  (
                    text: 'Submit request',
                    isLoading: sending,
                    onPressed: submit,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }


  //Section Title
  Widget section(String title)
  {
    return Padding
    (
      padding: const EdgeInsets.only(top: 26, bottom: 12),
      child: SectionLabel(text: title),
    );
  }


  //Selected Service Card
  Widget selectedService()
  {
    return InfoCard
    (
      children:
      [
        ListTile
        (
          contentPadding: const EdgeInsets.all(14),
          leading: ServiceIconTile(icon: widget.service.icon),
          title: Text(widget.service.name, style: AppTextStyles.title),
          subtitle: Text
          (
            '${widget.service.durationLabel} · At your location',
            style: AppTextStyles.small,
          ),
        ),
      ],
    );
  }


  // VEHICLE SECTION

  List<Widget> vehicleSection()
  {
    return
    [
      section('Your vehicle'),

      //Choose Saved Vehicle
      if(vehicles.length > 1) ...
      [
        FilterChipRow
        (
          selected: selectedVehicle?.id ?? '',
          options: {for(final item in vehicles) item.id: item.displayName},
          onChanged: (id) => setState(()
          {
            useVehicle(vehicles.firstWhere((item) => item.id == id));
          }),
        ),
        const SizedBox(height: 12),
      ],

      twoColumns
      (
        AppTextField
        (
          label: 'Make',
          hint: 'Toyota',
          controller: make,
          validator: Validators.requiredField,
        ),
        AppTextField
        (
          label: 'Model',
          hint: 'Camry',
          controller: model,
          validator: Validators.requiredField,
        ),
      ),

      const SizedBox(height: 14),

      twoColumns
      (
        AppTextField
        (
          label: 'Year',
          hint: '2019',
          controller: year,
          keyboardType: TextInputType.number,
          validator: Validators.year,
        ),
        AppTextField
        (
          label: 'Plate number',
          hint: '23-45678',
          controller: plate,
          validator: Validators.requiredField,
        ),
      ),
    ];
  }


  //Two Fields in One Row
  Widget twoColumns(Widget first, Widget second)
  {
    return Row
    (
      crossAxisAlignment: CrossAxisAlignment.start,
      children:
      [
        Expanded(child: first),
        const SizedBox(width: 12),
        Expanded(child: second),
      ],
    );
  }


  // LOCATION SECTION

  List<Widget> locationSection()
  {
    return
    [
      section('Location'),

      //Choose Saved Address
      if(addresses.length > 1) ...
      [
        FilterChipRow
        (
          selected: selectedAddress?.id ?? '',
          options: {for(final item in addresses) item.id: item.label},
          onChanged: (id) => setState(()
          {
            useAddress(addresses.firstWhere((item) => item.id == id));
          }),
        ),
        const SizedBox(height: 12),
      ],

      checkedField('House', 'Building 12', house),
      const SizedBox(height: 14),
      checkedField(
        'Street and area',
        'Rainbow Street, Jabal Amman',
        street,
        validator: Validators.streetAndArea,
      ),

      //Save New Address
      ListenableBuilder
      (
        listenable: Listenable.merge([house, street]),
        builder: (context, child) => isNewAddress
            ? saveAddressOption()
            : const SizedBox.shrink(),
      ),
      const SizedBox(height: 14),

      //Contact Phone
      PhoneField(controller: phone),
    ];
  }


  //Save Address Checkbox and Label
  Widget saveAddressOption()
  {
    return Column
    (
      children:
      [
        CheckboxListTile
        (
          value: saveAddress,
          onChanged: (value) => setState(() => saveAddress = value ?? false),
          title: Text('Save this address', style: AppTextStyles.body),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          activeColor: AppColors.primary,
        ),

        if(saveAddress)
          checkedField('Address label', 'Home or Work', addressLabel),
      ],
    );
  }


  // الخيار بظهر بس اذا العنوان مش محفوظ عند الكستمر
  // عشان ما يتكرر نفس العنوان


  //Text Field with Check Icon
  Widget checkedField(
    String label,
    String hint,
    TextEditingController controller, {
    String? Function(String?) validator = Validators.requiredField,
  })
  {
    return ListenableBuilder
    (
      listenable: controller,

      builder: (context, child) => AppTextField
      (
        label: label,
        hint: hint,
        controller: controller,
        validator: validator,

        //Show Check When the Field is Correct
        suffixIcon: validator(controller.text) != null
            ? null
            : const Icon(Icons.check_circle, color: AppColors.ink),
      ),
    );
  }


  // APPOINTMENT FIELDS SECTION

  List<Widget> appointmentSection()
  {
    return
    [
      section('Appointment'),

      twoColumns
      (
        DropdownField
        (
          label: 'Preferred date',
          hint: 'Date',
          icon: Icons.calendar_today_outlined,
          value: day == null ? null : DateFormatter.dateField(day!),
          onTap: chooseDate,
        ),
        DropdownField
        (
          label: 'Preferred time',
          hint: 'Time',
          value: hour == null ? null : hourLabel(hour!),
          onTap: chooseTime,
        ),
      ),

      const SizedBox(height: 14),

      //Appointment Notice
      const NoticeCard
      (
        text: 'Your appointment will be confirmed by our service team.',
      ),
    ];
  }
}

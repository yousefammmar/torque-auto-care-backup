// Yousef (Task 1) | Screens 2, 4, 6, 9, 11, 16–17 | Check booking logic, timeline steps and shared cards.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:torque_auto_care/core/utils/date_formatter.dart';
import 'package:torque_auto_care/core/utils/duration_formatter.dart';
import 'package:torque_auto_care/core/utils/validators.dart';
import 'package:torque_auto_care/models/address.dart';
import 'package:torque_auto_care/models/request_status.dart';
import 'package:torque_auto_care/models/service_request.dart';
import 'package:torque_auto_care/models/vehicle.dart';
import 'package:torque_auto_care/widgets/cards/request_card.dart';
import 'package:torque_auto_care/widgets/date_sheet.dart';
import 'package:torque_auto_care/widgets/progress_timeline.dart';

//_________________________IMPORTS_________________________


//Sample Request
ServiceRequest sampleRequest(RequestStatus status, {String day = '2026-12-20'})
{
  final time = Timestamp.fromDate(DateTime(2026, 12, 20, 10));

  //Save the time of every finished step
  Timestamp? at(RequestStatus step)
  {
    return status.index >= step.index ? time : null;
  }

  return ServiceRequest(
    id: 'abc',
    status: status,
    serviceId: 'oil',
    serviceName: 'Oil change',
    serviceIcon: 'oil',
    customerId: 'lina',
    customerName: 'Lina Haddad',
    contactPhone: '+962790000000',
    vehicle: Vehicle(
      id: '',
      make: 'Toyota',
      model: 'Camry',
      year: 2019,
      plate: '23-45678',
    ),
    address: Address.fromInput(
      house: '12',
      street: 'Rainbow Street, Jabal Amman',
    ),
    preferredAt: time,
    preferredDay: day,
    mechanicName: at(RequestStatus.assigned) == null ? null : 'Omar Khalil',
    createdAt: time,
    assignedAt: at(RequestStatus.assigned),
    startedAt: at(RequestStatus.inProgress),
    completedAt: at(RequestStatus.completed),
  );
}


//Display Widget
Future<void> show(WidgetTester tester, Widget child)
{
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}


void main()
{
  //Tests do not download fonts
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);


  // FORMATTERS SECTION

  test('Duration labels', ()
  {
    expect(DurationFormatter.estimate(45), 'About 45 min');
    expect(DurationFormatter.estimate(60), 'About 1 hr');
    expect(DurationFormatter.minutes(65), '1 hr 5 min');

    //The device clock can be behind Firebase
    final now = DateTime(2026, 12, 20, 10);
    expect(
      DurationFormatter.between(now, now.subtract(const Duration(minutes: 2))),
      '0 min',
    );
  });


  test('Address is split and joined once', ()
  {
    final address = Address.fromInput(
      house: '12',
      street: 'Rainbow Street, Jabal Amman',
    );

    expect(address.area, 'Jabal Amman');
    expect(address.fullAddress, '12 Rainbow Street, Jabal Amman');

    //House name instead of a number
    expect(
      Address.fromInput(house: 'Building 12', street: 'Rainbow Street')
          .fullAddress,
      'Building 12, Rainbow Street',
    );
  });


  test('Saved address fills the booking field', ()
  {
    final saved = Address.fromInput(
      house: 'Building 12',
      street: 'Rainbow Street, Jabal Amman',
    );

    expect(saved.streetLine, 'Rainbow Street, Jabal Amman');
    expect(Validators.streetAndArea(saved.streetLine), isNull);
  });


  test('Same address is not saved twice', ()
  {
    final saved = Address(
      id: 'a1',
      label: 'Home',
      house: 'Building 12',
      street: 'Rainbow Street',
      area: 'Jabal Amman',
    );

    final typed = Address.fromInput(
      house: ' Building 12 ',
      street: 'Rainbow Street ،Jabal Amman',
    );

    expect(typed.fullAddress, saved.fullAddress);
  });


  test('Street needs an area', ()
  {
    expect(Validators.streetAndArea('Rainbow Street, Jabal Amman'), isNull);
    expect(Validators.streetAndArea('شارع الرينبو، جبل عمان'), isNull);

    expect(Validators.streetAndArea(''), isNotNull);
    expect(Validators.streetAndArea('Rainbow street'), isNotNull);
    expect(Validators.streetAndArea('Rainbow street, '), isNotNull);
    expect(Validators.streetAndArea(', Jabal Amman'), isNotNull);
  });


  test('Assigned jobs are missed, today or upcoming', ()
  {
    final now = DateTime.now();

    String day(int offset) => DateFormatter.databaseDate(
      DateTime(now.year, now.month, now.day + offset),
    );

    bool upcoming(RequestStatus status, int offset) =>
        sampleRequest(status, day: day(offset)).isUpcoming;

    expect(upcoming(RequestStatus.assigned, 1), isTrue);
    expect(upcoming(RequestStatus.assigned, 40), isTrue);

    expect(upcoming(RequestStatus.assigned, 0), isFalse);
    expect(upcoming(RequestStatus.assigned, -1), isFalse);
    expect(upcoming(RequestStatus.inProgress, 1), isFalse);

    bool missed(RequestStatus status, int offset) =>
        sampleRequest(status, day: day(offset)).isMissed;

    expect(missed(RequestStatus.assigned, -1), isTrue);

    expect(missed(RequestStatus.assigned, 0), isFalse);
    expect(missed(RequestStatus.assigned, 1), isFalse);
    expect(missed(RequestStatus.inProgress, -1), isFalse);
    expect(missed(RequestStatus.completed, -1), isFalse);
  });


  test('Vehicle year validation', ()
  {
    expect(Validators.year('2019'), isNull);
    expect(Validators.year('19'), isNotNull);
    expect(Validators.year('abc'), isNotNull);
  });


  // TIMELINE SECTION

  testWidgets('Timeline follows the request status', (tester) async
  {
    //New Request
    await show(tester, ProgressTimeline(
      request: sampleRequest(RequestStatus.newRequest),
      view: TimelineView.sent,
    ));

    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text('Torque is reviewing your request'), findsOneWidget);

    //Job in Progress
    await show(tester, ProgressTimeline(
      request: sampleRequest(RequestStatus.inProgress),
      view: TimelineView.manager,
    ));

    expect(find.byIcon(Icons.check), findsNWidgets(3));
    expect(find.text('Waiting for the mechanic'), findsOneWidget);

    //Completed Job
    await show(tester, ProgressTimeline(
      request: sampleRequest(RequestStatus.completed),
      view: TimelineView.customer,
    ));

    expect(find.byIcon(Icons.check), findsNWidgets(4));
  });


  // CARDS SECTION

  testWidgets('Request card changes by role', (tester) async
  {
    final request = sampleRequest(RequestStatus.newRequest);

    //Customer Card
    await show(tester, RequestCard(request: request, onTap: () {}));
    expect(find.text('Sun 20 Dec · Waiting for a mechanic'), findsOneWidget);

    //Manager Card
    await show(tester, RequestCard(
      request: request,
      onTap: () {},
      isManager: true,
    ));
    expect(find.text('Lina Haddad · Toyota Camry'), findsOneWidget);
    expect(find.text('Not assigned yet'), findsOneWidget);
  });


  // CALENDAR SECTION

  testWidgets('Calendar blocks past days', (tester) async
  {
    await show(tester, const DateSheet());

    final today = DateTime.now();

    //Confirm is disabled before choosing a day
    ElevatedButton confirm() => tester.widget(find.byType(ElevatedButton));
    expect(confirm().onPressed, isNull);

    //Yesterday Cannot Be Selected
    if(today.day > 1)
    {
      await tester.tap(find.text('${today.day - 1}'));
      await tester.pump();
      expect(confirm().onPressed, isNull);
    }

    //Today Can Be Selected
    await tester.tap(find.text('${today.day}'));
    await tester.pump();
    expect(confirm().onPressed, isNotNull);
  });
}

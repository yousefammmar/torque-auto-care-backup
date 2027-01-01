// Joanne (Task 2) | Screens 2, 4–6, 8–12, 14–18 | Widgets pp. 12–13, 15–17, 19–23, 25–29 | Firebase pp. 6–7, 10 | Create and track requests, assign mechanics, start and complete jobs. | Shared with Member 3, Member 4

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/utils/date_formatter.dart';
import '../models/address.dart';
import '../models/app_user.dart';
import '../models/request_status.dart';
import '../models/service.dart';
import '../models/service_request.dart';
import '../models/vehicle.dart';

//_________________________IMPORTS_________________________

class RequestService
{
  //Firebase
  final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth auth =
      FirebaseAuth.instance;


  // GET USER SECTION

  //Get Current User ID
  String get currentUserId
  {
    final user = auth.currentUser;

    if(user == null)
    {
      throw StateError('No user is signed in');
    }

    return user.uid;
  }


  //Requests Collection
  CollectionReference<Map<String, dynamic>> get requests
  {
    return firestore.collection('requests');
  }


  // DATE SECTION

  //Get Current Date
  String get today
  {
    final date = DateTime.now();

    final year = date.year;

    final month =
        date.month.toString().padLeft(2, '0');

    final day =
        date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }


  // هون بنحول التاريخ لنفس الصيغة
  // الموجودة داخل الفايربيس
  // YYYY-MM-DD


  // CREATE REQUEST SECTION

  //Create Customer Request
  Future<String> createRequest({
    required Service service,
    required Vehicle vehicle,
    required Address address,
    required String contactPhone,
    required DateTime preferredAt,
  }) async
  {
    final uid = currentUserId;

    final reference = requests.doc();

    await firestore.runTransaction((transaction) async
    {
      //Get Customer Information
      final customer = await transaction.get(
        firestore.collection('users').doc(uid),
      );

      //Get Latest Service Information
      final current = await transaction.get(
        firestore.collection('services').doc(service.id),
      );

      //Check Customer
      if(customer.data()?['role'] != 'customer')
      {
        throw StateError('Customer profile not found');
      }

      //Check Service Availability
      if(current.data()?['enabled'] != true)
      {
        throw StateError('This service is not available right now');
      }

      final request = ServiceRequest(
        id: reference.id,
        status: RequestStatus.newRequest,
        serviceId: service.id,
        serviceName: service.name,
        serviceIcon: service.icon,
        customerId: uid,
        customerName: customer.data()?['fullName'] ?? '',
        contactPhone: contactPhone,
        vehicle: vehicle,
        address: address,
        preferredAt: Timestamp.fromDate(preferredAt),
        preferredDay: DateFormatter.databaseDate(preferredAt),
      );

      //Save Request
      transaction.set(reference,
      {
        ...request.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    });

    return reference.id;
  }


  // هون بناخد نسخة من معلومات السيارة والعنوان
  // عشان اذا الكستمر عدلهم بعدين ما يتغير الطلب القديم

  // وبنتأكد انه الخدمة لسا مفعلة
  // لانه المانجر ممكن يسكرها والكستمر بعبي الطلب

  // رقم الطلب بنتركه null والفنكشن بتعبيه لحالها


  // CUSTOMER REQUESTS SECTION

  //Watch Current Customer Requests
  Stream<List<ServiceRequest>> watchCustomerRequests()
  {
    return requests
        .where('customerId', isEqualTo: currentUserId)
        .snapshots()
        .map((snapshot)
    {
      final items = convertRequests(snapshot);

      //Sort From Newest to Oldest
      items.sort((a, b)
      {
        //A new request has no server time for a moment
        final first = a.createdAt ?? Timestamp.now();
        final second = b.createdAt ?? Timestamp.now();

        return second.compareTo(first);
      });

      return items;
    });
  }


  // MANAGER REQUESTS SECTION

  //Watch All Requests
  Stream<List<ServiceRequest>> watchRequests()
  {
    return requests.snapshots().map(convertRequests);
  }


  //Watch Requests on a Selected Day
  Stream<List<ServiceRequest>> watchRequestsOnDay(String day)
  {
    return requests
        .where('preferredDay', isEqualTo: day)
        .snapshots()
        .map(convertRequests);
  }


  //Convert Documents to Service Requests
  List<ServiceRequest> convertRequests(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  )
  {
    return snapshot.docs.map((document)
    {
      return ServiceRequest.fromMap(
        document.id,
        document.data(),
      );
    }).toList();
  }


  // ASSIGN MECHANIC SECTION

  //Assign Mechanic to New Request
  Future<void> assignMechanic(String requestId, AppUser mechanic) async
  {
    final reference = requests.doc(requestId);

    await firestore.runTransaction((transaction) async
    {
      //Get Request Information
      final document = await transaction.get(reference);

      final data = document.data();

      //Check Request
      if(data == null)
      {
        throw StateError('Request not found');
      }

      //Check Request Status
      if(data['status'] != RequestStatus.newRequest.value)
      {
        throw StateError('This request is already assigned');
      }

      //Save Assigned Mechanic
      transaction.update(reference,
      {
        'status': RequestStatus.assigned.value,
        'mechanicId': mechanic.uid,
        'mechanicName': mechanic.fullName,
        'mechanicPhone': mechanic.phone,
        'assignedAt': FieldValue.serverTimestamp(),
      });
    });
  }


  // هون بنستخدم transaction
  // عشان لو اثنين مانجر فتحوا نفس الطلب بنفس الوقت
  // اول واحد بس بقدر يعين الميكانيكي


  // MECHANIC JOBS SECTION

//Watch Today's and Upcoming Mechanic Jobs
Stream<List<ServiceRequest>> watchMechanicJobs()
{
  return requests
      .where('mechanicId', isEqualTo: currentUserId)
      .where('status', whereIn:
      [
        RequestStatus.assigned.value,
        RequestStatus.inProgress.value,
      ])
      .snapshots()
      .map((snapshot)
  {
    //Get Current Date
    final day = today;

    //Convert Documents to Service Requests
    final jobs = snapshot.docs.map((document)
    {
      return ServiceRequest.fromMap(
        document.id,
        document.data(),
      );
    }).where((job)
    {
      //Show Active Jobs, Today's Appointments and Upcoming Jobs
      return job.status == RequestStatus.inProgress ||
          job.preferredDay == day ||
          job.isUpcoming;
    }).toList();

    //Sort Jobs
    jobs.sort((a, b)
    {
      //Prioritize Active Jobs
      if(a.status != b.status)
      {
        return a.status == RequestStatus.inProgress
            ? -1
            : 1;
      }

      //Sort by Appointment Time
      return a.preferredAt.compareTo(b.preferredAt);
    });

    return jobs;
  });
}


// هون بنجيب الطلبات الخاصة بالميكانيكي
// وبنعرض مواعيد اليوم والشغل اللي لسا ما خلصه
// حتى لو بلش فيه باليوم اللي قبله

// وبنعطي الاولوية للشغل اللي بلش فيه
// وبعدها بنرتب باقي المواعيد حسب الوقت

// وبنجيب كمان شغل الايام الجاي
// عشان الميكانيكي يعرف شو عنده لقدام


  // HISTORY SECTION

  //Watch Completed Mechanic Jobs
  Stream<List<ServiceRequest>> watchMechanicHistory()
  {
    return requests
        .where('mechanicId', isEqualTo: currentUserId)
        .where(
          'status',
          isEqualTo: RequestStatus.completed.value,
        )
        .snapshots()
        .map((snapshot)
    {
      final jobs = snapshot.docs.map((document)
      {
        return ServiceRequest.fromMap(
          document.id,
          document.data(),
        );
      }).toList();

      //Sort Completed Jobs From Newest to Oldest
      jobs.sort((a, b)
      {
        final first = a.completedAt?.millisecondsSinceEpoch ?? 0;
        final second = b.completedAt?.millisecondsSinceEpoch ?? 0;

        return second.compareTo(first);
      });

      return jobs;
    });
  }


  // هون بنجيب كل الطلبات اللي خلصها الميكانيكي
  // وبنعرض اخر طلب خلصه بالاول


  // REQUEST DETAILS SECTION

  //Watch Single Request
  Stream<ServiceRequest?> watchRequest(String requestId)
  {
    return requests
        .doc(requestId)
        .snapshots()
        .map((document)
    {
      final data = document.data();

      if(data == null)
      {
        return null;
      }

      return ServiceRequest.fromMap(
        document.id,
        data,
      );
    });
  }


  // START SERVICE SECTION

  //Start Assigned Job
  Future<void> startService(String requestId) async
  {
    final reference = requests.doc(requestId);

    final uid = currentUserId;

    await firestore.runTransaction((transaction) async
    {
      //Get Request Information
      final document = await transaction.get(reference);

      final data = document.data();

      //Check Request
      if(data == null)
      {
        throw StateError('Request not found');
      }

      //Check Assigned Mechanic
      if(data['mechanicId'] != uid)
      {
        throw StateError('This job is not assigned to you');
      }

      //Check Request Status
      if(data['status'] != RequestStatus.assigned.value || data['startedAt'] != null)
      {
        throw StateError('This job cannot be started');
      }

      //Update Request Status
      transaction.update(reference,
      {
        'status': RequestStatus.inProgress.value,
        'startedAt': FieldValue.serverTimestamp(),
      });
    });
  }


  // هون بنتأكد انه الطلب تابع للميكانيكي
  // وانه لسا ما بلش فيه
  // وبعدين بنسجل وقت بداية الشغل من الفايربيس


  // COMPLETE SERVICE SECTION

  //Complete Active Job
  Future<void> completeService(String requestId) async
  {
    final reference = requests.doc(requestId);

    final uid = currentUserId;

    await firestore.runTransaction((transaction) async
    {
      //Get Request Information
      final document = await transaction.get(reference);

      final data = document.data();

      //Check Request
      if(data == null)
      {
        throw StateError('Request not found');
      }

      //Check Assigned Mechanic
      if(data['mechanicId'] != uid)
      {
        throw StateError('This job is not assigned to you');
      }

      //Check Request Status
      if(data['status'] != RequestStatus.inProgress.value || data['startedAt'] == null || data['completedAt'] != null)
      {
        throw StateError('This job is not in progress');
      }

      //Complete Request
      transaction.update(reference,
      {
        'status': RequestStatus.completed.value,
        'completedAt': FieldValue.serverTimestamp(),
      });
    });
  }


  // هون بنحول حالة الطلب لمكتمل
  // وبنسجل وقت انتهاء الخدمة
  // عشان نقدر نحسب مدة الشغل بعدين
}
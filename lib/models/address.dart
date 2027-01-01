// Yousef (Task 1) | Screens 2, 4, 7, 9, 11, 14–17 | Widgets pp. 12–13, 15, 18, 20, 22, 25–28 (address p. 34) | Firebase pp. 4, 6 | Saved addresses and location details copied into requests. | Shared with Joanne, Member 3, Member 4
import 'package:cloud_firestore/cloud_firestore.dart';

class Address
{
  //Address Information
  final String id;
  final String label;
  final String house;
  final String street;
  final String area;

  //Location Coordinates
  final GeoPoint? geo;

  //Constructor
  Address
  ({
    required this.id,
    required this.label,
    required this.house,
    required this.street,
    required this.area,
    this.geo,
  });

  //Convert Firestore Data to Address
  factory Address.fromMap(
    String id,
    Map<String, dynamic> data,
  )
  {
    return Address
    (
      id: id,
      label: data['label'] ?? '',
      house: data['house'] ?? '',
      street: data['street'] ?? '',
      area: data['area'] ?? '',
      geo: data['geo'] as GeoPoint?,
    );
  }

  //Create Address from Booking Fields
  //Example: Rainbow Street, Jabal Amman
  factory Address.fromInput({
    required String house,
    required String street,
  })
  {
    final text = street.trim();
    final comma = text.lastIndexOf(RegExp('[,،]'));

    return Address
    (
      id: '',
      label: '',
      house: house.trim(),
      street: comma < 0 ? text : text.substring(0, comma).trim(),
      area: comma < 0 ? '' : text.substring(comma + 1).trim(),
    );
  }

  // الكستمر بكتب الشارع والمنطقة بنفس الخانة
  // وهون بنفصلهم عند اخر فاصلة
  // لانه الميكانيكي بشوف المنطقة لحالها بصفحة الشغل

  //Convert Address to Firestore Data
  Map<String, dynamic> toMap()
  {
    return
    {
      'label': label,
      'house': house,
      'street': street,
      'area': area,
      if(geo != null)
        'geo': geo,
    };
  }

  //Address Information for Booking
  Map<String, dynamic> toRequestMap()
  {
    return toMap();
  }

  //Street and Area in One Line
  //Example: Rainbow Street, Jabal Amman
  String get streetLine
  {
    return [street.trim(), area.trim()]
        .where((part) => part.isNotEmpty)
        .join(', ');
  }

  //Full Address
  String get fullAddress
  {
    final number = house.trim();
    final road = street.trim();
    final place = area.trim();

    //Join House and Street
    //Example: 12 Rainbow Street or Building 12, Rainbow Street
    final isNumber = RegExp(r'^[0-9]+[A-Za-z]?$').hasMatch(number);

    final line = [number, road]
        .where((part) => part.isNotEmpty)
        .join(isNumber ? ' ' : ', ');

    //Skip the area when the street already includes it
    if(place.isEmpty || road.toLowerCase().contains(place.toLowerCase()))
    {
      return line;
    }

    return line.isEmpty ? place : '$line, $place';
  }

  // بالتصميم الشارع مكتوب معه المنطقة
  // مثلا Rainbow Street, Jabal Amman
  // عشان هيك بنتأكد انه ما نكرر اسم المنطقة مرتين
}
// Joanne (Task 2) | Screens 1–2, 5, 8, 10, 13–14, 17–18 | Widgets pp. 11–13, 16, 19, 21, 24–25, 28–29 (icons p. 7) | Match service identifiers to Material icons. | Shared with Member 3, Member 4

import 'package:flutter/material.dart';

//_________________________IMPORTS_________________________


class ServiceIcons
{
  //Available Icons
  static const Map<String, IconData> all =
  {
    'oil': Icons.water_drop_outlined,
    'tyre': Icons.tire_repair,
    'battery': Icons.battery_charging_full,
    'brake': Icons.album_outlined,
    'wash': Icons.auto_awesome_outlined,
    'ac': Icons.ac_unit,
  };


  //Get Service Icon
  static IconData get(String key)
  {
    return all[key] ?? Icons.build_outlined;
  }


  // الفايربيس بخزن اسم الايقونة بس
  // وهون بنحول الاسم للايقونة نفسها
  // واذا الاسم مش موجود بنعرض ايقونة المفك
}

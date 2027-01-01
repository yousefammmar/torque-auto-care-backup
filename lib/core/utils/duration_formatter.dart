// Joanne (Task 2) | Screens 1–2, 13, 16–17 | Widgets pp. 11–13, 24, 27–28 (durations pp. 35–36) | Format service estimates and elapsed minutes. | Shared with Member 3, Member 4

class DurationFormatter
{
  // DURATION SECTION

  //Format Minutes
  //Example: 45 min, 1 hr or 1 hr 5 min
  static String minutes(int total)
  {
    final hours = total ~/ 60;
    final rest = total % 60;

    if(hours == 0) return '$rest min';
    if(rest == 0) return '$hours hr';

    return '$hours hr $rest min';
  }


  //Service Estimate
  //Example: About 45 min
  static String estimate(int total)
  {
    return 'About ${minutes(total)}';
  }


  //Time Between Two Dates
  //Example: 38 min
  static String between(DateTime start, DateTime end)
  {
    final total = end.difference(start).inMinutes;

    return minutes(total < 0 ? 0 : total);
  }


  // هون بنحول الدقائق لنص بنقدر نعرضه لليوزر
  // واذا كانت ساعة الجهاز متأخرة عن الفايربيس
  // بنعرض صفر بدل ما يطلع الوقت بالسالب
}

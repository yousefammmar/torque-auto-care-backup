// Joanne (Task 2) | Screen 3 | Widgets p. 14 (L30–L31) | Preferred date calendar opened from New request.

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/date_formatter.dart';
import 'buttons/primary_button.dart';
import 'buttons/round_icon_button.dart';

//_________________________IMPORTS_________________________


//Open Preferred Date Sheet
Future<DateTime?> showDateSheet(BuildContext context, {DateTime? selected})
{
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.white,
    builder: (context) => DateSheet(selected: selected),
  );
}


class DateSheet extends StatefulWidget
{
  //Previously Selected Date
  final DateTime? selected;

  //Constructor
  const DateSheet({super.key, this.selected});

  @override
  State<DateSheet> createState() => _DateSheetState();
}


class _DateSheetState extends State<DateSheet>
{
  //Current Day
  final DateTime today = DateUtils.dateOnly(DateTime.now());

  //Selected Day
  late DateTime? selected = widget.selected;

  //Displayed Month
  late DateTime month = DateUtils.addMonthsToMonthDate(selected ?? today, 0);


  // MONTH SECTION

  //Change Displayed Month
  void changeMonth(int value)
  {
    setState(()
    {
      month = DateUtils.addMonthsToMonthDate(month, value);
    });
  }


  // ما بنخلي اليوزر يرجع لشهر قبل الشهر الحالي
  // لانه ما بنقدر نحجز موعد بيوم راح


  // BUILD SECTION

  @override
  Widget build(BuildContext context)
  {
    //Check Current Month
    final isFirstMonth = DateUtils.isSameMonth(month, today);

    //Sunday is the first day of the week
    final emptyDays = month.weekday % 7;

    final daysCount = DateUtils.getDaysInMonth(month.year, month.month);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),

      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          //Title and Close Button
          Row(
            children: [
              Expanded(
                child: Text(
                  'Preferred date',
                  style: AppTextStyles.heading.copyWith(fontSize: 21),
                ),
              ),

              RoundIconButton(
                icon: Icons.close,
                tooltip: 'Close',
                backgroundColor: AppColors.background,
                iconColor: AppColors.ink,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),

          const SizedBox(height: 8),

          //Month Navigation
          Row(
            children: [
              IconButton(
                tooltip: 'Previous month',
                onPressed: isFirstMonth ? null : () => changeMonth(-1),
                icon: const Icon(Icons.chevron_left),
              ),

              Expanded(
                child: Text(
                  DateFormatter.monthTitle(month),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.title,
                ),
              ),

              IconButton(
                tooltip: 'Next month',
                onPressed: () => changeMonth(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),

          const SizedBox(height: 8),

          //Week Days
          Row(
            children: [
              for(final day in ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'])
                Expanded(
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.status.copyWith(
                      color: const Color(0xFF555B66),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 8),

          //Month Days
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              //Empty Days Before the First Day
              for(int i = 0; i < emptyDays; i++) const SizedBox.shrink(),

              for(int day = 1; day <= daysCount; day++)
                dayCell(DateTime(month.year, month.month, day)),
            ],
          ),

          const SizedBox(height: 16),

          //Confirm Selected Date
          PrimaryButton(
            text: 'Confirm date',
            onPressed: selected == null
                ? null
                : () => Navigator.pop(context, selected),
          ),
        ],
      ),
    );
  }


  // DAY SECTION

  //Calendar Day
  Widget dayCell(DateTime date)
  {
    final isPast = date.isBefore(today);
    final isToday = DateUtils.isSameDay(date, today);
    final isSelected = DateUtils.isSameDay(date, selected);

    return Semantics(
      selected: isSelected,

      child: InkWell(
        customBorder: const CircleBorder(),

        //Past Days Cannot Be Selected
        onTap: isPast ? null : ()
        {
          setState(()
          {
            selected = date;
          });
        },

        child: Container(
          margin: const EdgeInsets.all(2),
          alignment: Alignment.center,

          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isSelected ? AppColors.ink : null,
            border: isToday ? Border.all(color: AppColors.ink, width: 1.5) : null,
          ),

          child: Text(
            '${date.day}',
            style: AppTextStyles.label.copyWith(
              fontSize: 15,
              color: isSelected ? AppColors.white
                  : isPast ? AppColors.toggleGrey : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }


  // هون عنا ثلاث حالات لليوم
  // اليوم اللي راح بنعرضه رمادي وما بنقدر نختاره
  // واليوم الحالي بنعرض حواليه دائرة
  // واليوم اللي اختاره اليوزر بنعرضه بالاسود
}

// Joanne (Task 2) | Screens 4, 6, 11 | Widgets pp. 15, 17, 22 (L25) | Show booking progress and event times. | Shared with Member 3

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/date_formatter.dart';
import '../models/request_status.dart';
import '../models/service_request.dart';

//_________________________IMPORTS_________________________


//Timeline for Screens 4, 6 and 11
enum TimelineView { sent, customer, manager }


//Single Timeline Step
class TimelineStep
{
  final String title;

  //The step is done when the request reaches this status
  final RequestStatus doneAt;

  final Timestamp? time;

  //Shown while this step is the current one
  final String note;

  const TimelineStep(this.title, this.doneAt, this.time, [this.note = '']);
}


class ProgressTimeline extends StatelessWidget
{
  //Timeline Information
  final ServiceRequest request;
  final TimelineView view;

  //Constructor
  const ProgressTimeline({
    super.key,
    required this.request,
    required this.view,
  });


  // STEPS SECTION

  //Get Timeline Steps
  List<TimelineStep> get steps
  {
    const created = RequestStatus.newRequest;
    const assigned = RequestStatus.assigned;
    const started = RequestStatus.inProgress;
    const completed = RequestStatus.completed;

    return switch(view)
    {
      //Request Sent Screen
      TimelineView.sent =>
      [
        TimelineStep('Request sent', created, request.createdAt),
        const TimelineStep('Waiting for a mechanic', assigned, null,
          'Torque is reviewing your request'),
        TimelineStep('Mechanic assigned', assigned, request.assignedAt),
        TimelineStep('Service in progress', completed, request.startedAt,
          'Waiting for your appointment'),
        TimelineStep('Completed', completed, request.completedAt),
      ],

      //Customer Request Details
      TimelineView.customer =>
      [
        TimelineStep('Request sent', created, request.createdAt),
        TimelineStep('Mechanic assigned', assigned, request.assignedAt,
          'Torque is reviewing your request'),
        TimelineStep('Service started', started, request.startedAt,
          'Waiting for your appointment'),
        TimelineStep('Completed', completed, request.completedAt,
          'Your mechanic is working on your car'),
      ],

      //Manager Request Details
      TimelineView.manager =>
      [
        TimelineStep('Request received', created, request.createdAt),
        TimelineStep('Mechanic assigned', assigned, request.assignedAt,
          'Waiting for a mechanic to be assigned'),
        TimelineStep('Service started', started, request.startedAt,
          'Waiting for the mechanic'),
        TimelineStep('Completed', completed, request.completedAt,
          'Waiting for the mechanic'),
      ],
    };
  }


  // ما بنخزن التايم لاين بالفايربيس
  // بنبنيه هون من حالة الطلب والاوقات المسجلة
  // عشان هيك بتحدث لحاله اول ما تتغير حالة الطلب


  // BUILD SECTION

  @override
  Widget build(BuildContext context)
  {
    final items = steps;

    //The first unfinished step is the current one
    final current = items.indexWhere(
      (step) => request.status.index < step.doneAt.index,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),

        child: Column(
          children: [
            for(int i = 0; i < items.length; i++)
              stepRow(
                items[i],
                done: request.status.index >= items[i].doneAt.index,
                current: i == current,
                last: i == items.length - 1,
              ),
          ],
        ),
      ),
    );
  }


  //Timeline Row
  Widget stepRow(
    TimelineStep step, {
    required bool done,
    required bool current,
    required bool last,
  })
  {
    //Event Time or Current Note
    final details = step.time != null
        ? DateFormatter.eventDateTime(step.time!.toDate())
        : current ? step.note : '';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          //Step Circle and Line
          Column(
            children: [
              stepCircle(done: done, current: current),

              if(!last)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    color: done ? AppColors.success : AppColors.lightGrey,
                  ),
                ),
            ],
          ),

          const SizedBox(width: 14),

          //Step Information
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 2, bottom: last ? 0 : 16),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: AppTextStyles.title.copyWith(
                      fontSize: 15,
                      color: done || current
                          ? AppColors.ink
                          : const Color(0xFF555B66),
                    ),
                  ),

                  if(details.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(details, style: AppTextStyles.small),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  //Done, Current or Waiting Circle
  Widget stepCircle({required bool done, required bool current})
  {
    return Container(
      width: 24,
      height: 24,

      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? AppColors.success
            : current ? AppColors.white : AppColors.lightGrey,
        border: done ? null : Border.all(
          width: 2,
          color: current ? AppColors.primary : const Color(0xFFD5D1C8),
        ),
      ),

      child: done
          ? const Icon(Icons.check, size: 15, color: AppColors.white)
          : current
              ? const Icon(Icons.circle, size: 9, color: AppColors.primary)
              : null,
    );
  }
}

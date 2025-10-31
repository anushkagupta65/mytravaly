// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';

class DateRangeDialog extends StatefulWidget {
  final DateTime initialCheckIn;
  final DateTime initialCheckOut;
  final Function(DateTime, DateTime) onDatesSelected;

  const DateRangeDialog({
    super.key,
    required this.initialCheckIn,
    required this.initialCheckOut,
    required this.onDatesSelected,
  });

  @override
  State<DateRangeDialog> createState() => _DateRangePickerDialogState();
}

class _DateRangePickerDialogState extends State<DateRangeDialog> {
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  late DateTime _focusedDay;

  @override
  void initState() {
    super.initState();
    _rangeStart = widget.initialCheckIn;
    _rangeEnd = widget.initialCheckOut;
    _focusedDay = _rangeStart ?? DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      title: Text(
        'Select Dates',
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w600,
          color: Colors.black,
          fontSize: 18.sp,
        ),
      ),
      content: SizedBox(
        height: 300.h,
        width: double.maxFinite,
        child: TableCalendar(
          firstDay: DateTime.now(),
          lastDay: DateTime.now().add(const Duration(days: 730)),
          focusedDay: _focusedDay,
          rangeStartDay: _rangeStart,
          rangeEndDay: _rangeEnd,
          rangeSelectionMode: RangeSelectionMode.toggledOn,
          selectedDayPredicate: (day) {
            if (_rangeStart == null || _rangeEnd == null) {
              return isSameDay(_rangeStart, day) || isSameDay(_rangeEnd, day);
            }
            return isSameDay(_rangeStart, day) ||
                isSameDay(_rangeEnd, day) ||
                (day.isAfter(_rangeStart!) && day.isBefore(_rangeEnd!));
          },
          onRangeSelected: (start, end, focusedDay) {
            setState(() {
              _rangeStart = start;
              _rangeEnd = end;
              _focusedDay = focusedDay;
            });
          },
          onPageChanged: (focusedDay) {
            _focusedDay = focusedDay;
          },
          headerStyle: HeaderStyle(
            titleCentered: true,
            formatButtonVisible: false,
            titleTextStyle: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
            leftChevronIcon: Icon(
              Icons.chevron_left,
              color: Colors.black,
              size: 20.w,
            ),
            rightChevronIcon: Icon(
              Icons.chevron_right,
              color: Colors.black,
              size: 20.w,
            ),
          ),
          calendarStyle: CalendarStyle(
            todayDecoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            selectedDecoration: BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
            rangeStartDecoration: BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
            rangeEndDecoration: BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
            rangeHighlightColor: Colors.transparent,
            withinRangeDecoration: BoxDecoration(color: Colors.transparent),
            defaultTextStyle: GoogleFonts.poppins(
              color: Colors.black87,
              fontSize: 12.sp,
            ),
            weekendTextStyle: GoogleFonts.poppins(
              color: Colors.black87,
              fontSize: 12.sp,
            ),
            outsideTextStyle: GoogleFonts.poppins(
              color: Colors.black54,
              fontSize: 12.sp,
            ),
            disabledTextStyle: GoogleFonts.poppins(
              color: Colors.black87,
              fontSize: 10.sp,
            ),
            todayTextStyle: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 12.sp,
            ),
            selectedTextStyle: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 12.sp,
            ),
          ),
          rowHeight: 36.h,
          daysOfWeekStyle: DaysOfWeekStyle(
            weekdayStyle: GoogleFonts.poppins(
              fontSize: 12.sp,
              color: Colors.black87,
            ),
            weekendStyle: GoogleFonts.poppins(
              fontSize: 12.sp,
              color: Colors.black87,
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: GoogleFonts.poppins(color: Colors.black54, fontSize: 12.sp),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
          ),
          onPressed: () {
            if (_rangeStart != null && _rangeEnd != null) {
              DateTime finalCheckOut = _rangeEnd!;
              if (!finalCheckOut.isAfter(_rangeStart!)) {
                finalCheckOut = _rangeStart!.add(const Duration(days: 1));
              }

              widget.onDatesSelected(
                DateTime(
                  _rangeStart!.year,
                  _rangeStart!.month,
                  _rangeStart!.day,
                ),
                DateTime(
                  finalCheckOut.year,
                  finalCheckOut.month,
                  finalCheckOut.day,
                ),
              );
            }
            Navigator.pop(context);
          },
          child: Text(
            'Done',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 14.sp),
          ),
        ),
      ],
    );
  }
}

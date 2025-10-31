// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class DateRangePicker extends StatelessWidget {
  final DateTime checkIn;
  final DateTime checkOut;
  final VoidCallback onTap;

  const DateRangePicker({
    super.key,
    required this.checkIn,
    required this.checkOut,
    required this.onTap,
  });

  String _formatShortRange(DateTime start, DateTime end) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    String a = "${start.day} ${months[start.month - 1]}";
    String b = "${end.day} ${months[end.month - 1]}";
    return "$a - $b";
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38.h,
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black, width: 0.8),
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today, color: Colors.black, size: 16.w),
            SizedBox(width: 4.w),
            Expanded(
              child: Text(
                _formatShortRange(checkIn, checkOut),
                style: GoogleFonts.poppins(
                  color: Colors.black,
                  fontSize: 12.sp,
                ),
              ),
            ),
            Icon(Icons.keyboard_arrow_down, color: Colors.black, size: 14.w),
          ],
        ),
      ),
    );
  }
}

// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class GuestsPicker extends StatelessWidget {
  final int adults;
  final int children;
  final int rooms;
  final VoidCallback onTap;

  const GuestsPicker({
    super.key,
    required this.adults,
    required this.children,
    required this.rooms,
    required this.onTap,
  });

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
            Icon(Icons.person, color: Colors.black, size: 16.w),
            SizedBox(width: 4.w),
            Expanded(
              child: Text(
                "${adults + children} guests • $rooms room${rooms > 1 ? 's' : ''}",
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

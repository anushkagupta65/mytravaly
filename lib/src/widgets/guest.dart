// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mytravaly/src/utils/app_constants.dart';

class GuestsModal extends StatefulWidget {
  final int initialAdults;
  final int initialChildren;
  final int initialRooms;
  final Function(int adults, int children, int rooms) onDone;

  const GuestsModal({
    super.key,
    required this.initialAdults,
    required this.initialChildren,
    required this.initialRooms,
    required this.onDone,
  });

  @override
  State<GuestsModal> createState() => _GuestsModalState();
}

class _GuestsModalState extends State<GuestsModal> {
  late int tempAdults;
  late int tempChildren;
  late int tempRooms;

  @override
  void initState() {
    super.initState();
    tempAdults = widget.initialAdults;
    tempChildren = widget.initialChildren;
    tempRooms = widget.initialRooms;
  }

  Widget _buildCounterRow({
    required String title,
    String? subtitle,
    required int value,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14.sp,
                  ),
                ),
                if (subtitle != null) SizedBox(height: 4.h),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      color: Colors.grey[600],
                      fontSize: 12.sp,
                    ),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              InkWell(
                onTap: onDecrement,
                borderRadius: BorderRadius.circular(20.r),
                child: Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.remove, size: 18.w),
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                "$value",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 16.sp,
                ),
              ),
              SizedBox(width: 12.w),
              InkWell(
                onTap: onIncrement,
                borderRadius: BorderRadius.circular(20.r),
                child: Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.add, size: 18.w),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 4.h,
                  width: 60.w,
                  margin: EdgeInsets.only(bottom: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Who?",
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 18.sp,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                _buildCounterRow(
                  title: "Adults",
                  subtitle: "Ages 13 or above",
                  value: tempAdults,
                  onDecrement: () {
                    if (tempAdults > 1) setModalState(() => tempAdults--);
                  },
                  onIncrement: () => setModalState(() => tempAdults++),
                ),
                const Divider(),
                _buildCounterRow(
                  title: "Children",
                  subtitle: "Ages 2–12",
                  value: tempChildren,
                  onDecrement: () {
                    if (tempChildren > 0) setModalState(() => tempChildren--);
                  },
                  onIncrement: () => setModalState(() => tempChildren++),
                ),
                const Divider(),
                _buildCounterRow(
                  title: "Rooms",
                  subtitle: "Number of rooms",
                  value: tempRooms,
                  onDecrement: () {
                    if (tempRooms > 1) setModalState(() => tempRooms--);
                  },
                  onIncrement: () => setModalState(() => tempRooms++),
                ),
                SizedBox(height: 18.h),
                Row(
                  children: [
                    TextButton(
                      onPressed: () {
                        setModalState(() {
                          tempAdults = 2;
                          tempChildren = 0;
                          tempRooms = 1;
                        });
                      },
                      child: Text(
                        "Reset",
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onDone(tempAdults, tempChildren, tempRooms);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: 24.w,
                          vertical: 12.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        "Done",
                        style: GoogleFonts.poppins(fontSize: 14.sp),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
              ],
            ),
          );
        },
      ),
    );
  }
}

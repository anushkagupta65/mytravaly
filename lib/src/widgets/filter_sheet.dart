import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mytravaly/src/utils/app_constants.dart';

class FilterSheet extends StatefulWidget {
  final Map<String, dynamic> initialFilters;
  final Function(Map<String, dynamic>) onApply;

  const FilterSheet({
    super.key,
    required this.initialFilters,
    required this.onApply,
  });

  @override
  State<FilterSheet> createState() => FilterSheetState();
}

class FilterSheetState extends State<FilterSheet> {
  late Map<String, dynamic> filters;

  @override
  void initState() {
    super.initState();
    filters = Map.from(widget.initialFilters);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.95,
      builder:
          (_, controller) => Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            ),
            child: Column(
              children: [
                Container(
                  margin: EdgeInsets.only(top: 12.h),
                  height: 5.h,
                  width: 40.w,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(3.r),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
                  child: Row(
                    children: [
                      Text(
                        "Filters",
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => setState(() => filters.clear()),
                        child: Text("Clear", style: TextStyle(color: primary)),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1.h),
                Expanded(
                  child: ListView(
                    controller: controller,
                    padding: EdgeInsets.all(20.w),
                    children: [
                      buildPriceRange(),
                      SizedBox(height: 20.h),
                      buildAmenities(),
                    ],
                  ),
                ),
                buildBottomButtons(),
              ],
            ),
          ),
    );
  }

  Widget buildPriceRange() {
    final min = filters['minPrice']?.toDouble() ?? 0.0;
    final max = filters['maxPrice']?.toDouble() ?? 3000000.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Price Range (INR)",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        RangeSlider(
          inactiveColor: primary.withOpacity(0.15),
          activeColor: primary.withOpacity(0.8),
          values: RangeValues(min, max),
          min: 0,
          max: 300000,
          divisions: 1000,
          labels: RangeLabels('INR ${min.round()}', 'INR ${max.round()}'),
          onChanged: (v) {
            setState(() {
              filters['minPrice'] = v.start.round();
              filters['maxPrice'] = v.end.round();
            });
          },
        ),
      ],
    );
  }

  Widget buildAmenities() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Amenities",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        buildSwitchTile("Free WiFi", 'freeWifi'),
        buildSwitchTile("Free Cancellation", 'freeCancellation'),
      ],
    );
  }

  Widget buildSwitchTile(String title, String key) {
    return SwitchListTile(
      title: Text(title, style: GoogleFonts.poppins(fontSize: 15.sp)),
      value: filters[key] == true,
      onChanged: (v) => setState(() => filters[key] = v ? true : null),
      activeColor: primary,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget buildBottomButtons() {
    return Container(
      padding: EdgeInsets.all(20.w),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Cancel",
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                widget.onApply(Map.from(filters));
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: primary),
              child: const Text(
                "Apply Filters",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

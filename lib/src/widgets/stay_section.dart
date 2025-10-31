// stay_section.dart
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mytravaly/src/models/property_list.dart';
import 'package:mytravaly/src/screens/search_results_screen.dart'; // <-- NEW
import 'package:mytravaly/src/services/api_service.dart';
import 'package:mytravaly/src/utils/app_constants.dart';
import 'package:mytravaly/src/widgets/stay_tile.dart';

class StaySectionArgs {
  final String searchType;
  final List<String> searchQuery;
  final DateTime checkIn;
  final DateTime checkOut;
  final int adults;
  final int children;
  final int rooms;

  const StaySectionArgs({
    required this.searchType,
    required this.searchQuery,
    required this.checkIn,
    required this.checkOut,
    required this.adults,
    required this.children,
    required this.rooms,
  });
}

class StaySection extends StatelessWidget {
  final String title;
  final String country;
  final String? state;
  final String? city;
  final StaySectionArgs args;

  const StaySection({
    super.key,
    required this.title,
    required this.country,
    this.state,
    this.city,
    required this.args,
  });

  void _navigateToResults(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => SearchResultsScreen(
              searchType: args.searchType,
              searchQuery: args.searchQuery,
              checkIn: args.checkIn,
              checkOut: args.checkOut,
              adults: args.adults,
              children: args.children,
              rooms: args.rooms,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 8.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Row(
            children: [
              Text(
                title,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                  letterSpacing: 0.5.sp,
                ),
              ),
              SizedBox(width: 6),
              IconButton(
                onPressed: () => _navigateToResults(context),
                icon: Icon(
                  Icons.chevron_right,
                  color: Colors.black,
                  size: 20.sp,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 260.h,
          child: FutureBuilder<List<PropertiesList>?>(
            future: ApiService.getPopularStays(
              country: country,
              state: state!,
              city: city!,
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: CircularProgressIndicator(
                    color: primary,
                    strokeWidth: 2.w,
                  ),
                );
              }
              if (snapshot.hasError ||
                  snapshot.data == null ||
                  snapshot.data!.isEmpty) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        "No stays available for this section. Try another search!",
                        style: GoogleFonts.poppins(
                          color: Colors.grey.shade600,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                );
              }
              final properties = snapshot.data!;
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                itemCount: properties.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.only(
                      right: 20.w,
                      top: 8.h,
                      bottom: 18.h,
                    ),
                    child: SizedBox(
                      width: 220.w,
                      child: StayTile(property: properties[index]),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

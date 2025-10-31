// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mytravaly/src/models/property_list.dart';
import 'package:mytravaly/src/utils/app_constants.dart';
import 'package:cached_network_image/cached_network_image.dart';

class StayTile extends StatelessWidget {
  final PropertiesList property;

  const StayTile({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    final String imageUrl = property.imageUrl;
    final String name = property.name;
    final String location = [
      property.city,
      property.state,
    ].where((s) => s.isNotEmpty).join(', ');
    final double rating = property.rating;
    final int reviewCount = property.reviewCount;
    final String displayPrice = property.displayPrice;

    return Material(
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CachedNetworkImage(
                imageUrl: imageUrl,
                height: 160.h,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder:
                    (context, url) => Container(
                      height: 160.h,
                      width: double.infinity,
                      color: Colors.grey[100],
                      child: Center(
                        child: CircularProgressIndicator(
                          color: primary.withOpacity(0.7),
                          strokeWidth: 2.w,
                        ),
                      ),
                    ),
                errorWidget:
                    (context, url, error) => Container(
                      height: 160.h,
                      width: double.infinity,
                      color: Colors.grey[200],
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: 50.w,
                        color: Colors.grey.shade500,
                      ),
                    ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: 12.w,
                  top: 6.h,
                  right: 12.w,
                  bottom: 8.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.sp,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    if (location.isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            size: 14.w,
                            color: Colors.grey.shade600,
                          ),
                          SizedBox(width: 3.w),
                          Text(
                            location,
                            style: GoogleFonts.poppins(
                              fontSize: 10.sp,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    SizedBox(height: 4.h),
                    if (rating > 0)
                      Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 10.w,
                            color: Colors.amber.shade600,
                          ),
                          SizedBox(width: 3.w),
                          Text(
                            rating.toStringAsFixed(1),
                            style: GoogleFonts.poppins(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Text(
                            reviewCount > 0 ? '($reviewCount reviews)' : '',
                            style: GoogleFonts.poppins(
                              fontSize: 10.sp,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      )
                    else
                      Text(
                        'No reviews yet',
                        style: GoogleFonts.poppins(
                          fontSize: 10.sp,
                          color: Colors.grey.shade600,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    SizedBox(height: 4.h),
                    Text(
                      '$displayPrice for 1 night',
                      style: GoogleFonts.poppins(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                        color: primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

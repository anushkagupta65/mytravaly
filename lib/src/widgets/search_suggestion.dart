// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mytravaly/src/utils/app_constants.dart';

class SearchSuggestionsOverlay extends StatelessWidget {
  final bool isSearching;
  final List<dynamic> suggestions;
  final Function(Map<String, dynamic>) onSuggestionTap;

  const SearchSuggestionsOverlay({
    super.key,
    required this.isSearching,
    required this.suggestions,
    required this.onSuggestionTap,
  });

  IconData getIcon(String type) {
    if (type.contains('hotel')) return Icons.hotel_rounded;
    if (type.contains('street')) {
      return Icons.location_on_rounded;
    }
    if (type.contains('city')) {
      return Icons.location_city_rounded;
    }
    if (type.contains('state')) return Icons.map_rounded;
    if (type.contains('country')) return Icons.public_rounded;
    return Icons.search_rounded;
  }

  String? buildSubtitle(Map<String, dynamic> item) {
    if (item['propertyName'] != null) {
      String subtitle = item['propertyName'];
      final addr = item['address'] as Map<String, dynamic>?;
      if (addr != null) {
        final city = addr['city'] ?? '';
        final state = addr['state'] ?? '';
        if (city.isNotEmpty) subtitle = '$subtitle • $city';
        if (state.isNotEmpty) subtitle = '$subtitle, $state';
      }
      return subtitle;
    } else if (item['address'] != null) {
      final addr = item['address'] as Map<String, dynamic>;
      final parts = <String>[];
      if (addr['street'] != null) parts.add(addr['street']);
      if (addr['city'] != null) parts.add(addr['city']);
      if (addr['state'] != null) parts.add(addr['state']);
      if (addr['country'] != null) parts.add(addr['country']);
      return parts.join(', ');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (!isSearching && suggestions.isEmpty) return SizedBox.shrink();

    return Positioned(
      top: 2.h,
      left: 10.w,
      right: 10.w,
      child: Material(
        elevation: 12,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16.r)),
        shadowColor: Colors.black,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20.r)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 18.r,
                offset: Offset(0, 8.h),
              ),
            ],
          ),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.6,
          ),
          child:
              isSearching
                  ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.w),
                      child: CircularProgressIndicator(
                        color: primary,
                        strokeWidth: 3.w,
                      ),
                    ),
                  )
                  : ListView.separated(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: suggestions.length,
                    separatorBuilder:
                        (context, index) => Divider(
                          height: 1.h,
                          color: Colors.grey.shade200,
                          indent: 60.w,
                          endIndent: 16.w,
                        ),
                    itemBuilder: (context, index) {
                      final item = suggestions[index] as Map<String, dynamic>;
                      final title = item['valueToDisplay'] ?? 'Unknown';
                      final type =
                          (item['searchArray']?['type'] ?? '').toString();
                      final subtitle = buildSubtitle(item);

                      return ListTile(
                        leading: Icon(
                          getIcon(type),
                          color: onPrimary,
                          size: 24.w,
                        ),
                        title: Text(
                          title,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500,
                            fontSize: 16.sp,
                            color: Colors.black87,
                          ),
                        ),
                        subtitle:
                            subtitle != null
                                ? Text(
                                  subtitle,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.sp,
                                    color: Colors.grey.shade700,
                                  ),
                                )
                                : null,
                        onTap: () => onSuggestionTap(item),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 6.h,
                        ),
                      );
                    },
                  ),
        ),
      ),
    );
  }
}

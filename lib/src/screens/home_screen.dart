// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mytravaly/src/screens/search_results_screen.dart';
import 'package:mytravaly/src/utils/app_constants.dart';
import 'package:mytravaly/src/widgets/date_picker.dart';
import 'package:mytravaly/src/widgets/date_picker_dialog.dart';
import 'package:mytravaly/src/widgets/guest.dart';
import 'package:mytravaly/src/widgets/guest_picker.dart';
import 'package:mytravaly/src/widgets/search_suggestion.dart';
import 'package:mytravaly/src/widgets/stay_section.dart';
import '../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();
  List<dynamic> searchSuggestions = [];
  bool isSearching = false;
  Timer? debounce;

  late DateTime checkIn;
  late DateTime checkOut;
  int adults = 2;
  int children = 0;
  int rooms = 1;

  final List<Map<String, dynamic>> staySections = [
    {
      'title': 'Stays in Gurgaon, Haryana',
      'country': 'India',
      'state': 'Haryana',
      'city': 'Gurgaon',
    },
    {
      'title': 'Stays near DLF Mall of India, Noida',
      'country': 'India',
      'state': 'Uttar Pradesh',
      'city': 'Noida',
    },
    {
      'title': 'Guests also checked out Bangalore',
      'country': 'India',
      'state': 'Karnataka',
      'city': 'Bangalore',
    },
    {
      'title': 'Popular homes in Pune, Maharashtra',
      'country': 'India',
      'state': 'Maharashtra',
      'city': 'Pune',
    },
    {
      'title': 'Explore Mumbai Stays',
      'country': 'India',
      'state': 'Maharashtra',
      'city': 'Mumbai',
    },
    {
      'title': 'Stay in Hyderabad',
      'country': 'India',
      'state': 'Telangana',
      'city': 'Hyderabad',
    },
  ];

  @override
  void initState() {
    super.initState();
    searchController.addListener(onSearchChanged);

    final now = DateTime.now();
    checkIn = DateTime(now.year, now.month, now.day);
    checkOut = checkIn.add(const Duration(days: 1));
  }

  @override
  void dispose() {
    searchController.removeListener(onSearchChanged);
    searchController.dispose();
    debounce?.cancel();
    super.dispose();
  }

  void onSearchChanged() {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 400), () {
      final query = searchController.text.trim();

      if (query.isEmpty || query.length < 3) {
        setState(() {
          searchSuggestions = [];
          isSearching = false;
        });
        return;
      }

      setState(() => isSearching = true);

      ApiService.searchAutoComplete(query)
          .then((results) {
            if (mounted && searchController.text == query) {
              setState(() {
                searchSuggestions = results;
                isSearching = false;
              });
            }
          })
          .catchError((_) {
            if (mounted) setState(() => isSearching = false);
          });
    });
  }

  void clearSearch() {
    searchController.clear();
    setState(() {
      searchSuggestions = [];
      isSearching = false;
    });
  }

  Future<void> pickDateRange() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => DateRangeDialog(
            initialCheckIn: checkIn,
            initialCheckOut: checkOut,
            onDatesSelected: (selectedCheckIn, selectedCheckOut) {
              setState(() {
                checkIn = DateTime(
                  selectedCheckIn.year,
                  selectedCheckIn.month,
                  selectedCheckIn.day,
                );
                checkOut = selectedCheckOut;
              });
            },
          ),
    );
  }

  Future<void> openGuestsPicker() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder:
          (ctx) => GuestsModal(
            initialAdults: adults,
            initialChildren: children,
            initialRooms: rooms,
            onDone: (a, c, r) {
              setState(() {
                adults = a;
                children = c;
                rooms = r;
              });
            },
          ),
    );
  }

  String? extractTypeFromItem(Map<String, dynamic> item) {
    try {
      final searchArray = item['searchArray'] as Map<String, dynamic>?;
      return searchArray?['type']?.toString();
    } catch (_) {
      return null;
    }
  }

  String? extractQueryFromItem(Map<String, dynamic> item) {
    try {
      final searchArray = item['searchArray'] as Map<String, dynamic>?;
      final queries = searchArray?['query'];
      if (queries is List && queries.isNotEmpty) {
        return queries.first.toString();
      } else if (queries is String) {
        return queries;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  String? extractHotelIdFromItem(Map<String, dynamic> item) {
    final type = extractTypeFromItem(item);
    if (type == null || !type.contains('hotel')) return null;
    return extractQueryFromItem(item);
  }

  void onSearchPressed() {
    String searchType = '';
    List<String> searchQuery = [];

    if (searchSuggestions.isNotEmpty) {
      try {
        final first = searchSuggestions.first as Map<String, dynamic>;
        final id = extractHotelIdFromItem(first);
        if (id != null) {
          searchType = 'hotel';
          searchQuery = [id];
        }
      } catch (_) {}
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => SearchResultsScreen(
              searchType: searchType,
              searchQuery: searchQuery,
              checkIn: checkIn,
              checkOut: checkOut,
              adults: adults,
              children: children,
              rooms: rooms,
            ),
      ),
    );
    clearSearch();
  }

  void onSuggestionTap(Map<String, dynamic> item) {
    final searchArray = item['searchArray'] as Map<String, dynamic>?;
    final type = searchArray?['type']?.toString() ?? '';
    final queries = searchArray?['query'];

    List<String> searchQuery = [];
    if (queries is List && queries.isNotEmpty) {
      searchQuery = queries.cast<String>();
    } else if (queries is String) {
      searchQuery = [queries];
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => SearchResultsScreen(
              searchType: type,
              searchQuery: searchQuery,
              checkIn: checkIn,
              checkOut: checkOut,
              adults: adults,
              children: children,
              rooms: rooms,
            ),
      ),
    );
    clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Explore Stays",
          style: GoogleFonts.playfairDisplay(
            shadows: [
              Shadow(
                blurRadius: 6.r,
                color: Colors.black.withOpacity(0.3),
                offset: Offset(0, 2.h),
              ),
            ],
            letterSpacing: 0.8.sp,
            wordSpacing: 1.2.sp,
            fontSize: 24.sp,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                onPrimary.withOpacity(0.25),
                onPrimary.withOpacity(0.05),
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(110.h),
          child: Padding(
            padding: EdgeInsets.only(
              left: 14.w,
              right: 14.w,
              top: 12.h,
              bottom: 12.h,
            ),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4.r,
                        offset: Offset(0, 2.h),
                      ),
                    ],
                  ),
                  child: TextField(
                    cursorColor: primary,
                    controller: searchController,
                    decoration: InputDecoration(
                      hintStyle: GoogleFonts.poppins(
                        color: Colors.grey.shade600,
                        fontSize: 14.sp,
                      ),
                      hintText: "Search cities, states, hotels...",
                      prefixIcon: Icon(Icons.search, color: Colors.black),
                      suffixIcon:
                          searchController.text.isNotEmpty
                              ? IconButton(
                                icon: Icon(Icons.clear_rounded, color: primary),
                                onPressed: clearSearch,
                              )
                              : null,
                      filled: true,
                      fillColor: Colors.transparent,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24.r),
                        borderSide: BorderSide(color: Colors.black),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 12.h,
                        horizontal: 8.w,
                      ),
                    ),
                    style: GoogleFonts.poppins(
                      color: Colors.black87,
                      fontSize: 14.sp,
                    ),
                    onSubmitted: (_) => onSearchPressed(),
                  ),
                ),
                SizedBox(height: 14.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 4.r,
                              offset: Offset(0, 2.h),
                            ),
                          ],
                        ),
                        child: DateRangePicker(
                          checkIn: checkIn,
                          checkOut: checkOut,
                          onTap: pickDateRange,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 4.r,
                              offset: Offset(0, 2.h),
                            ),
                          ],
                        ),
                        child: GuestsPicker(
                          adults: adults,
                          children: children,
                          rooms: rooms,
                          onTap: openGuestsPicker,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: SizedBox(height: 4.h)),
              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final section = staySections[index];
                  return // Inside HomeScreen's SliverList delegate
                  StaySection(
                    title: section['title'],
                    country: section['country'],
                    state: section['state'],
                    city: section['city'],
                    args: StaySectionArgs(
                      searchType: "citySearch",
                      searchQuery: [
                        section['city'],
                        section['state'],
                        section['country'],
                      ],
                      checkIn: checkIn,
                      checkOut: checkOut,
                      adults: adults,
                      children: children,
                      rooms: rooms,
                    ),
                  );
                }, childCount: staySections.length),
              ),
              SliverToBoxAdapter(child: SizedBox(height: 24.h)),
            ],
          ),
          SearchSuggestionsOverlay(
            isSearching: isSearching,
            suggestions: searchSuggestions,
            onSuggestionTap: onSuggestionTap,
          ),
        ],
      ),
    );
  }
}

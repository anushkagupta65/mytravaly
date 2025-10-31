import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mytravaly/src/models/currency.dart';
import 'package:mytravaly/src/models/search_list.dart';
import 'package:mytravaly/src/utils/app_constants.dart';
import 'package:mytravaly/src/widgets/currency_sheet.dart';
import 'package:mytravaly/src/widgets/filter_sheet.dart';
import 'package:mytravaly/src/widgets/hotel_card.dart';
import '../services/api_service.dart';

class SearchResultsScreen extends StatefulWidget {
  final String searchType;
  final List<String> searchQuery;
  final DateTime checkIn;
  final DateTime checkOut;
  final int adults;
  final int children;
  final int rooms;

  const SearchResultsScreen({
    super.key,
    required this.searchType,
    required this.searchQuery,
    required this.checkIn,
    required this.checkOut,
    required this.adults,
    required this.children,
    required this.rooms,
  });

  @override
  State<SearchResultsScreen> createState() => SearchResultsScreenState();
}

class SearchResultsScreenState extends State<SearchResultsScreen> {
  late ScrollController scrollController;
  List<SearchResult> allProperties = [];
  List<SearchResult> filteredProperties = [];
  bool isLoading = false;
  bool hasMore = true;
  bool isInitialLoading = true;
  String? error;

  final int limit = 5;
  List<String> preloaderList = [];

  String selectedCurrency = 'INR';
  List<CurrencyInfo> currencyList = [];
  bool currenciesLoading = true;

  final List<Map<String, String>> fallbackCurrencies = [
    {'code': 'USD', 'symbol': '\$'},
    {'code': 'EUR', 'symbol': 'EUR'},
    {'code': 'GBP', 'symbol': 'GBP'},
    {'code': 'INR', 'symbol': 'INR'},
    {'code': 'AED', 'symbol': 'AED'},
  ];

  Map<String, dynamic> appliedFilters = {};

  @override
  void initState() {
    super.initState();
    scrollController = ScrollController()..addListener(onScroll);
    loadCurrencies();
    loadMore();
  }

  @override
  void dispose() {
    scrollController.removeListener(onScroll);
    scrollController.dispose();
    super.dispose();
  }

  Future<void> loadCurrencies() async {
    setState(() => currenciesLoading = true);
    try {
      final list = await ApiService.getCurrencyList();
      if (list != null && list.isNotEmpty) {
        setState(() {
          currencyList = list;
          if (!currencyList.any((c) => c.code == selectedCurrency)) {
            selectedCurrency =
                currencyList
                    .firstWhere(
                      (c) => c.code == 'INR',
                      orElse: () => currencyList.first,
                    )
                    .code;
          }
        });
      } else {
        fallbackToStatic();
      }
    } catch (e) {
      fallbackToStatic();
    } finally {
      setState(() => currenciesLoading = false);
    }
  }

  void fallbackToStatic() {
    setState(() {
      currencyList =
          fallbackCurrencies
              .map(
                (m) => CurrencyInfo(
                  code: m['code']!,
                  name: m['code']!,
                  symbol: m['symbol']!,
                ),
              )
              .toList();
      if (!currencyList.any((c) => c.code == selectedCurrency))
        selectedCurrency = 'INR';
    });
  }

  void onScroll() {
    if (scrollController.position.pixels >=
            scrollController.position.maxScrollExtent - 200.h &&
        !isLoading &&
        hasMore) {
      loadMore();
    }
  }

  Future<void> loadMore({bool reset = false}) async {
    if (isLoading || (!hasMore && !reset)) return;

    if (reset) {
      setState(() {
        allProperties.clear();
        filteredProperties.clear();
        preloaderList.clear();
        hasMore = true;
        isInitialLoading = true;
        error = null;
      });
    } else {
      setState(() {
        isLoading = true;
        if (allProperties.isEmpty) isInitialLoading = true;
      });
    }

    try {
      final results = await ApiService.getSearchResultListOfHotels(
        checkIn: DateFormat('yyyy-MM-dd').format(widget.checkIn),
        checkOut: DateFormat('yyyy-MM-dd').format(widget.checkOut),
        adults: widget.adults,
        children: widget.children,
        rooms: widget.rooms,
        searchType: widget.searchType,
        searchQuery: widget.searchQuery,
        limit: limit,
        preloaderList: preloaderList,
        currency: selectedCurrency,
      );

      if (results == null || results.isEmpty) {
        setState(() => hasMore = false);
      } else {
        final newIds = results.map((e) => e.propertyCode).toList();
        if (reset) preloaderList.clear();
        preloaderList.addAll(newIds);

        setState(() {
          if (reset) {
            allProperties = results;
          } else {
            allProperties.addAll(results);
          }
          applyClientSideFilters();
          hasMore = results.length == limit;
        });
      }
    } catch (e) {
      setState(() => error = "Failed to load hotels. Please try again.");
    } finally {
      setState(() {
        isLoading = false;
        isInitialLoading = false;
      });
    }
  }

  void applyClientSideFilters() {
    List<SearchResult> temp = List.from(allProperties);

    final minPrice = appliedFilters['minPrice'] as int?;
    final maxPrice = appliedFilters['maxPrice'] as int?;
    final starRating = appliedFilters['starRating'] as int?;
    final freeWifi = appliedFilters['freeWifi'] as bool?;
    final freeCancellation = appliedFilters['freeCancellation'] as bool?;

    if (minPrice != null || maxPrice != null) {
      temp =
          temp.where((h) {
            final p = h.price.toInt();
            return (minPrice == null || p >= minPrice) &&
                (maxPrice == null || p <= maxPrice);
          }).toList();
    }

    if (starRating != null) {
      temp = temp.where((h) => h.propertyStar == starRating).toList();
    }

    if (freeWifi == true) {
      temp = temp.where((h) => h.freeWifi).toList();
    }

    if (freeCancellation == true) {
      temp = temp.where((h) => h.freeCancellation).toList();
    }

    filteredProperties = temp;
  }

  Future<void> retry() async {
    if (allProperties.isNotEmpty) {
      if (!hasMore) return;
      setState(() => error = null);
      await loadMore();
      return;
    }
    await loadMore(reset: true);
  }

  void applyCurrency(String currency) {
    if (selectedCurrency == currency) return;
    setState(() => selectedCurrency = currency);
    loadMore(reset: true);
  }

  void applyFilters(Map<String, dynamic> filters) {
    setState(() => appliedFilters = filters);
    applyClientSideFilters();
  }

  void openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (_) => FilterSheet(
            initialFilters: appliedFilters,
            onApply: applyFilters,
          ),
    );
  }

  void openCurrencySheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (_) => CurrencySheet(
            currencies: currencyList,
            selectedCode: selectedCurrency,
            onSelect: (code) {
              applyCurrency(code);
              Navigator.pop(context);
            },
          ),
    );
  }

  String get dateRangeLabel {
    final df = DateFormat('dd MMM');
    return '${df.format(widget.checkIn)} - ${df.format(widget.checkOut)} · '
        '${widget.rooms} room${widget.rooms > 1 ? 's' : ''} · '
        '${widget.adults + widget.children} guest${(widget.adults + widget.children) > 1 ? 's' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F5),
      appBar: buildAppBar(),
      body: buildBody(),
    );
  }

  PreferredSizeWidget buildAppBar() {
    final selectedCurrencyInfo = currencyList.firstWhere(
      (c) => c.code == selectedCurrency,
      orElse:
          () =>
              currencyList.isNotEmpty
                  ? currencyList.first
                  : CurrencyInfo(
                    code: 'INR',
                    name: 'Indian Rupee',
                    symbol: 'INR',
                  ),
    );

    return AppBar(
      automaticallyImplyLeading: true,
      shadowColor: Colors.black26,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [primary.withOpacity(0.20), primary.withOpacity(0.04)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      leadingWidth: 30.w,
      leading: IconButton(
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(Icons.chevron_left_outlined, size: 24),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 4.h),
          Text(
            "Search Results ..",
            style: GoogleFonts.playfairDisplay(
              shadows: [
                Shadow(
                  blurRadius: 4.r,
                  color: Colors.black.withOpacity(0.2),
                  offset: Offset(0, 2.h),
                ),
              ],
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6.sp,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            dateRangeLabel,
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(40.h),
        child: Padding(
          padding: EdgeInsets.only(left: 30.w, right: 12.w, bottom: 2.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: openCurrencySheet,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        selectedCurrencyInfo.code,
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Icon(Icons.keyboard_arrow_down_rounded, size: 16.sp),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              // Container(
              //   decoration: BoxDecoration(
              //     color: primary.withOpacity(0.1),
              //     borderRadius: BorderRadius.circular(30.r),
              //   ),
              //   child: IconButton(
              //     onPressed: openFilterSheet,
              //     icon: Badge(
              //       isLabelVisible: appliedFilters.isNotEmpty,
              //       label: Text(
              //         appliedFilters.length.toString(),
              //         style: TextStyle(fontSize: 10.sp),
              //       ),
              //       child: Icon(Icons.tune_rounded, size: 20.w),
              //     ),
              //     tooltip: "Filters",
              //     color: Colors.black,
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildBody() {
    if (isInitialLoading) {
      return Center(
        child: CircularProgressIndicator(color: primary, strokeWidth: 3.w),
      );
    }

    if (error != null ||
        (filteredProperties.isEmpty && !hasMore && allProperties.isNotEmpty)) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(18.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: primary.withOpacity(0.08),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: primary.withOpacity(0.1),
                      blurRadius: 12.r,
                      offset: Offset(0, 6.h),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(22.w),
                child: Icon(
                  Icons.search_off_rounded,
                  size: 96.w,
                  color: primary.withOpacity(0.7),
                ),
              ),
              SizedBox(height: 28.h),
              Text(
                filteredProperties.isEmpty
                    ? "No hotels match your filters"
                    : error!,
                style: GoogleFonts.poppins(
                  fontSize: 20.sp,
                  color: Colors.grey.shade800,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12.h),
              Text(
                filteredProperties.isEmpty
                    ? "Try adjusting your filters to see more results."
                    : "Oops! Something went wrong. Pull to refresh or tap 'Retry'.",
                style: GoogleFonts.poppins(
                  fontSize: 15.sp,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 30.h),
              ElevatedButton.icon(
                onPressed: retry,
                icon: Icon(Icons.refresh_rounded, size: 20.w),
                label: Text(
                  "Retry",
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: 32.w,
                    vertical: 14.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  elevation: 8,
                  minimumSize: Size(180.w, 50.h),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => loadMore(reset: true),
            color: primary,
            child: ListView.builder(
              controller: scrollController,
              padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 28.h),
              itemCount: filteredProperties.length + (hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == filteredProperties.length)
                  return buildLoadMoreShimmer();
                final currencySymbol =
                    currencyList
                        .firstWhere(
                          (c) => c.code == selectedCurrency,
                          orElse: () => currencyList.first,
                        )
                        .symbol;
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: HotelCard(
                    property: filteredProperties[index],
                    currencySymbol: currencySymbol,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget buildLoadMoreShimmer() {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                topRight: Radius.circular(16.r),
              ),
              child: Container(
                height: 220.h,
                width: double.infinity,
                color: Colors.grey.shade200,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      height: 16.h,
                      width: MediaQuery.of(context).size.width * 0.6,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      height: 10.h,
                      width: MediaQuery.of(context).size.width * 0.45,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      placeholderChip(width: 30.w, height: 32.h),
                      SizedBox(width: 10.w),
                      placeholderChip(width: 30.w, height: 32.h),
                      SizedBox(width: 10.w),
                      placeholderChip(width: 30.w, height: 32.h),
                      const Spacer(),
                      placeholderChip(width: 30.w, height: 32.h),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Container(
                        height: 16.h,
                        width: 40.w,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Container(
                        height: 16.h,
                        width: 60.w,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget placeholderChip({double width = 60, double height = 28}) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8.r),
      ),
    );
  }
}

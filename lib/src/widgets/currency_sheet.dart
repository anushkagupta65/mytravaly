import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mytravaly/src/models/currency.dart';
import 'package:mytravaly/src/utils/app_constants.dart';

class CurrencySheet extends StatelessWidget {
  final List<CurrencyInfo> currencies;
  final String selectedCode;
  final Function(String) onSelect;

  const CurrencySheet({
    super.key,
    required this.currencies,
    required this.selectedCode,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final sortedCurrencies =
        currencies.toList()..sort((a, b) => a.name.compareTo(b.name));

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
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
                        "Select Currency",
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
                Divider(height: 1.h),
                Expanded(
                  child: ListView.builder(
                    controller: controller,
                    padding: EdgeInsets.all(16.w),
                    itemCount: sortedCurrencies.length,
                    itemBuilder: (context, index) {
                      final currency = sortedCurrencies[index];
                      final isSelected = currency.code == selectedCode;

                      return InkWell(
                        onTap: () => onSelect(currency.code),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            vertical: 12.h,
                            horizontal: 8.w,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected ? primary.withOpacity(0.1) : null,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 40,
                                child: Text(
                                  currency.symbol,
                                  style: TextStyle(fontSize: 14.sp),
                                ),
                              ),
                              SizedBox(width: 16.w),
                              Expanded(
                                child: Text(
                                  currency.name,
                                  style: GoogleFonts.poppins(fontSize: 14.sp),
                                ),
                              ),
                              Text(
                                currency.code,
                                style: GoogleFonts.poppins(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      isSelected
                                          ? primary
                                          : Colors.grey.shade700,
                                ),
                              ),
                              if (isSelected) ...[
                                SizedBox(width: 8.w),
                                Icon(Icons.check, color: primary, size: 20.w),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
    );
  }
}

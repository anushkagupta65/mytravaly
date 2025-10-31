// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';

const String apiBaseUrl = 'https://api.mytravaly.com/public/v1/';
const String apiAuthToken = '71523fdd8d26f585315b4233e39d9263';

const Color primary = Color(0xFFFF6B5A);
const Color onPrimary = Color.fromARGB(255, 255, 75, 55);

void toastMessage(String message) {
  Fluttertoast.showToast(
    msg: message,
    toastLength: Toast.LENGTH_SHORT,
    gravity: ToastGravity.CENTER,
    timeInSecForIosWeb: 1,
    backgroundColor: onPrimary,
    textColor: Colors.white,
    fontSize: 16.sp,
  );
}

// ignore_for_file: deprecated_member_use, avoid_print, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mytravaly/src/utils/app_constants.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  SignInScreenState createState() => SignInScreenState();
}

class SignInScreenState extends State<SignInScreen> {
  bool isLoading = false;

  Future<void> handleGoogleSignIn() async {
    setState(() => isLoading = true);

    final user = await AuthService.signInWithGoogle();

    if (user != null) {
      print("Signed in: ${user.displayName}");
      toastMessage("Welcome ${user.displayName}!");
      await ApiService.registerDevice(context);
    } else {
      toastMessage("Sign-In Failed");
    }
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: primary,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.black,
                Colors.black,
                Colors.grey.shade900,
                Colors.grey.shade600,
                Colors.white,
                Colors.white,
              ],
            ),
            image: DecorationImage(
              colorFilter: ColorFilter.mode(
                Colors.white.withOpacity(0.4),
                BlendMode.dstATop,
              ),
              image: const AssetImage("assets/Home.jpeg"),
              fit: BoxFit.cover,
            ),
          ),
          child: Center(
            child: Padding(
              padding: EdgeInsets.only(left: 14.w, right: 14.w, bottom: 180.h),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          spreadRadius: 0,
                          blurRadius: 6.r,
                          color: Colors.black,
                          offset: Offset(0, 2.h),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/logov1.png',
                        height: 100.r,
                        width: 100.r,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SizedBox(height: 32.h),
                  Text(
                    "Find An Epic Stay With Us!",
                    style: GoogleFonts.playfairDisplay(
                      shadows: [
                        Shadow(
                          blurRadius: 8.r,
                          color: Colors.black.withOpacity(0.5),
                          offset: Offset(0, 4.h),
                        ),
                      ],
                      letterSpacing: 1.sp,
                      wordSpacing: 1.6.sp,
                      fontStyle: FontStyle.italic,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 32.h),
                  Text(
                    textAlign: TextAlign.center,
                    "Hotels, Resorts, Holiday Homes, Villas, Co-living And More At Best Price",
                    style: GoogleFonts.poppins(
                      letterSpacing: 1.sp,
                      wordSpacing: 1.sp,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 28.h),
                  isLoading
                      ? CircularProgressIndicator(color: primary)
                      : ElevatedButton.icon(
                        onPressed: handleGoogleSignIn,
                        icon: Image.network(
                          'https://www.google.com/favicon.ico',
                          width: 24.w,
                          height: 24.w,
                        ),
                        label: Text(
                          'Sign in with Google',
                          style: GoogleFonts.poppins(
                            color: Colors.black,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          elevation: 6,
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            side: BorderSide(color: primary, width: 1.w),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          minimumSize: Size(280.w, 40.h),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

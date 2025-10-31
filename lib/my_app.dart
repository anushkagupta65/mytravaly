// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart'; // <-- Add this
import 'package:mytravaly/src/screens/home_screen.dart';
import 'package:mytravaly/src/screens/sign_in_screen.dart';
import 'package:mytravaly/src/utils/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  late Future<bool> isSignedIn;

  @override
  void initState() {
    super.initState();
    isSignedIn = checkSignInStatus();
  }

  Future<bool> checkSignInStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('visitorToken');
    return token != null && token.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: isSignedIn,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: primary),
                    SizedBox(height: 16),
                    Text("Checking sign-in status..."),
                  ],
                ),
              ),
            ),
          );
        }
        final isSignedIn = snapshot.data ?? false;
        return ScreenUtilInit(
          designSize: const Size(360, 690),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return MaterialApp(
              title: 'MyTravaly',
              theme: ThemeData(
                primarySwatch: Colors.orange,
                useMaterial3: true,
                textTheme: const TextTheme(bodyMedium: TextStyle(fontSize: 14)),
              ),
              home: isSignedIn ? const HomeScreen() : const SignInScreen(),
              debugShowCheckedModeBanner: false,
              builder: (context, child) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(textScaleFactor: 0.85),
                  child: child!,
                );
              },
            );
          },
        );
      },
    );
  }
}

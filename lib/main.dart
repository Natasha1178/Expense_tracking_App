import 'package:expense_tracking_app/firebase_options.dart';
import 'package:expense_tracking_app/views/expense_page.dart';
import 'package:expense_tracking_app/views/homepage.dart';
import 'package:expense_tracking_app/views/login_screen.dart';
import 'package:expense_tracking_app/views/profile.dart';
import 'package:expense_tracking_app/views/signup_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    runApp(const MyApp());
  } catch (e) {
    print("Firebase Error: $e");
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Flutter Demo',
      
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
    appBarTheme: const AppBarTheme(
      iconTheme: IconThemeData(color: Colors.white), 
    ),
  ),
      home: HomePage(),

    );
  }
}

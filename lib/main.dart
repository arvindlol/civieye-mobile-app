import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'frontend/login.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  runApp(const MyApp(
    userMobile: '',
    report: '',
    firstName: '',
  ));
}

class MyApp extends StatelessWidget {
  final String userMobile;
  final String firstName;
  final dynamic report;
  const MyApp({super.key, required this.userMobile, required this.report, required this.firstName});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CivEye',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: PinLoginPage(
        userMobile: userMobile,
        firstName: firstName,
        report: report,
      ),
    );
  }
}

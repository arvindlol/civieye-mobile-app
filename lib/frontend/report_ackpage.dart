// lib/screens/reportDescrptionFeedback_screen.dart
import 'dart:async'; // <- for Timer
import 'dart:io'; // <- because we pass File(image)
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'feed.dart';
import 'home.dart';
import 'myreport.dart';
import 'profile.dart';
import 'remedy_screen.dart'; // <- navigate to RemedyScreen

const Color kBlue = Color(0xFF1D79FA);

class ReportDescrptionFeedbackScreen extends StatefulWidget {
  final String firstName;
  final String report;
  final String pin;
  final String userMobile;
  final File imageFile; // <- passed from ResultScreen
  final String address; // <- passed from ResultScreen

  const ReportDescrptionFeedbackScreen({
    super.key,
    required this.pin,
    required this.firstName,
    required this.report,
    required this.userMobile,
    required this.imageFile,
    required this.address,
  });

  @override
  State<ReportDescrptionFeedbackScreen> createState() =>
      _ReportDescrptionFeedbackScreenState();
}

class _ReportDescrptionFeedbackScreenState
    extends State<ReportDescrptionFeedbackScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();

    // Auto-advance to RemedyScreen after 5 seconds
    Timer(const Duration(seconds: 5), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => RemedyScreen(
            report: widget.report,
            firstName: widget.firstName,
            userMobile: widget.userMobile,
            pin: widget.pin,
            imageFile: widget.imageFile,
            initialDept: widget.address,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ===== TOP BAR (same style) =====
      appBar: AppBar(
        backgroundColor: kBlue,
        elevation: 0,
        title: Text(
          "CivEye",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w800,
            fontSize: 27,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Image.asset(
              "assets/images/notification.png",
              height: 36,
              width: 36,
              color: Colors.white,
            ),
          ),
        ],
        leading: const Padding(
          padding: EdgeInsets.only(left: 12),
          child: CircleAvatar(
            backgroundImage: AssetImage("assets/images/profile-image-user.png"),
            backgroundColor: kBlue,
          ),
        ),
      ),

      // ===== BODY (same layout + same image size 120x120) =====
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              "assets/images/done.png",
              height: 120,
              width: 120,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: Text(
                "Thank you. Your issue has been forwarded and will be resolved soon....",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: Colors.black,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),

      // ===== BOTTOM NAV (same) =====
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: kBlue,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        selectedFontSize: 0,
        unselectedFontSize: 0,
        items: [
          BottomNavigationBarItem(
              icon: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => HomeScreen(
                            firstName: widget.firstName,
                            pin: widget.pin,
                            userMobile: widget.userMobile,
                            report: widget.report)),
                  );
                },
                child: Image.asset("assets/images/home.png",
                    height: 28, width: 28),
              ),
              label: ""),
          BottomNavigationBarItem(
            icon: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MyReports(
                      firstName: widget.firstName,
                      userMobile: widget.userMobile,
                      pin: widget.pin,
                      report: widget.report,
                    ),
                  ),
                );
              },
              child: Image.asset("assets/images/report-card.png",
                  height: 28, width: 28),
            ),
            label: "",
          ),
          BottomNavigationBarItem(
            icon: GestureDetector(
              onTap: () {
                // Navigate to the community page when the user clicks on the community icon
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HomeFeedPage(
                      firstName: widget.firstName,
                      pin: widget.pin,
                      userMobile:
                          widget.userMobile, // ✅ carry forward correct mobile
                      report: widget.report,
                    ), // Assuming FeedPage is your community page
                  ),
                );
              },
              child: Image.asset("assets/images/community.png",
                  height: 34, width: 34),
            ),
            label: "",
          ),
          BottomNavigationBarItem(
              icon: GestureDetector(
                onTap: () {
                  // Navigate to ProfilePage when user taps the profile icon
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProfilePage(
                        firstName: widget.firstName,
                        pin: widget.pin,
                        userMobile: widget.userMobile,
                        report: widget.report,
                      ),
                    ),
                  );
                },
                child: Image.asset("assets/images/user-profile.png",
                    height: 28, width: 28),
              ),
              label: ""),
        ],
      ),
    );
  }
}

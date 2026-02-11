import 'package:civeye/frontend/home.dart';
import 'package:civeye/frontend/profile.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Importing Google Fonts
import 'package:intl/intl.dart';

import 'myreport.dart'; // To format the date

class ReportedIssuesScreen extends StatefulWidget {
  final dynamic report;
  final String userMobile;
  final String pin;
  final String firstName;

  const ReportedIssuesScreen(
      {super.key,
      required this.report,
      required this.firstName,
      required this.userMobile,
      required this.pin});

  @override
  State<ReportedIssuesScreen> createState() => _ReportedIssuesScreenState();
}

class _ReportedIssuesScreenState extends State<ReportedIssuesScreen> {
  int upvotes = 0;
  bool hasUpvoted = false; // Tracks if user already upvoted (single tap)

  // ===== THEME COLORS =====
  static const Color kBlue = Color(0xFF1D79FA);
  static const Color kPillBg = Color(0xFFE5F0FF);

  // ===== TEXT STYLES =====
  TextStyle get _h20 => GoogleFonts.poppins(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: const Color(0xFF0A1F44));
  TextStyle get _label20 => GoogleFonts.poppins(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: const Color(0xFF0A1F44));
  TextStyle get _value20 => GoogleFonts.poppins(
      fontSize: 20,
      fontWeight: FontWeight.w500,
      color: const Color(0xFF0A1F44));

  // 🔁 TOGGLE LOGIC: increments if not upvoted, decrements if already upvoted
  void _toggleUpvote() {
    setState(() {
      if (hasUpvoted) {
        if (upvotes > 0) upvotes--; // safety: don’t go below 0
        hasUpvoted = false;
      } else {
        upvotes++;
        hasUpvoted = true;
      }
    });
  }

  // Function to format date and time
  String formatDate(String dateTime) {
    try {
      DateTime parsedDate = DateTime.parse(dateTime);
      return DateFormat('dd/MM/yyyy').format(parsedDate);
    } catch (e) {
      return dateTime;
    }
  }

  String formatTime(String dateTime) {
    try {
      DateTime parsedDate = DateTime.parse(dateTime);
      return DateFormat('hh:mm a').format(parsedDate);
    } catch (e) {
      return dateTime;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Getting the status color dynamically
    Color statusColor = widget.report['statusColor'] != null
        ? Color(int.parse('0xFF${widget.report['statusColor'].substring(1)}'))
        : Colors.grey;

    return Scaffold(
      backgroundColor: Colors.white,

      // ===== APP BAR =====
      appBar: AppBar(
        backgroundColor: kBlue,
        elevation: 0,
        title: Text(
          "CivEye",
          style: GoogleFonts.poppins(
              fontWeight: FontWeight.w800, fontSize: 27, color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Image.asset("assets/images/notification.png",
                height: 36, width: 36, color: Colors.white),
          ),
        ],
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: CircleAvatar(
            backgroundImage:
                const AssetImage("assets/images/profile-image-user.png"),
            backgroundColor: kBlue,
          ),
        ),
      ),

      // ===== BODY =====
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== SECTION HEADER: "Reported Issues" with FADED side lines =====
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.0),
                            Colors.black.withOpacity(0.3)
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text("Reported Issues", style: _h20),
                  ),
                  Expanded(
                    child: Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.3),
                            Colors.black.withOpacity(0.0)
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ===== ISSUE TITLE =====
              Text(widget.report['category'] ?? "No Category", style: _h20),
              const SizedBox(height: 10),

              // ===== IMAGE AREA WITH TRANSPARENT BLACK OVERLAY =====
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 200,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.network(
                          widget.report['imageUrl'] ??
                              '', // Fetching the image dynamically
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned.fill(
                          child: Container(
                              color:
                                  Colors.black.withOpacity(0.35))), // overlay

                      // --- Upvote chip on image (black 1px stroke + shadow) ---
                      Positioned(
                        left: 12,
                        bottom: 12,
                        child: _chip(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.arrow_upward,
                                  color: kBlue, size: 20),
                              const SizedBox(width: 6),
                              Text(
                                "$upvotes",
                                style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black),
                              ),
                            ],
                          ),
                          onTap: _toggleUpvote,
                        ),
                      ),

                      // --- Share chip on image (black 1px stroke + shadow) ---
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: _chip(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.share_outlined,
                                  color: kBlue, size: 20),
                              const SizedBox(width: 8),
                              Text("Share",
                                  style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                          onTap: () {
                            // hook share later
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // ===== LOCATION =====
              Text("Location:", style: _label20),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                    color: kPillBg, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.report['location']['address'] ??
                            "No address provided",
                        style: GoogleFonts.poppins(
                            fontSize: 14, color: const Color(0xFF0A1F44)),
                      ),
                    ),
                    const Icon(Icons.location_on_outlined, color: kBlue),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ===== DESCRIPTION =====
              Text("Description:", style: _label20),
              const SizedBox(height: 8),
              Container(
                width: double
                    .infinity, // 🔧 makes the box stretch to the same side margin as the screen padding
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: kPillBg, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.report['description'] ??
                          "No description available",
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: Colors.grey[700]),
                    ),
                    const SizedBox(height: 8),
                    // ===== ADD DATE AND TIME INSIDE THE DESCRIPTION BOX =====
                    Divider(color: Colors.grey[300], thickness: 1),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formatDate(widget.report['createdAt'] ??
                              "No Date Available"),
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: Colors.grey[500]),
                        ),
                        Text(
                          formatTime(widget.report['createdAt'] ??
                              "No Time Available"),
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ===== STATUS =====
              Row(
                children: [
                  Text("Status:  ", style: _label20),
                  // Fetching the status color dynamically
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: widget.report['statusColor'] != null
                          ? Color(int.parse(
                              '0xFF${widget.report['statusColor'].substring(1)}'))
                          : Colors
                              .grey, // Default to grey if statusColor is not available
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(widget.report['status'] ?? "Status not available",
                      style: _value20),
                ],
              ),
              const SizedBox(height: 22),
              // ===== UPVOTE BUTTON (toggle; color flips accordingly) =====
              Center(
                child: SizedBox(
                  width: 260,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _toggleUpvote,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: hasUpvoted ? kPillBg : kBlue,
                      elevation: 6,
                      shape: const StadiumBorder(),
                      shadowColor: Colors.black26,
                    ),
                    child: Text(
                      "Upvote",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: hasUpvoted ? kBlue : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // ===== BOTTOM NAV (kept your icon sizes) =====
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
                              pin: widget.report['pin'],
                              userMobile: widget.userMobile,
                              report: widget.report,
                            )), // Navigate to HomeScreen
                  );
                },
                child: Image.asset("assets/images/home.png",
                    height: 28, width: 28),
              ),
              label: ""),
          BottomNavigationBarItem(
            icon: GestureDetector(
              onTap: () {
                // Navigate to MyReports when tapped, passing the user's mobile (userMobile)
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MyReports(
                      firstName: widget.firstName,
                      userMobile: widget
                          .userMobile, // Ensure userMobile is passed correctly
                      pin: widget.pin,
                      report: widget.report,
                    ), // Pass actual userMobile here
                  ),
                );
              },
              child: Image.asset("assets/images/report-card.png",
                  height: 28, width: 28),
            ),
            label: "", // Empty label to fix the error
          ),
          BottomNavigationBarItem(
              icon: Image.asset("assets/images/community.png",
                  height: 34, width: 34),
              label: ""),
          BottomNavigationBarItem(
              icon: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ProfilePage(
                              firstName: widget.firstName,
                              pin: widget.report['pin'],
                              userMobile: widget.userMobile,
                              report: widget.report,
                            )),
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

  // ===== REUSABLE: chip with black 1px stroke + shadow =====
  Widget _chip({required Widget child, VoidCallback? onTap}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border:
                Border.all(color: Colors.black, width: 1), // stroke = 1px black
            boxShadow: const [
              BoxShadow(
                  color: Colors.black26,
                  blurRadius: 6,
                  offset: Offset(0, 3)), // drop shadow
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

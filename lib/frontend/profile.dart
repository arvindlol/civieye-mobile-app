import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import 'home.dart';
import 'myreport.dart';
import 'login.dart'; // Add import for PinLoginPage

class ProfilePage extends StatefulWidget {
  final String pin; // The PIN from login page
  final String userMobile;
  final dynamic report;
  final String firstName;

  const ProfilePage(
      {super.key,
      required this.firstName,
      required this.pin,
      required this.userMobile,
      required this.report});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const Color kBlue = Color(0xFF1D79FA);
  bool _isLoading = true;
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    try {
      final response = await http.post(
        Uri.parse('http://192.168.137.1:5000/getUserDetails'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'pin': widget.pin}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _userData = data;
          _isLoading = false;
        });
      } else {
        throw Exception('Failed to load user data');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      debugPrint('Error fetching user data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1D79FA),
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: CircleAvatar(
            backgroundImage: const AssetImage(
              "assets/images/profile-image-user.png",
            ),
            backgroundColor: const Color(0xFF1D79FA),
          ),
        ),
        centerTitle: true,
        title: Text(
          "CivEye",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Image.asset(
              "assets/images/notification.png",
              height: 36,
              width: 36,
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _userData == null
              ? const Center(child: Text('No user data found'))
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile picture and name
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 25,
                            backgroundImage: AssetImage(
                                'assets/images/profile-image-user.png'), // User profile image
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${_userData!['firstName']} ${_userData!['lastName']}',
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: const Color(
                                  0xFF0A1F44), // Updated color for name
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Edit Profile',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1D79FA),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Dynamic profile details with boxes
                      ProfileDetail(
                        label: 'Name',
                        value:
                            '${_userData!['firstName']} ${_userData!['lastName']}',
                      ),
                      ProfileDetail(
                        label: 'Email',
                        value: _userData!['email'],
                      ),
                      ProfileDetail(
                        label: 'Phone Number',
                        value: _userData!['mobile'],
                      ),

                      // Location with box
                      const SizedBox(height: 20),
                      Text(
                        'Location',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0A1F44),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFFE5F0FF), // Box color for location
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _userData!['location']['address'] ??
                              'No address available',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ),

                      // Swipe to logout button
                      const Spacer(),
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            // Log out the user and navigate to the login page (PinLoginPage)
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PinLoginPage(
                                  firstName: widget.firstName,
                                  userMobile: widget.userMobile,
                                  report: widget.report,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            width: 260,
                            height: 54,
                            decoration: BoxDecoration(
                              color: kBlue,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: const Color(0xFFFFFFFF),
                                width: 1,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              "Log out",
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFFDFEFF),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
      // ===== BOTTOM NAV (kept your icon sizes) =====
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: const Color(0xFF1D79FA),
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
                  // Navigate to MyReports when tapped, passing the user's mobile (pin)
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MyReports(
                        firstName: widget.firstName,
                        pin: widget.pin,
                        userMobile: widget.userMobile,
                        report: widget.report,
                      ), // Pass pin as userMobile
                    ),
                  );
                },
                child: Image.asset("assets/images/report-card.png",
                    height: 28, width: 28),
              ),
              label: ""),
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
                              pin: widget.pin,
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
}

class ProfileDetail extends StatelessWidget {
  final String label;
  final String value;

  const ProfileDetail({required this.label, required this.value, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF0A1F44),
          ),
        ),
        const SizedBox(height: 5),
        // Box containing the value with fixed width of 16
        Container(
          width: double.infinity, // Fixed width (Adjust as needed)
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFE5F0FF), // Box color
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: const Color(0xFF6B7280), // Text color inside the box
            ),
            overflow: TextOverflow.ellipsis, // Ensures text fits inside
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

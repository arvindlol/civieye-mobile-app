import 'dart:convert';
import 'dart:async'; // Import the Timer package
import 'dart:io'; // ✅ Added for File('')
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'camera_screen.dart';
import 'package:civeye/frontend/repoted_issue.dart';
import 'feed.dart';
import 'myreport.dart';
import 'profile.dart';
import 'progress.dart';

class HomeScreen extends StatefulWidget {
  final String pin;
  final String userMobile;
  final dynamic report;
  final String firstName;
  const HomeScreen(
      {super.key,
      required this.firstName,
      required this.pin,
      required this.report,
      required this.userMobile});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> _reports = [];
  List<String> _imageUrls = [];
  List<String> _categories = [];
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late Timer _timer; // To control the automatic page swiping

  // ✅ Dynamic counts for statuses
  int reportedCount = 0;
  int inProgressCount = 0;
  int resolvedCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchReports();

    // Timer to change the page automatically every 3 seconds
    _timer = Timer.periodic(Duration(seconds: 3), (timer) {
      if (_currentPage < _imageUrls.length - 1) {
        _pageController.animateToPage(
          _currentPage + 1,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeIn,
        );
      } else {
        _pageController.animateToPage(
          0,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeIn,
        );
      }
    });
  }

  Future<void> _fetchReports() async {
    try {
      final response =
          await http.get(Uri.parse('http://192.168.137.1:5000/getReports'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _reports = data;
          _imageUrls = _reports
              .map<String>((report) => report['imageUrl'] ?? '')
              .toList();
          _categories = _reports
              .map<String>((report) => report['category'] ?? 'Unknown')
              .toList();

          // ✅ Calculate dynamic counts
          reportedCount = _reports.length;
          inProgressCount = _reports
              .where((r) =>
                  r['status'] == 'pending' || r['status'] == 'in-progress')
              .length;
          resolvedCount =
              _reports.where((r) => r['status'] == 'resolved').length;
        });
      } else {
        print('Failed to load reports');
      }
    } catch (e) {
      print('Error fetching reports: $e');
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1D79FA),
        elevation: 0,
        title: Text(
          "CivEye",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 27,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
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
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: CircleAvatar(
            backgroundImage: const AssetImage(
              "assets/images/profile-image-user.png",
            ),
            backgroundColor: const Color(0xFF1D79FA),
          ),
        ),
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ===== IMAGE SLIDER using PageView =====
                _imageUrls.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : Column(
                        children: [
                          SizedBox(
                            height: 180,
                            child: Stack(
                              children: [
                                PageView.builder(
                                  controller: _pageController,
                                  itemCount: _imageUrls.length,
                                  onPageChanged: (index) {
                                    setState(() {
                                      _currentPage = index;
                                    });
                                  },
                                  itemBuilder: (context, index) {
                                    return Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          child: _imageUrls[index].isNotEmpty
                                              ? Image.network(
                                                  _imageUrls[index],
                                                  width: double.infinity,
                                                  height: 180,
                                                  fit: BoxFit.cover,
                                                )
                                              : Container(
                                                  width: double.infinity,
                                                  height: 180,
                                                  color: Colors.grey.shade200,
                                                  child: const Center(
                                                      child: Icon(Icons.image,
                                                          color: Colors.grey)),
                                                ),
                                        ),
                                        Positioned(
                                          top: 10,
                                          left: 10,
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 5, horizontal: 10),
                                            decoration: BoxDecoration(
                                              color:
                                                  Colors.black.withOpacity(0.5),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              _categories[index],
                                              style: GoogleFonts.poppins(
                                                fontSize: 16,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),

                const SizedBox(height: 20),

                // ===== DYNAMIC STATUS COUNTS =====
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatus(
                        "Reported", reportedCount.toString(), Colors.red),
                    _buildStatus("In-Progress", inProgressCount.toString(),
                        Colors.amber),
                    _buildStatus(
                        "Resolved", resolvedCount.toString(), Colors.green),
                  ],
                ),

                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 1,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.0),
                              Colors.black.withOpacity(0.3),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        "Quick Action",
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0A1F44),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 1,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.3),
                              Colors.black.withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5F0FF),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => CameraScreen(pin: widget.pin,userMobile: widget.userMobile,firstName: widget.firstName,report: widget.report,)),
                          );
                        },
                        child: const _QuickAction(
                          icon: Icons.camera_alt,
                          label: "Report issue",
                        ),
                      ),
                      const _QuickAction(
                          icon: Icons.phone, label: "Emergency call"),
                      // ✅ Progress quick action -> navigate to ProgressTrackingScreen
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProgressTrackingScreen(
                                pin: widget.pin,
                                userMobile: widget.userMobile,
                                imageFile: File(''), // placeholder if no local image
                                firstName: widget.firstName,
                                report: widget.report,
                              ),
                            ),
                          );
                        },
                        child: const _QuickAction(
                            icon: Icons.timeline, label: "Progress"),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 1,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.0),
                              Colors.black.withOpacity(0.3),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        "Reported Issues",
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0A1F44),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 1,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.3),
                              Colors.black.withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: _reports.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                          itemCount: _reports.length,
                          itemBuilder: (context, index) {
                            var report = _reports[index];
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ReportedIssuesScreen(
                                      firstName: widget.firstName,
                                      report: report,
                                      userMobile: widget.userMobile,
                                      pin: widget.pin,
                                    ),
                                  ),
                                );
                              },
                              child: _IssueCard(
                                title: report['category'] ?? "No Category",
                                subtitle: _shortenAddress(report['location']
                                        ['address'] ??
                                    "No Address"),
                                statusColor: report['statusColor'] != null
                                    ? Color(int.parse(
                                        '0xFF${report['statusColor'].substring(1)}'))
                                    : Colors.grey,
                                imageUrl: report['imageUrl'] ?? "",
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: const Color(0xFF1D79FA),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        selectedFontSize: 0,
        unselectedFontSize: 0,
        items: [
          BottomNavigationBarItem(
              icon:
                  Image.asset("assets/images/home.png", height: 28, width: 28),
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
              builder: (_) => HomeFeedPage(firstName: widget.firstName,
            pin: widget.pin,
            userMobile: widget.userMobile, // ✅ carry forward correct mobile
            report: widget.report,), // Assuming FeedPage is your community page
            ),
          );
        },
        child: Image.asset("assets/images/community.png", height: 34, width: 34),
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

  String _shortenAddress(String address) {
    List<String> words = address.split(" ");
    return words.take(3).join(" ");
  }

  // Method to create the status widget
  Widget _buildStatus(String label, String count, Color color) {
    return Column(
      children: [
        Row(
          children: [
            Icon(Icons.circle, color: color, size: 12),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          count,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// Quick Action Widget
class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;

  const _QuickAction({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: Colors.white,
          radius: 22,
          child: Icon(
            icon,
            size: 22,
            color: const Color(0xFF1D79FA),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// Issue Card Widget
class _IssueCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color statusColor;
  final String imageUrl;

  const _IssueCard({
    required this.title,
    required this.subtitle,
    required this.statusColor,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 85,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 3,
        child: ListTile(
          leading: imageUrl.isNotEmpty
              ? Image.network(imageUrl,
                  width: 40, height: 40, fit: BoxFit.cover)
              : Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.image, color: Colors.grey),
                ),
          title: Row(
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.circle, color: statusColor, size: 10),
            ],
          ),
          subtitle: Text(
            subtitle,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          trailing:
              const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
        ),
      ),
    );
  }
}

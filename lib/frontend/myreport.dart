import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'home.dart';
import 'profile.dart';

class MyReports extends StatefulWidget {
  final String pin; // User's PIN
  final String userMobile;
  final dynamic report;
  final String firstName;

  const MyReports({
    super.key,
    required this.firstName,
    required this.pin,
    required this.userMobile,
    required this.report,
  });

  @override
  State<MyReports> createState() => _MyReportsState();
}

class _MyReportsState extends State<MyReports> {
  List<dynamic> _userReports = [];
  String userMobile = '';
  String selectedFilter = "All"; // Filter: All, Pending, Resolved

  int totalCount = 0;
  int unresolvedCount = 0;
  int resolvedCount = 0;

  @override
  void initState() {
    super.initState();
    fetchUserMobile();
  }

  // Fetch user's mobile by PIN
  Future<void> fetchUserMobile() async {
    try {
      final response = await http.post(
        Uri.parse('http://192.168.137.1:5000/getUserMobileByPin'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'pin': widget.pin}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          userMobile = data['mobile'];
        });
        fetchUserReports();
      } else {
        throw Exception('Failed to fetch user mobile');
      }
    } catch (e) {
      debugPrint('Error fetching user mobile: $e');
    }
  }

  // Fetch reports for userMobile
  Future<void> fetchUserReports() async {
    if (userMobile.isEmpty) return;

    try {
      final response = await http.post(
        Uri.parse('http://192.168.137.1:5000/getReportsByMobile'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userMobile': userMobile}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _userReports = data;

          // Calculate counts dynamically
          totalCount = _userReports.length;
          unresolvedCount = _userReports
              .where((r) =>
                  r['status'] == 'pending' || r['status'] == 'in-progress')
              .length;
          resolvedCount =
              _userReports.where((r) => r['status'] == 'resolved').length;
        });
      } else {
        throw Exception('Failed to load user reports');
      }
    } catch (e) {
      debugPrint('Error fetching user reports: $e');
    }
  }

  // Returns filtered reports based on selected filter
  List<dynamic> get filteredReports {
    if (selectedFilter == "All") return _userReports;
    if (selectedFilter == "Pending") {
      return _userReports
          .where(
              (r) => r['status'] == 'pending' || r['status'] == 'in-progress')
          .toList();
    }
    if (selectedFilter == "Resolved") {
      return _userReports.where((r) => r['status'] == 'resolved').toList();
    }
    return _userReports;
  }

  // Helper to get status color
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return Colors.green;
      case 'in-progress':
        return Colors.orange;
      case 'pending':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1D79FA),
        elevation: 0,
        title: const Text(
          "CivEye",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Align(
            alignment: Alignment.center,
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child:
                  const Icon(Icons.person, color: Color(0xFF1D79FA), size: 16),
            ),
          ),
        ),
        actions: [
          IconButton(
              onPressed: () {},
              icon: const Icon(Icons.notifications_none, color: Colors.white))
        ],
      ),
      body: _userReports.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Center(
                    child: Container(
                      width: 352,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1D79FA),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _filterButton("All", totalCount),
                          _filterButton("Pending", unresolvedCount),
                          _filterButton("Resolved", resolvedCount),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredReports.length,
                    itemBuilder: (context, index) {
                      var report = filteredReports[index];
                      return IssueCard(
                        status: report['status'] ?? "No Status",
                        statusColor:
                            _getStatusColor(report['status'] ?? "pending"),
                        description:
                            report['description'] ?? "No description available",
                        upvotes: 0,
                        imageUrl: report['imageUrl'] ?? '',
                        createdAt: report['createdAt'] ?? "No Date",
                      );
                    },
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
              onTap: () {},
              child: Image.asset("assets/images/report-card.png",
                  height: 28, width: 28),
            ),
            label: "",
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

  Widget _filterButton(String filterName, int count) {
    bool selected = (selectedFilter == filterName);
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = filterName;
        });
      },
      child: Container(
        width: 97,
        height: 29,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          "$filterName $count",
          style: TextStyle(
            fontSize: 14,
            color: selected ? const Color(0xFF0A1F44) : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// IssueCard remains unchanged
class IssueCard extends StatelessWidget {
  final String status;
  final Color statusColor;
  final String description;
  final int upvotes;
  final String imageUrl;
  final String createdAt;

  const IssueCard({
    super.key,
    required this.status,
    required this.statusColor,
    required this.description,
    required this.upvotes,
    required this.imageUrl,
    required this.createdAt,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE5F0FF),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: imageUrl.isNotEmpty
                    ? Image.network(imageUrl,
                        width: double.infinity, height: 160, fit: BoxFit.cover)
                    : const Center(
                        child:
                            Icon(Icons.image, size: 50, color: Colors.white70)),
              ),
              Positioned(
                left: 12,
                top: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    formatDate(createdAt),
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              Positioned(
                right: 12,
                top: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                              color: statusColor, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text(status,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: statusColor)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text("Description:",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 4),
              Text(description,
                  style: const TextStyle(color: Colors.black87, fontSize: 13)),
            ]),
          ),
          const Divider(height: 1, color: Colors.black12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.arrow_upward, size: 18, color: Colors.blue),
                const SizedBox(width: 4),
                Text("$upvotes",
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, color: Colors.black87)),
                const SizedBox(width: 6),
                Text("Upvote",
                    style:
                        TextStyle(color: Colors.blue.shade700, fontSize: 13)),
                const Spacer(),
                Row(
                  children: const [
                    Text("More Details",
                        style: TextStyle(
                            color: Color(0xFF0066CC),
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios,
                        size: 14, color: Color(0xFF0066CC)),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  String formatDate(String dateTime) {
    try {
      DateTime parsedDate = DateTime.parse(dateTime);
      return "${parsedDate.day}/${parsedDate.month}/${parsedDate.year}";
    } catch (e) {
      return "Invalid Date";
    }
  }
}

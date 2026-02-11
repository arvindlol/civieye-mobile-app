import 'package:flutter/material.dart';
import 'mycommunity.dart'; // Importing MyCommunityPage

class CommunityReportsPage extends StatefulWidget {
    final String pin;
  final String userMobile;
  final dynamic report;
  final String firstName;
  const CommunityReportsPage({super.key,required this.firstName,
      required this.pin,
      required this.report,
      required this.userMobile});

  @override
  State<CommunityReportsPage> createState() => _CommunityReportsPageState();
}

class _CommunityReportsPageState extends State<CommunityReportsPage> {
  int _selectedTab = 0; // 0 = Reports, 1 = Members

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ✅ AppBar
      appBar: AppBar(
        backgroundColor: const Color(0xFF1D79FA),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "CivEye",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: Colors.white,
          ),
        ),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundImage: AssetImage("assets/brightstreets.png"),
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: Icon(Icons.notifications_none, color: Colors.white, size: 26),
          ),
        ],
      ),

      body: Column(
        children: [
          // ✅ Cover image with overlay
          Stack(
            children: [
              Container(
                height: 180,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/brightstreetscard.png"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.10),
                ),
              ),
              Positioned(
                left: 10,
                top: 4,
                child: const Text(
                  "Bright Streets",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Positioned(
                right: 8,
                top: 1,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white, // ⬅️ white background
                    foregroundColor: const Color(0xFF1D79FA), // ⬅️ blue text
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 1), // ⬅️ smaller by 4
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold, // ⬅️ bold text
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: () {},
                  child: const Text("Post"),
                ),
              ),
              const Positioned(
                right: 12,
                bottom: 12,
                child: Text(
                  "More Details >",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),

          // ✅ Stats row
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFE5F0FF),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
              boxShadow: [
                BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                _StatItem(value: "120", label: "Reports"),
                _StatDivider(),
                _StatItem(value: "35", label: "Reporters"),
                _StatDivider(),
                _StatItem(value: "90", label: "Issue Solved"),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ✅ Tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60.0), // reduced spacing
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => setState(() => _selectedTab = 0),
                  child: _TabItem(label: "Reports", active: _selectedTab == 0),
                ),
                GestureDetector(
                  onTap: () => setState(() => _selectedTab = 1),
                  child: _TabItem(label: "Members", active: _selectedTab == 1),
                ),
              ],
            ),
          ),

          Divider(color: Colors.grey.shade300, thickness: 1, height: 1),
          const SizedBox(height: 12),

          Expanded(
            child: _selectedTab == 0 ? _buildReportsList() : _buildMembersList(),
          ),
        ],
      ),

      // ✅ Bottom Navigation Bar with custom icons
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0, // Keep the Feed tab active
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF0A1F44),
        unselectedItemColor: Colors.black54,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        onTap: (index) {
          if (index == 2) { // The index of the Community tab
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => MyCommunityPage(firstName: 'firstName',pin: 'pin', report: 'report', userMobile: 'userMobile',)),
            );
          }
          // Handle other tabs' navigation if needed
        },
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/home.png", // Home icon
              height: 28,
              width: 28,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/report-card.png", // Report card icon
              height: 28,
              width: 28,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/community.png", // Community icon
              height: 34,
              width: 34,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/user-profile.png", // User profile icon
              height: 28,
              width: 28,
            ),
            label: '',
          ),
        ],
      ),
    );
  }

  // ✅ Reports tab content
  Widget _buildReportsList() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      children: const [
        _ReportCard(
          daysAgo: "2 Days",
          status: "Resolved",
          statusColor: Colors.green,
          image: "assets/streetlight1.png",
          description: "Streetlight not working near Anna Nagar main road.",
          reporter: "Aryan",
          upvotes: 500,
        ),
        SizedBox(height: 16),
        _ReportCard(
          daysAgo: "2 Days",
          status: "In-Progress",
          statusColor: Colors.orange,
          image: "assets/streetlight2.png",
          description: "Flickering streetlight outside bus stand in T Nagar.",
          reporter: "Aryan",
          upvotes: 320,
        ),
      ],
    );
  }

  // ✅ Members tab content (unchanged from your base)
  Widget _buildMembersList() {
    final members = [
      {"name": "Arvind Ravi", "score": 87},
      {"name": "Arun Prakash", "score": 83},
      {"name": "Ashna", "score": 81},
      {"name": "Anirudh", "score": 75},
      {"name": "Meera", "score": 72},
      {"name": "Rahul", "score": 70},
      {"name": "Divya", "score": 66},
      {"name": "Pranav", "score": 63},
    ];

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      itemCount: members.length,
      separatorBuilder: (_, __) => Divider(color: Colors.grey.shade300, height: 1),
      itemBuilder: (context, index) {
        final member = members[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Text(
                "${index + 1}",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 25),
              const CircleAvatar(
                radius: 18,
                backgroundColor: Color(0xFF1D79FA),
                child: Icon(Icons.person, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  member["name"] as String,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                "${member["score"]} Reports",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0A1F44)),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------- Sub Widgets ----------

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0A1F44),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Colors.black87),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 28, color: Color(0xFFB0B8C4));
  }
}

class _TabItem extends StatelessWidget {
  final String label;
  final bool active;
  const _TabItem({required this.label, this.active = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 22,
            fontWeight: active ? FontWeight.bold : FontWeight.w400,
            color: active ? const Color(0xFF1D79FA) : Colors.black54,
          ),
        ),
        const SizedBox(height: 4),
        if (active) Container(height: 2, width: 90, color: const Color(0xFF1D79FA)),
      ],
    );
  }
}

// ✅ Reuse ReportCard (unchanged)
class _ReportCard extends StatelessWidget {
  final String daysAgo;
  final String status;
  final Color statusColor;
  final String image;
  final String description;
  final String reporter;
  final int upvotes;

  const _ReportCard({
    required this.daysAgo,
    required this.status,
    required this.statusColor,
    required this.image,
    required this.description,
    required this.reporter,
    required this.upvotes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                child: Image.asset(image, height: 160, width: double.infinity, fit: BoxFit.cover),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(daysAgo, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: statusColor, width: 1.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(width: 8, height: 8, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text(status, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: statusColor)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Description:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0A1F44))),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(radius: 14, backgroundImage: AssetImage("assets/brightstreets.png")),
                        const SizedBox(width: 8),
                        Text(reporter, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                      ],
                    ),
                    const Text("More Details >", style: TextStyle(fontSize: 12, color: Color(0xFF1D79FA), fontWeight: FontWeight.w500)),
                  ],
                ),
                const SizedBox(height: 6),
                Divider(color: Colors.grey.shade300, thickness: 1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Color(0xFFF0F4FF), borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        children: [
                          const Icon(Icons.arrow_upward, size: 16, color: Color(0xFF1D79FA)),
                          const SizedBox(width: 4),
                          Text("$upvotes", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1D79FA))),
                        ],
                      ),
                    ),
                    Row(
                      children: const [
                        Icon(Icons.mode_comment_outlined, size: 18, color: Colors.black54),
                        SizedBox(width: 6),
                        Text("Comment", style: TextStyle(fontSize: 12, color: Colors.black54)),
                      ],
                    ),
                    Row(
                      children: const [
                        Icon(Icons.share_outlined, size: 18, color: Colors.black54),
                        SizedBox(width: 6),
                        Text("Share", style: TextStyle(fontSize: 12, color: Colors.black54)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

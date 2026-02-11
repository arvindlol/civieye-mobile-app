import 'package:flutter/material.dart';
import 'mycommunity.dart'; // Importing MyCommunityPage

class LeaderboardPage extends StatelessWidget {
    final String pin;
  final String userMobile;
  final dynamic report;
  final String firstName;

  const LeaderboardPage({super.key,required this.firstName,
      required this.pin,
      required this.report,
      required this.userMobile});

  @override
  Widget build(BuildContext context) {
    final blue = const Color(0xFF1D79FA);
    final navy = const Color(0xFF0A1F44);

    // Sample data with more members
    final rows = const [
      _RankData(rank: 4, name: "Arvind Ravi", reports: 87),
      _RankData(rank: 5, name: "Arun Prakash", reports: 83),
      _RankData(rank: 6, name: "Ashna", reports: 81),
      _RankData(rank: 7, name: "Anirudh", reports: 75),
      _RankData(rank: 8, name: "Divya", reports: 72),
      _RankData(rank: 9, name: "Abishek", reports: 69),
      _RankData(rank: 10, name: "Uma", reports: 64),
      _RankData(rank: 11, name: "Karthik", reports: 62),
      _RankData(rank: 12, name: "Meena", reports: 60),
      _RankData(rank: 13, name: "Naveen", reports: 58),
      _RankData(rank: 14, name: "Priya", reports: 55),
      _RankData(rank: 15, name: "Ramesh", reports: 53),
      _RankData(rank: 16, name: "Suresh", reports: 50),
      _RankData(rank: 17, name: "Lakshmi", reports: 47),
      _RankData(rank: 18, name: "Vishal", reports: 45),
      _RankData(rank: 19, name: "Harini", reports: 42),
      _RankData(rank: 20, name: "Gokul", reports: 40),
    ];

    return Scaffold(
      backgroundColor: Colors.white,

      // ✅ AppBar with custom notification icon
      appBar: AppBar(
        backgroundColor: blue,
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
          padding: const EdgeInsets.all(8),
          child: CircleAvatar(
            backgroundImage: const AssetImage("assets/brightstreets.png"),
            backgroundColor: Colors.white.withOpacity(.2),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Image.asset(
              "assets/images/notification.png", // Custom notification icon
              height: 28,
              width: 28,
              color: Colors.white,
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          // ✅ Blue header block
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
            color: blue,
            child: Column(
              children: [
                // Leader Board title
                Row(
                  children: [
                    Expanded(
                        child: Container(
                            height: 1.2, color: Colors.white.withOpacity(.6))),
                    const SizedBox(width: 10),
                    const Text(
                      "LeaderBoard",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Container(
                            height: 1.2, color: Colors.white.withOpacity(.6))),
                  ],
                ),
                const SizedBox(height: 16),

                // Podium with raised 1st place
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: const [
                    Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: _Medalist(
                        name: "#2 Sam",
                        reports: 93,
                        radius: 28,
                        borderColor: Color(0xFFC0C0C0), // Silver
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: 16), // raised 16px
                      child: _Medalist(
                        name: "#1 Anu",
                        reports: 96,
                        radius: 36,
                        borderColor: Color(0xFFFFD700), // Gold
                        isCenter: true,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: _Medalist(
                        name: "#3 Vijolin",
                        reports: 90,
                        radius: 28,
                        borderColor: Color(0xFFCD7F32), // Bronze
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 8), // reduced spacing by 6px

          // ✅ Label header
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFE5F0FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: const [
                Expanded(
                  child: Text(
                    "Rank",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0A1F44),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    "User",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0A1F44),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    "Reports",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0A1F44),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // ✅ Scrollable list
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: rows.length,
              separatorBuilder: (_, __) =>
                  Divider(color: Colors.grey.shade300, height: 1),
              itemBuilder: (context, i) {
                return _RankRow(data: rows[i], navy: navy);
              },
            ),
          ),

          // ✅ Fixed "You" rank (reduced height by 10px)
          Container(
            padding:
                const EdgeInsets.symmetric(vertical: 2, horizontal: 16), // reduced
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFE5F0FF),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.08),
                  blurRadius: 8,
                  offset: const Offset(0, -1),
                ),
              ],
            ),
            child: _RankRow(
              data: const _RankData(rank: 76, name: "You", reports: 21),
              navy: navy,
              bigFont: false,
              smallAvatar: false,
            ),
          ),
        ],
      ),

      // ✅ Bottom nav with custom icons
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: navy,
        unselectedItemColor: Colors.black54,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        onTap: (index) {
          if (index == 2) { // The index of the Community tab
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => MyCommunityPage(firstName: firstName,
            pin:pin,
            userMobile:userMobile, // ✅ carry forward correct mobile
            report:report,)), // Navigating to MyCommunityPage
            );
          }
          // Handle other tabs' navigation if needed
        },
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/images/home.png", // Home icon
              height: 28,
              width: 28,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/images/report-card.png", // Report card icon
              height: 28,
              width: 28,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/images/community.png", // Community icon
              height: 34,
              width: 34,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/images/user-profile.png", // User profile icon
              height: 28,
              width: 28,
            ),
            label: '',
          ),
        ],
      ),
    );
  }
}

/* --------------------------- Medalist --------------------------- */

class _Medalist extends StatelessWidget {
  final String name;
  final int reports;
  final double radius;
  final Color borderColor;
  final bool isCenter;

  const _Medalist({
    required this.name,
    required this.reports,
    required this.radius,
    required this.borderColor,
    this.isCenter = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: radius,
          backgroundImage: const AssetImage("assets/brightstreets.png"),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: borderColor, width: 2.5),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          "$reports Reports",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

/* --------------------------- Rank Row --------------------------- */

class _RankData {
  final int rank;
  final String name;
  final int reports;
  const _RankData(
      {required this.rank, required this.name, required this.reports});
}

class _RankRow extends StatelessWidget {
  final _RankData data;
  final Color navy;
  final bool bigFont;
  final bool smallAvatar;

  const _RankRow(
      {required this.data,
      required this.navy,
      this.bigFont = false,
      this.smallAvatar = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          // Rank
          Expanded(
            child: Text(
              "#${data.rank}",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: navy,
                fontWeight: FontWeight.w700,
                fontSize: bigFont ? 20 : 18,
              ),
            ),
          ),

          // Player
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.only(left: 28),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: smallAvatar ? 12 : 16,
                    backgroundColor: const Color(0xFF1D79FA),
                    child: Icon(Icons.person,
                        size: smallAvatar ? 12 : 16, color: Colors.white),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    data.name,
                    style: TextStyle(
                      color: navy,
                      fontSize: bigFont ? 18 : 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Reports
          Expanded(
            child: Text(
              "${data.reports}",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: navy,
                fontSize: bigFont ? 20 : 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


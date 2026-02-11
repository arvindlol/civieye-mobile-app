import 'package:flutter/material.dart';
import 'feed.dart'; // Importing myfeed.dart
import 'globalrankingpage.dart'; // Importing globalrankingpage.dart
import 'communityreportspage.dart'; // Importing communityreportspage.dart

class MyCommunityPage extends StatelessWidget {
  final String pin;
  final String userMobile;
  final dynamic report;
  final String firstName;
  const MyCommunityPage({super.key,
      required this.firstName,
      required this.pin,
      required this.report,
      required this.userMobile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ✅ AppBar with custom notification icon
      appBar: AppBar(
        backgroundColor: const Color(0xFF1D79FA),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "CivEye",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundImage: AssetImage("assets/brightstreets.png"),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Image.asset(
              "assets/images/notification.png",  // Replace with correct asset path
              height: 28,
              width: 28,
              color: Colors.white,
            ),
          ),
        ],
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Greeting & Stats
          Container(
            color: const Color(0xFF1D79FA),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Hello, Aryan 👋",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: const [
                      _StatItem(value: "44", label: "Reports"),
                      _StatDivider(),
                      _StatItem(value: "76", label: "Ranking"),
                      _StatDivider(),
                      _StatItem(
                        value: "",
                        label: "Badge",
                        icon: Icons.workspace_premium,  // 🏅 medal-style
                        iconColor: Color(0xFFFFD700),   // gold color
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ✅ Community Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  "All Community",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0A1F44),
                  ),
                ),
                Text(
                  "View all >",
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF1D79FA),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ✅ Community Icons evenly spaced
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: const [
                Expanded(
                  child: _CommunityIcon(
                    image: "assets/sanitationwatchers.png",
                    label: "Sanitation\nWatchers",
                  ),
                ),
                Expanded(
                  child: _CommunityIcon(
                    image: "assets/roadprotectors.png",
                    label: "Road\nProtectors",
                  ),
                ),
                Expanded(
                  child: _CommunityIcon(
                    image: "assets/brightstreets.png",
                    label: "Bright\nStreets",
                  ),
                ),
                Expanded(
                  child: _CommunityIcon(
                    image: "assets/waterguardians.png",
                    label: "Water\nGuardians",
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // ✅ Tabs centered & equally spaced
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TabItem(
                label: "My feed",
                active: false,
                onTap: () {
                  // Navigate to My Feed page
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => HomeFeedPage(firstName: firstName,
            pin:pin,
            userMobile:userMobile, // ✅ carry forward correct mobile
            report:report,)),
                  );
                },
              ),
              const SizedBox(width: 40),
              _TabItem(
                label: "My community",
                active: true,
              ),
              const SizedBox(width: 40),
              _TabItem(
                label: "Top contributors",
                active: false,
                onTap: () {
                  // Navigate to Global Ranking page
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => LeaderboardPage(firstName: firstName,pin: pin, report: report, userMobile: userMobile, )),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 28),

          // ✅ Cards with scrollbar
          Expanded(
            child: Scrollbar(
              thumbVisibility: true,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _CommunityCard(
                    title: "Bright Streets",
                    members: "10k+ Members",
                    image: "assets/brightstreetscard.png",
                    onPressed: () {
                      // Navigate to Community Report page
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => CommunityReportsPage(firstName: firstName, pin: pin,userMobile: userMobile,report: report,)),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  _CommunityCard(
                    title: "Road Protectors",
                    members: "2k+ Members",
                    image: "assets/roadprotectorscard.png",
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),

      // ✅ Bottom Navigation Bar with custom icons
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2, // Keep Community tab active by default
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF0A1F44),
        unselectedItemColor: Colors.black54,
        showSelectedLabels: false,
        showUnselectedLabels: false,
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

// ---------- Sub Widgets ----------

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final IconData? icon;
  final Color? iconColor;

  const _StatItem({
    required this.value,
    required this.label,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        icon != null
            ? Icon(icon, color: iconColor ?? const Color(0xFF1D79FA), size: 28)
            : Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A1F44),
                ),
              ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF0A1F44),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 32,
      color: const Color(0xFFB0B8C4), // ✅ darker grey for visibility
    );
  }
}

class _CommunityIcon extends StatelessWidget {
  final String image;
  final String label;

  const _CommunityIcon({required this.image, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundImage: AssetImage(image),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF0A1F44),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _TabItem extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _TabItem({required this.label, this.active = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: active ? FontWeight.bold : FontWeight.w400,
              color: active ? const Color(0xFF1D79FA) : Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          if (active)
            Container(
              height: 2,
              width: 50,
              color: const Color(0xFF1D79FA),
            ),
        ],
      ),
    );
  }
}

class _CommunityCard extends StatelessWidget {
  final String title;
  final String members;
  final String image;
  final VoidCallback? onPressed;

  const _CommunityCard({
    required this.title,
    required this.members,
    required this.image,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: DecorationImage(
          image: AssetImage(image),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            // ignore: deprecated_member_use
            Colors.black.withOpacity(0.35),
            BlendMode.darken,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              members,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
              ),
            ),
            const Spacer(),
            SizedBox(
              height: 34,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF0A1F44),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: onPressed,
                child: const Text(
                  "View Community",
                  style: TextStyle(fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

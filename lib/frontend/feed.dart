import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // added for AppBar title styling
import 'myreport.dart';
import 'profile.dart';
import 'mycommunity.dart';
import 'globalrankingpage.dart';

// ===== added for dynamic fetch of community names =====
import 'dart:convert';
import 'package:http/http.dart' as http;
// =====================================================

const kBlue = Color(0xFF1D79FA);
const kNavy = Color(0xFF0A1F44);
const kGrey = Color(0xFF676A6B);
const kPageBg = Colors.white;

const _screenHPad = EdgeInsets.symmetric(horizontal: 18.0);

class HomeFeedPage extends StatelessWidget {
  const HomeFeedPage({
    super.key,
    required this.firstName,
    required this.pin,
    required this.userMobile,
    required this.report,
  });

  final String firstName;
  final String pin;
  final String userMobile;
  final dynamic report;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPageBg, // page background is white

      // -------- AppBar copied from home.dart (for consistency) --------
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
      // ---------------------------------------------------------------

      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: kBlue,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        selectedFontSize: 0,
        unselectedFontSize: 0,
        items: [
          BottomNavigationBarItem(
            icon: Image.asset("assets/images/home.png", height: 28, width: 28),
            label: "",
          ),
          BottomNavigationBarItem(
            icon: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MyReports(
                      firstName: firstName,
                      userMobile: 'userMobile',
                      pin: 'pin',
                      report: 'report',
                    ),
                  ),
                );
              },
              child: Image.asset(
                "assets/images/report-card.png",
                height: 28,
                width: 28,
              ),
            ),
            label: "",
          ),
          // Community -> MyCommunityPage
          BottomNavigationBarItem(
            icon: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => MyCommunityPage(firstName: firstName, pin: pin, report: report, userMobile: userMobile,)),
                );
              },
              child: Image.asset("assets/images/community.png", height: 34, width: 34),
            ),
            label: "",
          ),
          BottomNavigationBarItem(
            icon: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfilePage(
                      firstName: firstName,
                      pin: 'pin',
                      userMobile: 'userMobile',
                      report: 'report',
                    ),
                  ),
                );
              },
              child: Image.asset("assets/images/user-profile.png", height: 28, width: 28),
            ),
            label: "",
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _Header(firstName: firstName), // Blue banner (now shows dynamic firstName)
              const _StatsCard(),   // Overlaps on the blue fully
              const SizedBox(height: 0),
              const _BelowFeedSection(), // ← everything from "All Community" upward together
            ],
          ),
        ),
      ),
    );
  }
}

// ===== Header now receives firstName directly (no SharedPreferences) =====
class _Header extends StatelessWidget {
  const _Header({required this.firstName});

  final String firstName;

  @override
  Widget build(BuildContext context) {
    // Make the blue tall enough so the stats card sits entirely on it
    return SizedBox(
      height: 160,
      width: double.infinity,
      child: Stack(
        children: [
          // Blue background with subtle shadow at bottom edge
          Container(
            height: 220,
            width: double.infinity,
            decoration: const BoxDecoration(
              color: kBlue,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
              boxShadow: [
                // banner shadow (matches spec)
                BoxShadow(
                  color: Color(0x26000000), // ~15% black
                  offset: Offset(0, 2),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          // Greeting (first name passed in)
          Positioned(
            left: 20,
            top: 20,
            child: Row(
              children: [
                Text(
                  'Hello, ${firstName.isNotEmpty ? firstName : 'there'} ',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text('👋', style: TextStyle(fontSize: 24)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
// ===== END header change =====

class _StatsCard extends StatelessWidget {
  const _StatsCard();

  @override
  Widget build(BuildContext context) {
    // Pull the card upward so it overlaps the blue banner,
    // but keep it fully on the blue (header height is 220)
    return Transform.translate(
      offset: const Offset(0, -90), // overlap for full blue coverage
      child: Container(
        margin: _screenHPad,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 8),
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: const [
            _Stat(number: '44', label: 'Reports'),
            _DividerLine(),
            _Stat(number: '76', label: 'Ranking'),
            _DividerLine(),
            _BadgeStat(),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String number;
  final String label;
  const _Stat({required this.number, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          number,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kNavy),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: kGrey, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _BadgeStat extends StatelessWidget {
  const _BadgeStat();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Icon(Icons.emoji_events_rounded, color: Color(0xFFE7A93C)),
        SizedBox(width: 8),
        Text(
          'Badge',
          style: TextStyle(fontSize: 12, color: kGrey, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _DividerLine extends StatelessWidget {
  const _DividerLine();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      width: 1,
      color: const Color(0xFFE7ECF3),
      margin: const EdgeInsets.symmetric(horizontal: 6),
    );
  }
}

/// Wraps everything BELOW the stats card so we can move it up together.
class _BelowFeedSection extends StatelessWidget {
  const _BelowFeedSection();

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -60), // <<< move whole block up
      child: Column(
        children: const [
          _AllCommunity(),
          SizedBox(height: 12),
          _TabsRow(),
          SizedBox(height: 8),
          _ComposerCard(),
          SizedBox(height: 12),
          _PostCard(),
          SizedBox(height: 28),
        ],
      ),
    );
  }
}

class _AllCommunity extends StatelessWidget {
  const _AllCommunity();

  // ---- fetch community names from backend ----
  Future<List<String>> _fetchCommunityNames() async {
    // If you're testing on Android emulator, 10.0.2.2 points to your host machine.
    const String baseUrl = 'http://192.168.137.222:5000';
    final resp = await http.get(Uri.parse('$baseUrl/getCommunities'));
    if (resp.statusCode == 200) {
      final List data = json.decode(resp.body) as List;
      // expecting each item like { "name": "Water Guardians", ... }
      return data
          .map((e) => (e as Map<String, dynamic>)['name']?.toString() ?? '')
          .where((s) => s.isNotEmpty)
          .toList();
    } else {
      throw Exception('Failed to load communities: ${resp.statusCode}');
    }
  }

  String _nameWithLineBreak(String name) {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      final last = parts.removeLast();
      return '${parts.join(' ')}\n$last';
    }
    return name;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: _screenHPad,
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                'All Community',
                style: TextStyle(color: kNavy, fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Text(
                'View all',
                style: TextStyle(
                  color: kBlue.withOpacity(0.95),
                  fontSize: 13,
                  fontWeight: FontWeight.w700),
              ),
              const Icon(Icons.chevron_right, color: kBlue, size: 20),
            ],
          ),
          const SizedBox(height: 6),

          // ===== Dynamic list of community chips =====
          SizedBox(
            height: 88,
            child: FutureBuilder<List<String>>(
              future: _fetchCommunityNames(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2)));
                }
                if (snapshot.hasError) {
                  return const SizedBox.shrink();
                }
                final names = snapshot.data ?? const <String>[];
                if (names.isEmpty) {
                  return const Center(
                    child: Text(
                      'No communities yet',
                      style: TextStyle(color: kGrey, fontWeight: FontWeight.w600),
                    ),
                  );
                }
                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: names.length,
                  itemBuilder: (context, index) {
                    return _CommunityChip(title: _nameWithLineBreak(names[index]));
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CommunityChip extends StatelessWidget {
  final String title;
  const _CommunityChip({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 18),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 26,
            backgroundImage: AssetImage('assets/images/sanitaion watchers.png'),
            backgroundColor: Color(0xFFDDE8FF),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: kGrey,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabsRow extends StatelessWidget {
  const _TabsRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: _screenHPad,
      child: Row(
        children: [
          // Active tab (no navigation)
          const _TabItem(title: 'My feed', active: true),

          // Navigate to MyCommunityPage
          _TabItem(
            title: 'My community',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => MyCommunityPage(firstName: 'firstName',pin: 'pin',userMobile: 'userMobile',report: 'report',)),
              );
            },
          ),
          // Navigate to LeaderboardPage
          _TabItem(
            title: 'Top contributors',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) =>LeaderboardPage(firstName: 'firstName',
                      pin: 'pin',
                      userMobile: 'userMobile',
                      report: 'report',)),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final String title;
  final bool active;
  final VoidCallback? onTap;
  const _TabItem({required this.title, this.active = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 18),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: active ? kBlue : kGrey,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              height: 3,
              width: active ? 48 : 0,
              decoration: BoxDecoration(
                color: kBlue,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComposerCard extends StatelessWidget {
  const _ComposerCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: _screenHPad,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(18)),
          boxShadow: [
            // specified shadow
            BoxShadow(
              color: Color(0x26000000), // ~15% black
              offset: Offset(-1, 2),
              blurRadius: 4,
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const CircleAvatar(radius: 18, backgroundColor: Color(0xFFDDE8FF)),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Write your post here',
                style: TextStyle(color: kGrey, fontWeight: FontWeight.w600),
              ),
            ),
            // --- Publish Post button with shadow x=0, y=4, blur=4 ---
            Container(
              decoration: const BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Color(0x26000000), // ~15% black
                    offset: Offset(0, 4),
                    blurRadius: 4,
                  ),
                ],
                borderRadius: BorderRadius.all(Radius.circular(22)),
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kBlue,
                  foregroundColor: Colors.white,
                  elevation: 0, // keep button elevation 0; shadow comes from container
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                onPressed: () {},
                child: const Text('Publish Post', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  const _PostCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: _screenHPad,
      child: Container(
        constraints: const BoxConstraints(minHeight: 120), // taller like screenshot
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(18)),
          boxShadow: [
            // specified shadow
            BoxShadow(
              color: Color(0x26000000), // ~15% black
              offset: Offset(-1, 2),
              blurRadius: 4,
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // header row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(text: 'Posted in ', style: TextStyle(color: kGrey, fontSize: 12)),
                      TextSpan(
                        text: 'Road Protectors',
                        style: TextStyle(color: kBlue, fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                Text(
                  'View community',
                  style: TextStyle(color: kGrey.withOpacity(0.9), fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // user row
            const Row(
              children: [
                CircleAvatar(radius: 16, backgroundColor: Color(0xFFDDE8FF)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Arun Prakash\nChennai, India',
                    style: TextStyle(
                      color: kNavy,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

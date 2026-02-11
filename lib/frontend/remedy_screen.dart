import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'feed.dart';
import 'home.dart';
import 'myreport.dart';
import 'profile.dart';
import 'progress.dart'; // <-- added import

/* ===================== THEME ===================== */
const Color kBlue = Color(0xFF1D79FA);
const Color kText = Color(0xFF0A1F44);
const Color kGreyText = Color(0xFF676A6B);
const Color kFieldBorder = Color(0xFFD5DEEA);
const Color kCardBlue = Color(0xFFE8F1FF);
const Color kTipCard = Color(0xFFF3F5F8);

/* ===================== CONFIG ===================== */
const String kGeminiApiKey =
    "AIzaSyBIHPAdMyJ-M2eDcxLD3y49YmiBSc0D2V0"; // <- replace

/* =================================================
   RemedyScreen
================================================= */
class RemedyScreen extends StatefulWidget {
  final String pin;
  final String firstName;
  final String report;
  final String userMobile;
  final File imageFile; // <-- photo from ResultScreen
  final String initialDept; // <-- category from ResultScreen

  const RemedyScreen({
    super.key,
    required this.firstName,
    required this.report,
    required this.userMobile,
    required this.imageFile,
    required this.initialDept,
    required this.pin,
  });

  @override
  State<RemedyScreen> createState() => _RemedyScreenState();
}

class _RemedyScreenState extends State<RemedyScreen> {
  late String _selectedDept;

  String _remedy = "Loading remedy…";
  String _tip = "Loading tip…";
  bool _showRatings = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedDept = widget.initialDept;
    _fetchRemedyFor(_selectedDept);
  }

  Future<void> _fetchRemedyFor(String dept) async {
    setState(() {
      _isLoading = true;
      _remedy = "Loading remedy…";
      _tip = "Loading tip…";
    });

    final fromGemini = await _geminiRemedy(dept);
    final result = fromGemini ?? _fallbackRemedy(dept);

    if (!mounted) return;
    setState(() {
      _remedy = result["remedy"]!;
      _tip = result["tip"]!;
      _isLoading = false;
    });
  }

  Future<Map<String, String>?> _geminiRemedy(String dept) async {
    if (kGeminiApiKey.isEmpty ||
        kGeminiApiKey == "AIzaSyBIHPAdMyJ-M2eDcxLD3y49YmiBSc0D2V0") {
      return null;
    }

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/'
      'gemini-1.5-flash:generateContent?key=$kGeminiApiKey',
    );

    final prompt = """
You are a civic first-aid advisor for water & sanitation (SDG-6).

Return STRICT JSON with two string fields ONLY:
{"remedy":"...", "tip":"..."}

Constraints:
- Each value <= 160 characters.
- Safe, household actions only. No chemicals, no risky work.
- Tailor to this department exactly: $dept

Examples of common issues by department:
- Water Supply & Distribution: pipe/tap leaks, low pressure, no water.
- Sewerage & Stormwater Drainage: blocked drain, manhole overflow, waterlogging.
- Water Quality & Public Health: muddy/brown water, bad smell, chlorine taste.
- Environmental / Pollution Control: industrial discharge, river/pond pollution.

JSON only. No extra text.
""";

    try {
      final resp = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "contents": [
            {
              "parts": [
                {"text": prompt}
              ]
            }
          ]
        }),
      );

      if (resp.statusCode != 200) return null;

      final data = jsonDecode(resp.body);
      final text =
          (data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '')
              .toString()
              .trim();
      if (text.isEmpty) return null;

      Map<String, dynamic> obj;
      try {
        obj = jsonDecode(text);
      } catch (_) {
        final start = text.indexOf('{');
        final end = text.lastIndexOf('}');
        if (start >= 0 && end > start) {
          obj = jsonDecode(text.substring(start, end + 1));
        } else {
          return null;
        }
      }

      final remedy = (obj['remedy'] ?? '').toString().trim();
      final tip = (obj['tip'] ?? '').toString().trim();
      if (remedy.isEmpty || tip.isEmpty) return null;

      return {"remedy": remedy, "tip": tip};
    } catch (_) {
      return null;
    }
  }

  Map<String, String> _fallbackRemedy(String dept) {
    switch (dept) {
      case "Water Supply & Distribution":
        return {
          "remedy":
              "Place a bucket under the leak, wrap the joint with cloth or tape to slow dripping, and inform neighbors to avoid wastage.",
          "tip":
              "Close taps fully and report visible leaks early to prevent pressure drops.",
        };
      case "Sewerage & Stormwater Drainage":
        return {
          "remedy":
              "Keep people away, move light debris/leaves from the drain mouth with a stick, and create a small path for water to flow safely.",
          "tip":
              "Use drain covers and avoid dumping waste near inlets to prevent clogs.",
        };
      case "Water Quality & Public Health":
        return {
          "remedy":
              "Boil water before drinking. Use a clean cloth to strain visible particles until help arrives.",
          "tip":
              "Store water in covered, clean containers; rinse them weekly to prevent odors.",
        };
      case "Environmental / Pollution Control":
        return {
          "remedy":
              "Keep distance from the polluted spot. Put a simple caution note/marker so others avoid contact and take photos as evidence.",
          "tip":
              "Do not pour oils or chemicals into drains; use collection points when possible.",
        };
      default:
        return {
          "remedy":
              "Keep the area clear, reduce further damage, and record details for authorities.",
          "tip":
              "Report early and avoid actions that could block drains or waste water.",
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: CircleAvatar(
            backgroundImage:
                const AssetImage("assets/images/profile-image-user.png"),
            backgroundColor: kBlue,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          // Show the SAME captured photo here
          ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(widget.imageFile, fit: BoxFit.cover),
                  Container(color: Colors.black.withOpacity(0.06)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Read-only category from previous page (NO DROPDOWN)
          Text(
            "Location :",
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: kText,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kFieldBorder),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A000000),
                  blurRadius: 10,
                  offset: Offset(0, 6),
                )
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Text(
              _selectedDept,
              style: GoogleFonts.poppins(
                color: kGreyText,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),

          const SizedBox(height: 22),

          Text(
            "Quick Remedy :",
            style: GoogleFonts.poppins(
              color: kText,
              fontWeight: FontWeight.w500,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 10),

          Container(
            decoration: BoxDecoration(
              color: kCardBlue,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFC9D7F0)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 10,
                  offset: Offset(0, 6),
                )
              ],
            ),
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_isLoading) ...[
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    _remedy,
                    style: GoogleFonts.poppins(
                      color: kGreyText,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Container(
            decoration: BoxDecoration(
              color: kTipCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kFieldBorder),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 10,
                  offset: Offset(0, 6),
                )
              ],
            ),
            padding: const EdgeInsets.all(12),
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.poppins(fontSize: 14, height: 1.35),
                children: [
                  TextSpan(
                    text: "Tip: ",
                    style: GoogleFonts.poppins(
                      color: kBlue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextSpan(
                    text: _tip,
                    style: GoogleFonts.poppins(
                      color: kText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Rating tray – hides itself on ANY choice or X
          if (_showRatings) ...[
            Center(
              child: _RateTray(
                onPick: (choice) {
                  // Optional toast/snackbar
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(choice)));
                  // Hide tray after any choice
                  setState(() => _showRatings = false);
                },
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => setState(() => _showRatings = false),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2B2B2B),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white),
                ),
              ),
            ),
          ],

          const SizedBox(height: 28),

          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 200, maxWidth: 320),
              child: ElevatedButton(
                onPressed: () {
                  // >>>>> ONLY CHANGE: navigate to progress screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProgressTrackingScreen(
                        pin: widget.pin, // supply your user's PIN if available
                        userMobile: widget
                            .userMobile, // supply the user's mobile if available
                        imageFile: widget.imageFile,
                        firstName: widget.firstName,
                        report: widget.firstName,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  elevation: 8,
                  backgroundColor: kBlue,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  shadowColor: kBlue.withOpacity(.35),
                ),
                child: Text(
                  "Track Progress",
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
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

/* =================== Inline Rating Tray =================== */

class _RateTray extends StatelessWidget {
  final void Function(String) onPick;
  const _RateTray({required this.onPick});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF2B2B2B),
      borderRadius: BorderRadius.circular(22),
      elevation: 16,
      shadowColor: Colors.black54,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF2B2B2B),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _RateItem(
              icon: Icons.thumb_down_alt_outlined,
              label: "Not for me",
              value: "Not for me",
              onPick: onPick,
            ),
            const SizedBox(width: 18),
            _RateItem(
              icon: Icons.thumb_up_alt_outlined,
              label: "I like this",
              value: "I like this",
              onPick: onPick,
            ),
            const SizedBox(width: 18),
            _RateItem(
              icon: Icons.favorite_border,
              label: "Love this",
              value: "Love this",
              onPick: onPick,
            ),
          ],
        ),
      ),
    );
  }
}

class _RateItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final void Function(String) onPick;

  const _RateItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    void _tap() {
      onPick(value); // tell parent -> parent hides tray
    }

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: _tap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 26),
            const SizedBox(height: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

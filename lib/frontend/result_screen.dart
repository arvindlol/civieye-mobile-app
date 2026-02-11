import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'feed.dart';
import 'home.dart';
import 'myreport.dart';
import 'profile.dart';
import 'report_ackpage.dart';

const String kApiBase = "http://192.168.137.1:5000";

class ResultScreen extends StatefulWidget {
  final String report;
  final String firstName;
  final String userMobile;
  final String pin;
  final File imageFile;
  final String address;

  const ResultScreen({
    super.key,
    required this.firstName,
    required this.report,
    required this.userMobile,
    required this.pin,
    required this.imageFile,
    required this.address,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  static const Color kBlue = Color(0xFF1D79FA);
  static const Color kPillBg = Color(0xFFE5F0FF);

  // ===== HEADING TEXT =====
  TextStyle get _h20 => GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF0A1F44),
      );

  // ===== STATE: Vision/Gemini results =====
  String predictedCategory = "Classifying...";
  String department = "Assigning department...";
  bool _autoRecommended = true;

  // ===== STATE: UI Fields =====
  late String _dateStr;
  late String _timeStr;
  final TextEditingController _descCtrl = TextEditingController();
  late String _location; // 👈 will be set from widget.address
  int _priority = 3;

  // Allowed departments (UPDATED to 4 buckets)
  final List<String> _deptOptions = const [
    "Water Supply & Distribution",
    "Sewerage & Stormwater Drainage",
    "Water Quality & Public Health",
    "Environmental / Pollution Control",
  ];

  @override
  void initState() {
    super.initState();

    // Date & time auto-fill
    final now = DateTime.now();
    _dateStr = _fmtDate(now);
    _timeStr = _fmtTime(now);

    // Location passed from CameraScreen
    _location = widget.address;

    // Run classification
    _classifyImage(widget.imageFile);
  }

  // ===== UTIL: date/time formatters =====
  String _two(int n) => n.toString().padLeft(2, '0');
  String _fmtDate(DateTime dt) =>
      "${_two(dt.day)}/${_two(dt.month)}/${dt.year}";
  String _fmtTime(DateTime dt) {
    int hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final ampm = dt.hour >= 12 ? "PM" : "AM";
    return "${_two(hour)}:${_two(dt.minute)} $ampm";
  }

  // ===== CLASSIFICATION PIPELINE =====
  Future<void> _classifyImage(File imageFile) async {
    final label = await getPredictedLabel(imageFile);
    final gem = await getDepartmentFromGemini(label);
    final routed = _coerceDepartment(label, gem);

    setState(() {
      predictedCategory = label;
      department = routed; // 👈 always one of the 4 buckets
      _autoRecommended = true;
    });
  }

  // ===== Google Vision =====
  Future<String> getPredictedLabel(File imageFile) async {
    final base64Image = base64Encode(imageFile.readAsBytesSync());

    final url =
        'https://vision.googleapis.com/v1/images:annotate?key=AIzaSyCfIcn2nWE3J850TMT-wVq9P9VA9ra71ME';

    final payload = {
      "requests": [
        {
          "image": {"content": base64Image},
          "features": [
            {"type": "LABEL_DETECTION", "maxResults": 10},
          ],
        },
      ],
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(payload),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return result['responses'][0]['labelAnnotations'][0]['description'];
      } else {
        return 'Error: ${response.statusCode}';
      }
    } catch (e) {
      return 'Error: $e';
    }
  }

  // ===== Gemini =====
  Future<String> getDepartmentFromGemini(String label) async {
    final url =
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=AIzaSyBIHPAdMyJ-M2eDcxLD3y49YmiBSc0D2V0';

    // UPDATED prompt: label first, “think silently”, exact outputs only
    final prompt = """
Text: '$label'

Silently decide the best department using the rules below. Do NOT show your reasoning.
Reply with EXACTLY one department name from the list—no quotes, no extra words, no punctuation, no newline.

Allowed outputs:
Water Supply & Distribution
Sewerage & Stormwater Drainage
Water Quality & Public Health
Environmental / Pollution Control

Rules (for internal thinking only; do not output these):
- Water Supply & Distribution if text contains: leak, burst, pipe, valve, tap, joint, oht, "no water", "low pressure".
- Sewerage & Stormwater Drainage if text contains: sewage, manhole, drain, stormwater, waterlogging, gutter, overflow.
- Water Quality & Public Health if text contains: muddy, brown, dirty, smell, odor, odour, chlorine, contaminated, contamination, illness, sick.
- Environmental / Pollution Control if text contains: factory, industrial, chemical, effluent, river, lake, pond, pollution, discharge.
- Priority if multiple match: Environmental > Water Quality & Public Health > Sewerage & Stormwater Drainage > Water Supply & Distribution.

Answer:
""";

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          "contents": [
            {
              "parts": [
                {"text": prompt},
              ],
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        return (result['candidates'][0]['content']['parts'][0]['text'] ?? '')
            .toString()
            .trim();
      } else {
        return 'Error: ${response.statusCode}';
      }
    } catch (e) {
      return 'Error: $e';
    }
  }

  // ===== ROBUST DEPARTMENT COERCION (exact match -> keyword rules -> default) =====
  String _coerceDepartment(String label, String modelText) {
    // 1) Try exact match against allowed outputs (case/trim tolerant)
    final normalized = (modelText.isEmpty ? '' : modelText).trim();
    for (final d in _deptOptions) {
      if (d.toLowerCase() == normalized.toLowerCase()) return d;
    }

    // 2) Build a combined text to search keywords (model text + label)
    final hay = ('$normalized ${label ?? ''}').toLowerCase();

    bool containsAny(List<String> kws) =>
        kws.any((k) => hay.contains(k.toLowerCase()));

    // Priority: Environmental > Water Quality & Public Health > Sewerage & Stormwater > Water Supply
    if (containsAny([
      'factory',
      'industrial',
      'chemical',
      'effluent',
      'river',
      'lake',
      'pond',
      'pollution',
      'discharge',
    ])) {
      return "Environmental / Pollution Control";
    }

    if (containsAny([
      'muddy',
      'brown',
      'dirty',
      'smell',
      'odor',
      'odour',
      'chlorine',
      'contaminated',
      'contamination',
      'illness',
      'sick',
    ])) {
      return "Water Quality & Public Health";
    }

    if (containsAny([
      'sewage',
      'manhole',
      'drain',
      'stormwater',
      'waterlogging',
      'gutter',
      'overflow',
    ])) {
      return "Sewerage & Stormwater Drainage";
    }

    if (containsAny([
      'leak',
      'burst',
      'pipe',
      'valve',
      'tap',
      'joint',
      'oht',
      'no water',
      'low pressure',
    ])) {
      return "Water Supply & Distribution";
    }

    // 3) Fallback default (so you always get one of the 4)
    return "Water Supply & Distribution";
  }

  // ===== UI BUILD =====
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
            backgroundImage: const AssetImage(
              "assets/images/profile-image-user.png",
            ),
            backgroundColor: kBlue,
          ),
        ),
      ),

      // ===== BODY =====
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), // 👈 top gap removed
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== IMAGE BANNER =====
            ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              child: SizedBox(
                width: MediaQuery.of(context).size.width,
                height: 182,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.file(widget.imageFile, fit: BoxFit.cover),
                    ),
                    Positioned.fill(
                      child: Container(color: Colors.black.withOpacity(0.08)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // ===== DATE & TIME =====
            Text("Date&Time :", style: _h20),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: kPillBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "$_dateStr  (Auto -filled)",
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: const Color(0xFF0A1F44),
                    ),
                  ),
                  Text(
                    _timeStr,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: const Color(0xFF0A1F44),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ===== DESCRIPTION =====
            Text("Description :", style: _h20),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: kPillBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _descCtrl,
                minLines: 3,
                maxLines: null,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF0A1F44),
                ),
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  hintText: "Write a short description...",
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ===== LOCATION =====
            Text("Location :", style: _h20),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: kPillBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: const Color(0xFF0A1F44),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ===== CATEGORY =====
            Text("Category :", style: _h20),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                final picked = await showModalBottomSheet<String>(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  builder: (_) {
                    return SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: _deptOptions
                            .map(
                              (opt) => ListTile(
                                title: Text(
                                  opt,
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    color: const Color(0xFF0A1F44),
                                  ),
                                ),
                                onTap: () => Navigator.pop(context, opt),
                              ),
                            )
                            .toList(),
                      ),
                    );
                  },
                );

                if (picked != null && picked.isNotEmpty) {
                  setState(() {
                    department = picked;
                    _autoRecommended = false;
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: kPillBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _autoRecommended
                            ? "${_displayDepartment()}  (Auto-Recommended)"
                            : _displayDepartment(),
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: const Color(0xFF0A1F44),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ===== PRIORITY =====
            Row(
              children: [
                Text("Priority :  ", style: _h20),
                Text(
                  "$_priority/5  ",
                  style: GoogleFonts.poppins(
                      fontSize: 16, fontWeight: FontWeight.w600),
                ),
                ...List.generate(
                  5,
                  (i) => GestureDetector(
                    onTap: () => setState(() => _priority = i + 1),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Icon(
                        i < _priority ? Icons.star : Icons.star_border,
                        color: kBlue,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ===== SUBMIT BUTTON =====
            Center(
              child: GestureDetector(
                onTap: _onSubmit,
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
                    "Submit",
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

      // ===== BOTTOM NAV =====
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

  // ===== HELPERS =====
  String _displayDepartment() {
    return department.isEmpty ? predictedCategory : department;
  }

  // ===== API SUBMIT (success -> redirect to ThankYouScreen) =====
  Future<void> _onSubmit() async {
    final payload = {
      "date": _dateStr,
      "time": _timeStr,
      "description": _descCtrl.text.trim(),
      "address": _location, // key expected by backend
      "category": _displayDepartment(),
      "priority": _priority,
      // Optional placeholders (wire later if available)
      "mobile": "",
      "imageUrl": "",
      // "lat": ,
      // "lng": ,
    };

    try {
      final uri = Uri.parse("$kApiBase/createReport");
      final resp = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: json.encode(payload),
      );

      if (!mounted) return;

      if (resp.statusCode == 201) {
        // Navigate to acknowledgment page on success
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => ReportDescrptionFeedbackScreen(
                    imageFile: widget.imageFile,
                    address: widget.address,
                    pin: widget.pin,
                    userMobile: widget.userMobile,
                    firstName: widget.firstName,
                    report: widget.report,
                  )),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Submit failed (${resp.statusCode})")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Network error: $e")),
      );
    }
  }
}

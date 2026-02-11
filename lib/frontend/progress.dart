// lib/screens/progress_tracking_screen.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

const Color kBlue = Color(0xFF1D79FA);
const Color kText = Color(0xFF0A1F44);
const Color kGreyText = Color(0xFF676A6B);
const Color kFieldBorder = Color(0xFFD5DEEA);

// >>> Base URL <<<
const String kApiBase = "http://192.168.137.1:5000";

// You can pass either pin+mobile OR just mobile (use "" if unknown).
class ProgressTrackingScreen extends StatefulWidget {
  final String pin;
  final String userMobile;
  final File imageFile;

  const ProgressTrackingScreen({
    super.key,
    required this.pin,
    required this.userMobile,
    required this.imageFile, required String firstName, required report,
  });

  @override
  State<ProgressTrackingScreen> createState() => _ProgressTrackingScreenState();
}

class _ProgressTrackingScreenState extends State<ProgressTrackingScreen> {
  // identity that we can hydrate from route arguments
  String _pin = "";
  String _mobile = "";

  bool _hydrated = false; // ensure we only hydrate once

  // backend data
  String? reportId;
  String? imageUrl;
  String status = "submitted";
  String statusColor = "#1D79FA";
  String description = "";
  String address = "";
  int priority = 3;
  int createdAtMs = 0;

  bool loading = true;
  String? error;

  // demo timeline
  final List<String> steps = const [
    "Submitted",
    "Assigned to department",
    "Work in progress",
    "Resolved"
  ];
  int statusIndex = 0;

  @override
  void initState() {
    super.initState();
    // seed from constructor; we'll finish hydration in didChangeDependencies
    _pin = widget.pin.trim();
    _mobile = widget.userMobile.trim();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hydrated) return;
    _hydrated = true;

    // Try to get args passed via Navigator (optional, supports alternate usage)
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      final argPin = (args['pin'] ?? "").toString().trim();
      final argMobile =
          (args['userMobile'] ?? args['mobile'] ?? "").toString().trim();
      if (_pin.isEmpty && argPin.isNotEmpty) _pin = argPin;
      if (_mobile.isEmpty && argMobile.isNotEmpty) _mobile = argMobile;
    }

    // After hydration, fetch data
    _fetchReport();
  }

  // Resolve mobile from PIN (if mobile not provided)
  Future<String?> _resolveMobileFromPin(String pin) async {
    try {
      final uri = Uri.parse("$kApiBase/getUserMobileByPin");
      final resp = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: json.encode({"pin": pin}),
      );
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body);
        final mob = (data["mobile"] ?? "").toString().trim();
        if (mob.isNotEmpty) return mob;
      }
    } catch (_) {}
    return null;
  }

  Future<void> _fetchReport() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      String pin = _pin;
      String mobile = _mobile;

      // If mobile missing but pin present, try to fetch mobile from backend
      if (mobile.isEmpty && pin.isNotEmpty) {
        final resolved = await _resolveMobileFromPin(pin);
        if (resolved != null && resolved.isNotEmpty) {
          mobile = resolved;
          _mobile = mobile; // keep for UI display
        }
      }

      // Build request body:
      final body = <String, dynamic>{};
      if (pin.isNotEmpty && mobile.isNotEmpty) {
        body["pin"] = pin;
        body["userMobile"] = mobile;
      } else if (mobile.isNotEmpty) {
        body["userMobile"] = mobile;
      } else if (pin.isNotEmpty) {
        body["pin"] = pin; // server can derive mobile
      } else {
        throw "No identifier provided (need pin and/or userMobile)";
      }

      final uri = Uri.parse("$kApiBase/reports/lookup");
      final resp = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: json.encode(body),
      );

      if (resp.statusCode != 200) {
        throw "Server ${resp.statusCode}";
      }

      final data = json.decode(resp.body);

      // If API can return a list, handle that. Here we pick first item.
      final report =
          (data is Map && data["items"] is List && data["items"].isNotEmpty)
              ? data["items"][0]
              : data;

      setState(() {
        reportId = _str(report["_id"]);
        imageUrl = _str(report["imageUrl"]);
        status = _str(report["status"]) ?? "submitted";
        statusColor = _str(report["statusColor"]) ?? "#1D79FA";
        description = _str(report["description"]) ?? "";
        address = _str(report["location"]?["address"]) ?? "";
        priority = (report["priority"] ?? 3) is int
            ? report["priority"]
            : int.tryParse("${report["priority"]}") ?? 3;
        createdAtMs = int.tryParse("${report["createdAt"]}") ?? 0;

        statusIndex = _statusToIndex(status);
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  String? _str(dynamic v) => v == null ? null : "$v";

  int _statusToIndex(String s) {
    final x = s.toLowerCase();
    if (x.contains("resolve")) return 3;
    if (x.contains("progress")) return 2;
    if (x.contains("assign")) return 1;
    return 0; // submitted / default
  }

  Color _hexToColor(String hex) {
    var h = hex.replaceAll("#", "");
    if (h.length == 6) h = "FF$h"; // add alpha
    final v = int.tryParse(h, radix: 16) ?? 0xFF1D79FA;
    return Color(v);
  }

  @override
  Widget build(BuildContext context) {
    final progress = (statusIndex + 1) / steps.length;
    final hasNetworkImage = (imageUrl ?? "").isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: kBlue,
        elevation: 0,
        title: Text("CivEye",
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w800, fontSize: 27, color: Colors.white)),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Image.asset("assets/images/notification.png",
                height: 36, width: 36, color: Colors.white),
          ),
        ],
        leading: const Padding(
          padding: EdgeInsets.only(left: 12),
          child: CircleAvatar(
            backgroundImage: AssetImage("assets/images/profile-image-user.png"),
            backgroundColor: kBlue,
          ),
        ),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text("Failed to load: $error"))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                  children: [
                    // show image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Prefer local file; switch to network if you want backend preview
                            Image.file(widget.imageFile, fit: BoxFit.cover),
                            if (hasNetworkImage)
                              Positioned.fill(
                                child: Opacity(
                                  opacity: 0.0, // set >0 if you want to overlay/compare
                                  child: Image.network(imageUrl!, fit: BoxFit.cover),
                                ),
                              ),
                            Container(color: Colors.black.withOpacity(0.06)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // header card (no category)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: kFieldBorder),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1A000000),
                            blurRadius: 10,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_pin.trim().isNotEmpty)
                                  _labelValue("PIN", _pin),
                                if (_mobile.trim().isNotEmpty) ...[
                                  if (_pin.trim().isNotEmpty)
                                    const SizedBox(height: 6),
                                  _labelValue("Mobile", _mobile),
                                ],
                                if (address.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  _labelValue("Address", address),
                                ],
                                if (description.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  _labelValue("Description", description),
                                ],
                              ],
                            ),
                          ),
                          _statusChip(steps[statusIndex],
                              _hexToColor(statusColor)),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    Text("Overall Progress",
                        style: GoogleFonts.poppins(
                            color: kText,
                            fontWeight: FontWeight.w600,
                            fontSize: 16)),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress.clamp(0, 1),
                        minHeight: 10,
                        backgroundColor: const Color(0xFFE9EFF7),
                        valueColor: const AlwaysStoppedAnimation<Color>(kBlue),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text("${(progress * 100).round()}%",
                          style: GoogleFonts.poppins(
                              color: kGreyText,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600)),
                    ),

                    const SizedBox(height: 18),

                    Text("Status Timeline",
                        style: GoogleFonts.poppins(
                            color: kText,
                            fontWeight: FontWeight.w600,
                            fontSize: 16)),
                    const SizedBox(height: 8),
                    ...List.generate(steps.length, (i) {
                      final done = i <= statusIndex;
                      return _timelineTile(
                        title: steps[i],
                        isDone: done,
                        isLast: i == steps.length - 1,
                      );
                    }),

                    const SizedBox(height: 18),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _fetchReport,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: kBlue),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            child: Text("Refresh",
                                style: GoogleFonts.poppins(
                                    color: kBlue,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              elevation: 6,
                              backgroundColor: kBlue,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                              shadowColor: kBlue.withOpacity(.35),
                            ),
                            child: Text("OK",
                                style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
    );
  }

  Widget _statusChip(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F1FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kFieldBorder),
      ),
      child: Text(status,
          style: GoogleFonts.poppins(
              color: color, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }

  Widget _labelValue(String label, String value) {
    return RichText(
      text: TextSpan(
        style: GoogleFonts.poppins(fontSize: 14, height: 1.35),
        children: [
          TextSpan(
            text: "$label: ",
            style: GoogleFonts.poppins(
                color: kGreyText, fontWeight: FontWeight.w600),
          ),
          TextSpan(
            text: value,
            style: GoogleFonts.poppins(
                color: kText, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _timelineTile(
      {required String title, required bool isDone, required bool isLast}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: isDone ? kBlue : Colors.white,
                border: Border.all(
                    color: isDone ? kBlue : kFieldBorder, width: 2),
                shape: BoxShape.circle,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 44,
                margin: const EdgeInsets.symmetric(vertical: 4),
                color: isDone ? kBlue : kFieldBorder,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: kFieldBorder),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(title,
                style: GoogleFonts.poppins(
                    color: kText,
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5)),
          ),
        ),
      ],
    );
  }
}

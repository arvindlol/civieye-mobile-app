import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'map_picker.dart';
import 'home.dart'; // ✅ Import HomeScreen

class SearchLocationPage extends StatefulWidget {
  final String pin;
  final String userMobile; // Add the pin as a required parameter
  final dynamic report;
  final String firstName;

  const SearchLocationPage(
      {super.key,
      required this.firstName,
      required this.pin,
      required this.userMobile,
      required this.report}); // Pass pin dynamically

  @override
  State<SearchLocationPage> createState() => _SearchLocationPageState();
}

class _SearchLocationPageState extends State<SearchLocationPage> {
  static const Color primaryBlue = Color(0xFF1D79FA);
  static const Color headingDark = Color(0xFF0A1F44);
  static const Color inputBg = Color(0xFFE5F0FF);

  final TextEditingController _searchCtrl = TextEditingController();

  double? _pickedLat;
  double? _pickedLng;
  String? _pickedAddress;

  bool _saving = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openMapPicker() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const MapPickerPage()),
    );

    if (!mounted) return;
    if (result != null) {
      setState(() {
        _pickedAddress = result['address'] as String?;
        _pickedLat = (result['lat'] as num?)?.toDouble();
        _pickedLng = (result['lng'] as num?)?.toDouble();
        _searchCtrl.text = _pickedAddress ?? '';
      });
    }
  }

  Future<void> _confirmAndSaveLocation() async {
    if (_pickedLat == null || _pickedLng == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please pick a location first')),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    final mobile = user?.phoneNumber;
    if (mobile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No mobile found. Please log in again.')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final resp = await http.post(
        Uri.parse('http://192.168.137.1:5000/updateLocation'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'mobile': mobile,
          'lat': _pickedLat,
          'lng': _pickedLng,
          'address': _pickedAddress ?? _searchCtrl.text,
        }),
      );

      setState(() => _saving = false);

      if (resp.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Location saved')),
        );

        // Pass the pin when navigating to HomeScreen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomeScreen(
              firstName: widget.firstName,
              pin: widget.pin,
              userMobile: widget.userMobile,
              report: widget.report,
            ), // Pass the pin
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Failed: ${resp.body}')),
        );
      }
    } catch (e) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: primaryBlue),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Search Location',
          style: GoogleFonts.poppins(
            color: primaryBlue,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Input Box (tap to open picker)
            TextField(
              controller: _searchCtrl,
              readOnly: true,
              decoration: InputDecoration(
                hintText: 'Search for area, street name...',
                hintStyle: GoogleFonts.poppins(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
                filled: true,
                fillColor: inputBg,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: const Icon(Icons.search, color: Color(0xFF8FA3BF)),
              ),
              onTap: _openMapPicker,
            ),
            const SizedBox(height: 16),

            // Use Current Location → open picker (like Swiggy)
            InkWell(
              onTap: _openMapPicker,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    const Icon(Icons.my_location, color: primaryBlue, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'USE CURRENT LOCATION',
                      style: GoogleFonts.poppins(
                        color: headingDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            // Confirm Location Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromARGB(80, 29, 121, 250),
                      offset: Offset(0, 4),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  onPressed: _saving ? null : _confirmAndSaveLocation,
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Confirm Location',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

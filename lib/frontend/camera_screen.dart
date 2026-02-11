import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'result_screen.dart'; // <-- Next screen where user can add details

class CameraScreen extends StatefulWidget {
  final String report;
  final String firstName;
  final String userMobile;
  final String pin;
  const CameraScreen({super.key, required this.pin, required this.userMobile,required this.firstName,
    required this.report,});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _imageFile;

  double? _lat;
  double? _lng;
  String? _address;

  bool _launchedCameraOnStart = false;

  static const String _googleApiKey = "AIzaSyA6F84WlggUnJ7uji8y3HvpOHsoj3rpjuU";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!_launchedCameraOnStart) {
        _launchedCameraOnStart = true;
        await _openCamera();
      }
    });
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  Future<bool> _ensureLocationReady() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _toast('Please enable Location (GPS) to tag the photo.');
      return false;
    }

    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }

    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      _toast('Location permission denied. Cannot tag the photo.');
      return false;
    }
    return true;
  }

  Future<void> _fetchLocation() async {
    try {
      final ok = await _ensureLocationReady();
      if (!ok) return;

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final url =
          "https://maps.googleapis.com/maps/api/geocode/json?latlng=${pos.latitude},${pos.longitude}&key=$_googleApiKey";

      final response = await http.get(Uri.parse(url));
      String? addr;
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data["status"] == "OK" && data["results"].isNotEmpty) {
          addr = data["results"][0]["formatted_address"];
        }
      }

      if (!mounted) return;
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
        _address = addr ?? "(Address not available)";
      });
    } catch (e) {
      debugPrint("Location error: $e");
    }
  }

  Future<void> _openCamera() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        imageQuality: 85,
      );
      if (photo != null) {
        final file = File(photo.path);
        if (await file.exists()) {
          setState(() {
            _imageFile = file;
            _lat = null;
            _lng = null;
            _address = null;
          });
          _fetchLocation();
        }
      }
    } catch (e) {
      debugPrint("Camera error: $e");
    }
  }

  Future<void> _openGallery() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked != null) {
        final file = File(picked.path);
        if (await file.exists()) {
          setState(() {
            _imageFile = file;
            _lat = null;
            _lng = null;
            _address = null;
          });
          _fetchLocation();
        }
      }
    } catch (e) {
      debugPrint("Gallery error: $e");
    }
  }

  // ===== NEW: Navigate to next screen instead of uploading
  void _goToReportDescription() {
    if (_imageFile == null || _lat == null || _lng == null) {
      _toast("Photo or location not ready yet");
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          firstName: widget.firstName,
          report: widget.report,
          pin: widget.pin,
          userMobile: widget.userMobile,
          imageFile: _imageFile!,
          address: _address ?? "",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1D79FA),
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
            backgroundColor: const Color(0xFF1D79FA),
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: _imageFile != null
                ? Image.file(
                    _imageFile!,
                    key: UniqueKey(),
                    fit: BoxFit.cover,
                  )
                : Container(color: Colors.black12),
          ),
          if (_imageFile != null)
            Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.35)),
            ),
          if (_lat != null && _lng != null)
            Positioned(
              bottom: 120,
              left: 16,
              right: 16,
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white24, width: 1),
                  ),
                  child: Column(
                    children: [
                      Text(
                        "Lat: ${_lat!.toStringAsFixed(6)} | Lng: ${_lng!.toStringAsFixed(6)}",
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      if (_address != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          _address!,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Colors.white70,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          // Cancel button
          Positioned(
            top: 16,
            left: 20,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const CircleAvatar(
                radius: 16,
                backgroundColor: Colors.white,
                child: Icon(Icons.close, color: Colors.black, size: 18),
              ),
            ),
          ),
          // Bottom controls: gallery | capture | tick
          Positioned(
            left: 0,
            right: 0,
            bottom: 28,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Gallery
                GestureDetector(
                  onTap: _openGallery,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 30),
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0x66000000),
                    ),
                    child: Image.asset(
                      "assets/images/gallery.png",
                      height: 40,
                      width: 40,
                      color: Colors.white,
                    ),
                  ),
                ),
                // Capture
                GestureDetector(
                  onTap: _openCamera,
                  child: Container(
                    width: 74,
                    height: 74,
                    margin: const EdgeInsets.symmetric(horizontal: 30),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 5),
                      color: const Color(0xFF6D6D6D),
                    ),
                  ),
                ),
                // Tick mark navigates to next screen instead of uploading
                if (_imageFile != null)
                  GestureDetector(
                    onTap: _goToReportDescription,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 30),
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF1D79FA),
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

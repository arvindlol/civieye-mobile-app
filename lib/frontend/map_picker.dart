import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class MapPickerPage extends StatefulWidget {
  const MapPickerPage({super.key});

  @override
  State<MapPickerPage> createState() => _MapPickerPageState();
}

class _MapPickerPageState extends State<MapPickerPage> {
  static const Color primaryBlue = Color(0xFF1D79FA);
  static const Color headingDark = Color(0xFF0A1F44);

  GoogleMapController? _mapController;
  LatLng? _cameraTarget;
  String _address = '';
  bool _loading = true;
  bool _resolvingAddress = false;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        await Geolocator.openLocationSettings();
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) {
        await Geolocator.openAppSettings();
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation,
      );

      setState(() {
        _cameraTarget = LatLng(pos.latitude, pos.longitude);
        _loading = false;
      });

      _reverseGeocode(_cameraTarget!);
    } catch (e) {
      setState(() {
        _cameraTarget = const LatLng(13.0827, 80.2707); // Chennai fallback
        _loading = false;
      });
      _reverseGeocode(_cameraTarget!);
    }
  }

  /// ✅ Replace platform geocoder with Google Geocoding API
  Future<String> _getAddressFromLatLng(double lat, double lng) async {
    const apiKey = "AIzaSyA6F84WlggUnJ7uji8y3HvpOHsoj3rpjuU"; // 🔑 Replace with your real Google API Key
    final url =
        "https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$apiKey";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == 'OK' && data['results'].isNotEmpty) {
        return data['results'][0]['formatted_address'];
      } else {
        return 'Address not found';
      }
    } else {
      throw Exception('Failed to fetch address: ${response.body}');
    }
  }

  Future<void> _reverseGeocode(LatLng target) async {
    setState(() => _resolvingAddress = true);
    try {
      final addr = await _getAddressFromLatLng(
        target.latitude,
        target.longitude,
      );

      setState(() {
        _address = addr;
      });
    } catch (_) {
      setState(() {
        _address =
            '${target.latitude.toStringAsFixed(6)}, ${target.longitude.toStringAsFixed(6)}';
      });
    } finally {
      setState(() => _resolvingAddress = false);
    }
  }

  Future<void> _goToMyLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation,
      );
      final me = LatLng(pos.latitude, pos.longitude);
      await _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: me, zoom: 17),
        ),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1D79FA);
    const headingDark = Color(0xFF0A1F44);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: primaryBlue),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Pick Location',
          style: GoogleFonts.poppins(
            color: primaryBlue,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
      ),
      body: _loading || _cameraTarget == null
          ? const Center(child: CircularProgressIndicator(color: primaryBlue))
          : Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _cameraTarget!,
                    zoom: 16.5,
                  ),
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  onMapCreated: (c) => _mapController = c,
                  onCameraMove: (pos) {
                    _cameraTarget = pos.target;
                  },
                  onCameraIdle: () {
                    if (_cameraTarget != null) {
                      _reverseGeocode(_cameraTarget!);
                    }
                  },
                ),

                // Center pin (like Swiggy)
                const IgnorePointer(
                  child: Center(
                    child: Icon(
                      Icons.location_on,
                      size: 48,
                      color: primaryBlue,
                    ),
                  ),
                ),

                // Address bar at top
                Positioned(
                  left: 12,
                  right: 12,
                  top: 12,
                  child: Material(
                    elevation: 2,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.place, color: primaryBlue),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _address.isEmpty ? 'Fetching address…' : _address,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: headingDark,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (_resolvingAddress)
                            const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                // My-location FAB
                Positioned(
                  right: 12,
                  bottom: 120,
                  child: FloatingActionButton(
                    backgroundColor: Colors.white,
                    foregroundColor: headingDark,
                    onPressed: _goToMyLocation,
                    child: const Icon(Icons.my_location),
                  ),
                ),

                // Confirm button
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 24,
                  child: SizedBox(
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
                        onPressed: () {
                          if (_cameraTarget == null) return;
                          Navigator.pop<Map<String, dynamic>>(context, {
                            'address': _address,
                            'lat': _cameraTarget!.latitude,
                            'lng': _cameraTarget!.longitude,
                          });
                        },
                        child: Text(
                          'Set Location',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:civeye/frontend/welcome_page.dart'; // ✅ Import WelcomeScreen

class PinCreationPage extends StatefulWidget {
  final String firstName;
  final String userMobile;
  final dynamic report;

  const PinCreationPage({
    super.key,
    required this.firstName,
    required this.userMobile,
    required this.report,
  });

  @override
  State<PinCreationPage> createState() => _PinCreationPageState();
}

class _PinCreationPageState extends State<PinCreationPage> {
  static const Color primaryBlue = Color(0xFF1D79FA);
  static const Color headingDark = Color(0xFF0A1F44);

  final List<TextEditingController> _pinCtrls =
      List.generate(4, (_) => TextEditingController());
  final List<TextEditingController> _confirmCtrls =
      List.generate(4, (_) => TextEditingController());

  final List<FocusNode> _pinFocus = List.generate(4, (_) => FocusNode());
  final List<FocusNode> _confirmFocus = List.generate(4, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in _pinCtrls) {
      c.dispose();
    }
    for (final c in _confirmCtrls) {
      c.dispose();
    }
    for (final f in _pinFocus) {
      f.dispose();
    }
    for (final f in _confirmFocus) {
      f.dispose();
    }
    super.dispose();
  }

  String _collect(List<TextEditingController> ctrls) =>
      ctrls.map((c) => c.text).join();

  void _onChanged({
    required int index,
    required String value,
    required List<FocusNode> focusNodes,
  }) {
    if (value.length == 1) {
      if (index < focusNodes.length - 1) {
        focusNodes[index + 1].requestFocus();
      } else {
        focusNodes[index].unfocus();
      }
    } else if (value.isEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    }
    setState(() {});
  }

  // ✅ Save PIN to backend with widget.userMobile (NOT FirebaseAuth.currentUser)
  Future<bool> _savePinToMongoDB(String pin) async {
    const String apiUrl = "http://192.168.137.1:5000/setPin";

    try {
      final mobile = widget.userMobile; // ✅ use the passed mobile number

      if (mobile.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('❌ Mobile number missing')),
        );
        return false;
      }

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "mobile": mobile, // ✅ use mobile from widget
          "pin": pin,
        }),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Failed: ${response.body}")),
        );
        return false;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Exception: $e")),
      );
      return false;
    }
  }

  void _onConfirm() async {
    final pin = _collect(_pinCtrls);
    final confirm = _collect(_confirmCtrls);

    if (pin.length != 4 || confirm.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a 4-digit PIN in both rows')),
      );
      return;
    }
    if (pin != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN and Confirm PIN do not match')),
      );
      return;
    }

    final success = await _savePinToMongoDB(pin);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ PIN saved successfully')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => WelcomeScreen(
            firstName: widget.firstName,
            pin: pin,
            userMobile: widget.userMobile, // ✅ carry forward correct mobile
            report: widget.report,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: primaryBlue),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: false,
        titleSpacing: 8,
        title: Text(
          'PIN Creation',
          style: GoogleFonts.poppins(
            color: primaryBlue,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter PIN',
              style: GoogleFonts.poppins(
                color: headingDark,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            _buildPinRow(ctrls: _pinCtrls, focusNodes: _pinFocus),
            const SizedBox(height: 24),
            Text(
              'Confirm PIN',
              style: GoogleFonts.poppins(
                color: headingDark,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            _buildPinRow(ctrls: _confirmCtrls, focusNodes: _confirmFocus),
            const SizedBox(height: 36),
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
                  onPressed: _onConfirm,
                  child: Text(
                    'Confirm',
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

  Widget _buildPinRow({
    required List<TextEditingController> ctrls,
    required List<FocusNode> focusNodes,
  }) {
    List<Widget> rowChildren = [];
    for (int i = 0; i < 4; i++) {
      rowChildren.add(_buildPinBox(i, ctrls, focusNodes));
      if (i != 3) {
        rowChildren.add(const SizedBox(width: 16));
      }
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: rowChildren,
    );
  }

  Widget _buildPinBox(
    int index,
    List<TextEditingController> ctrls,
    List<FocusNode> focusNodes,
  ) {
    return SizedBox(
      width: 56,
      height: 56,
      child: TextField(
        controller: ctrls[index],
        focusNode: focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(1),
        ],
        onChanged: (v) =>
            _onChanged(index: index, value: v, focusNodes: focusNodes),
        style: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: headingDark,
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: Colors.blue.shade50,
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

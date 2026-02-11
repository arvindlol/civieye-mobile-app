import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:civeye/frontend/signup.dart';
import 'package:civeye/frontend/home.dart'; // ✅ import HomeScreen

class PinLoginPage extends StatefulWidget {
  final String userMobile;
  final String firstName;
  final dynamic report;
  const PinLoginPage(
      {super.key, required this.userMobile, required this.report, required this.firstName});

  @override
  State<PinLoginPage> createState() => _PinLoginPageState();
}

class _PinLoginPageState extends State<PinLoginPage> {
  static const Color primaryBlue = Color(0xFF1D79FA);
  static const Color headingDark = Color(0xFF0A1F44);
  static const Color boxFill = Color(0xFFE5F0FF);

  static const String logoPath = 'assets/images/logo.png';

  final List<String> _digits = [];
  bool _isLoading = false;

  /// ✅ Verify PIN with backend
  Future<void> _verifyPin() async {
    final enteredPin = _digits.join();
    final user = FirebaseAuth.instance.currentUser;

    final mobile = user?.phoneNumber; // ✅ PIN is linked to mobile

    if (mobile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ No mobile number found")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse("http://192.168.137.1:5000/verifyPin"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({"mobile": mobile, "pin": enteredPin}),
      );

      setState(() => _isLoading = false);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        final firstName = data['firstName'] ?? 'User';

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ PIN Verified!")),
        );

        // ✅ Redirect to HomeScreen instead of WelcomeScreen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomeScreen(
              firstName: widget.firstName,
              pin: enteredPin,
              userMobile: mobile,
              report: widget.report,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ Invalid PIN")),
        );
        setState(() => _digits.clear()); // reset entered PIN
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error verifying PIN: $e")),
      );
    }
  }

  void _onDigitTap(String d) {
    if (_digits.length < 4) {
      setState(() => _digits.add(d));
      if (_digits.length == 4) {
        _verifyPin(); // ✅ auto-verify when 4 digits are entered
      }
    }
  }

  void _onBackspace() {
    if (_digits.isNotEmpty) {
      setState(() => _digits.removeLast());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Main content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 32),

                  // Logo + Brand
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          logoPath,
                          height: 50,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'CivEye',
                          style: GoogleFonts.poppins(
                            color: primaryBlue,
                            fontSize: 40,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Title
                  Text(
                    'Enter PIN',
                    style: GoogleFonts.poppins(
                      color: headingDark,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // PIN boxes
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (i) {
                      final filled = i < _digits.length;
                      return Padding(
                        padding: EdgeInsets.only(right: i == 3 ? 0 : 16),
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: boxFill,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            filled ? '•' : '',
                            style: GoogleFonts.poppins(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              color: headingDark,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),

                  const Spacer(),

                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 24),
                      child: CircularProgressIndicator(
                        color: primaryBlue,
                      ),
                    ),
                ],
              ),
            ),

            // Keypad
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                decoration: const BoxDecoration(
                  color: primaryBlue,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _KeypadRow(
                      children: [
                        _KeyButton(label: '1', onTap: () => _onDigitTap('1')),
                        _KeyButton(
                            label: '2',
                            sub: 'ABC',
                            onTap: () => _onDigitTap('2')),
                        _KeyButton(
                            label: '3',
                            sub: 'DEF',
                            onTap: () => _onDigitTap('3')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _KeypadRow(
                      children: [
                        _KeyButton(
                            label: '4',
                            sub: 'GHI',
                            onTap: () => _onDigitTap('4')),
                        _KeyButton(
                            label: '5',
                            sub: 'JKL',
                            onTap: () => _onDigitTap('5')),
                        _KeyButton(
                            label: '6',
                            sub: 'MNO',
                            onTap: () => _onDigitTap('6')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _KeypadRow(
                      children: [
                        _KeyButton(
                            label: '7',
                            sub: 'PQRS',
                            onTap: () => _onDigitTap('7')),
                        _KeyButton(
                            label: '8',
                            sub: 'TUV',
                            onTap: () => _onDigitTap('8')),
                        _KeyButton(
                            label: '9',
                            sub: 'WXYZ',
                            onTap: () => _onDigitTap('9')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _KeypadRow(
                      children: [
                        const _KeyButtonSpacer(),
                        _KeyButton(label: '0', onTap: () => _onDigitTap('0')),
                        _KeyButton.icon(
                            icon: Icons.backspace_outlined,
                            onTap: _onBackspace),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // ✅ Register redirect
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => RegisterScreen(
                                    firstName: widget.firstName,
                                    userMobile: widget.userMobile,
                                    report: widget.report,
                                  )),
                        );
                      },
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                          children: const [
                            TextSpan(text: "Dont have an account? "),
                            TextSpan(
                              text: "Register",
                              style: TextStyle(
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ————— Keypad helpers —————
class _KeypadRow extends StatelessWidget {
  const _KeypadRow({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < children.length; i++) ...[
          Expanded(child: children[i]),
          if (i != children.length - 1) const SizedBox(width: 12),
        ]
      ],
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({this.label, this.sub, this.icon, required this.onTap})
      : assert((label != null) ^ (icon != null), 'Provide label OR icon');

  final String? label;
  final String? sub;
  final IconData? icon;
  final VoidCallback onTap;

  const _KeyButton.icon({required this.icon, required this.onTap})
      : label = null,
        sub = null;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: icon != null
              ? Icon(icon, color: Colors.black87)
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label!,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0A1F44),
                      ),
                    ),
                    if (sub != null)
                      Text(
                        sub!,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: const Color(0xFF0A1F44).withOpacity(0.75),
                          letterSpacing: 1.0,
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _KeyButtonSpacer extends StatelessWidget {
  const _KeyButtonSpacer();
  @override
  Widget build(BuildContext context) => const SizedBox(height: 56);
}

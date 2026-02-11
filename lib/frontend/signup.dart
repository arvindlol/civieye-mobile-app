import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'verification.dart';
import 'login.dart';

class RegisterScreen extends StatefulWidget {
  final String userMobile;
  final dynamic report;
  final String firstName;
  const RegisterScreen({
    super.key,
    required this.userMobile,
    required this.report,
    required this.firstName,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _mobileController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  String _passwordStrengthText = "";
  Color _passwordStrengthColor = Colors.grey;

  void _checkPasswordStrength(String password) {
    String strength = "Weak";
    Color color = Colors.red;

    final hasLetters = password.contains(RegExp(r'[A-Za-z]'));
    final hasDigits = password.contains(RegExp(r'\d'));
    final hasSpecial = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));

    if (password.length >= 6 && hasLetters && hasDigits && hasSpecial) {
      strength = "Strong";
      color = Colors.green;
    } else if (password.length >= 6 &&
        hasLetters &&
        (hasDigits || hasSpecial)) {
      strength = "Moderate";
      color = Colors.orange;
    }

    setState(() {
      _passwordStrengthText = strength;
      _passwordStrengthColor = color;
    });
  }

  Future<bool> _saveUserToMongoDB() async {
    const String apiUrl = "http://192.168.137.1:5000/register";

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "firstName": _firstNameController.text.trim(),
          "lastName": _lastNameController.text.trim(),
          "email": _emailController.text.trim(),
          "password": _passwordController.text.trim(),
          "mobile": _mobileController.text.trim(),
        }),
      );

      if (response.statusCode == 201) {
        return true;
      } else {
        debugPrint("❌ Failed to save: ${response.body}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${response.body}")),
        );
        return false;
      }
    } catch (e) {
      debugPrint("❌ Exception: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Server error. Try again.")),
      );
      return false;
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
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1D79FA)),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          "Register Account",
          style: GoogleFonts.poppins(
            color: const Color(0xFF1D79FA),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
        titleSpacing: 4,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.language, color: Color(0xFF1D79FA)),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel("First Name"),
              _buildTextField(_firstNameController,
                  hint: "Enter your first name"),
              _buildLabel("Last Name"),
              _buildTextField(_lastNameController,
                  hint: "Enter your last name"),
              _buildLabel("Email Address"),
              _buildTextField(_emailController,
                  keyboardType: TextInputType.emailAddress,
                  hint: "Enter your email"),
              _buildLabel("Create Password"),
              _buildPasswordField(_passwordController,
                  obscureText: _obscurePassword, onToggle: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              }, hint: "Enter password", onChanged: _checkPasswordStrength),
              if (_passwordStrengthText.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, top: 4),
                  child: Text(
                    "Password Strength: $_passwordStrengthText",
                    style: TextStyle(
                        color: _passwordStrengthColor,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              _buildLabel("Confirm Password"),
              _buildPasswordField(_confirmPasswordController,
                  obscureText: _obscureConfirmPassword, onToggle: () {
                setState(() {
                  _obscureConfirmPassword = !_obscureConfirmPassword;
                });
              }, hint: "Re-enter password"),
              _buildLabel("Mobile Number"),
              _buildTextField(_mobileController,
                  keyboardType: TextInputType.phone,
                  hint: "Enter your mobile number"),
              const SizedBox(height: 25),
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
                      backgroundColor: const Color(0xFF1D79FA),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        bool success = await _saveUserToMongoDB();

                        if (success) {
                          final phone = _mobileController.text.trim();
                          String phoneWithCode = "+91$phone";
                          await FirebaseAuth.instance.verifyPhoneNumber(
                            phoneNumber: phoneWithCode,
                            timeout: const Duration(seconds: 60),
                            verificationCompleted:
                                (PhoneAuthCredential credential) {},
                            verificationFailed: (FirebaseAuthException e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text("OTP Failed: ${e.message}")),
                              );
                            },
                            codeSent:
                                (String verificationId, int? resendToken) {
                              String maskedPhone = phone.length >= 3
                                  ? "${phone.substring(0, 2)}*******${phone.characters.last}"
                                  : phone;

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => OtpVerificationScreen(
                                    maskedPhone: maskedPhone,
                                    verificationId: verificationId,
                                    firstName: _firstNameController.text.trim(),
                                    userMobile: phone,
                                    report: widget.report,
                                  ),
                                ),
                              );
                            },
                            codeAutoRetrievalTimeout:
                                (String verificationId) {},
                          );
                        }
                      }
                    },
                    child: const Text(
                      "Register",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Already have an account? "),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (_) => PinLoginPage(
                                  firstName: widget.firstName,
                                  userMobile: _mobileController.text.trim(),
                                  report: widget.report,
                                )),
                      );
                    },
                    child: const Text(
                      "Login",
                      style: TextStyle(
                        color: Color(0xFF1D79FA),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 12),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF0A1F44),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text, String? hint}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
          filled: true,
          fillColor: Colors.blue.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        validator: (value) =>
            value == null || value.isEmpty ? "This field is required" : null,
      ),
    );
  }

  Widget _buildPasswordField(TextEditingController controller,
      {bool obscureText = true,
      required VoidCallback onToggle,
      String? hint,
      Function(String)? onChanged}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
          filled: true,
          fillColor: Colors.blue.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          suffixIcon: IconButton(
            icon: Icon(obscureText ? Icons.visibility_off : Icons.visibility),
            onPressed: onToggle,
          ),
        ),
        validator: (value) =>
            value == null || value.isEmpty ? "This field is required" : null,
      ),
    );
  }
}

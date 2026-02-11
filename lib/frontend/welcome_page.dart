import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'search_location.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.firstName, 
    required this.pin,
    required this.userMobile,
    required this.report 
  });

  final dynamic report;
  final String userMobile;
  final String firstName;
  final String pin; 

  static const Color primaryBlue = Color(0xFF1D79FA);
  static const Color headingDark = Color(0xFF0A1F44);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
    
                Image.asset(
                  'assets/images/welcome.png', // put your image here
                  width: 260,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 28),

                // "Welcome, <username> 🎉"
                Text(
                  'Welcome,',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: primaryBlue,
                    fontSize: 36,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '$firstName ! 🎉',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: primaryBlue,
                    fontSize: 36,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 16),

                // Helper line under the title
                Text(
                  'Help us make your city better by\nreporting issues around you',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: headingDark.withOpacity(0.8),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 28),

                // ⬇️ Updated CTA button per your snippet (navigates to SearchLocationPage)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1D79FA),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      elevation: 4,
                      shadowColor: const Color.fromARGB(80, 29, 121, 250),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () {
                      // Pass the pin to SearchLocationPage
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SearchLocationPage(
                            firstName: firstName,
                            pin: pin,
                            userMobile: userMobile,
                            report: report,
                          ), // Pass pin dynamically
                        ),
                      );
                    },
                    child: Text(
                      "Set My Location",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Optional privacy note
                Text(
                  'Your data is safe and private with us.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: headingDark.withOpacity(0.6),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

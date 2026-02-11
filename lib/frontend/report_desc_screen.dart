import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart'; // To format the date

class ReportDescriptionScreen extends StatefulWidget {
  final dynamic report;
  final String userMobile;

  const ReportDescriptionScreen({super.key, required this.report, required this.userMobile});

  @override
  State<ReportDescriptionScreen> createState() =>
      _ReportDescriptionScreenState();
}

class _ReportDescriptionScreenState extends State<ReportDescriptionScreen> {
  int upvotes = 0;

  static const Color kBlue = Color(0xFF1D79FA);
  static const Color kPillBg = Color(0xFFE5F0FF);

  TextStyle get _h20 => GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF0A1F44),
      );

  // Function to format date and time
  String formatDate(String dateTime) {
    try {
      DateTime parsedDate = DateTime.parse(dateTime);
      return DateFormat('dd/MM/yyyy').format(parsedDate);
    } catch (e) {
      return "Invalid Date";
    }
  }

  String formatTime(String dateTime) {
    try {
      DateTime parsedDate = DateTime.parse(dateTime);
      return DateFormat('hh:mm a').format(parsedDate);
    } catch (e) {
      return "Invalid Time";
    }
  }

  @override
  Widget build(BuildContext context) {
    // Initialize priority with a default value
    int priority = 0;

    // Ensure 'priority' is not null and extract its value correctly
    if (widget.report != null && widget.report['priority'] != null) {
      var priorityValue = widget.report['priority'];
      // Check if priority is an object and get the value
      if (priorityValue is Map && priorityValue.containsKey('\$numberInt')) {
        priority = int.tryParse(priorityValue['\$numberInt'].toString()) ?? 0;
      } else {
        // If it's a direct integer, handle it
        priority = int.tryParse(priorityValue?.toString() ?? '0') ?? 0;
      }
    }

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
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Report Details Heading
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 1,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.0),
                              Colors.black.withOpacity(0.3),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text("Report Details", style: _h20),
                    ),
                    Expanded(
                      child: Container(
                        height: 1,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withOpacity(0.3),
                              Colors.black.withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Image inside the box with rounded corners and buttons
                widget.report != null &&
                        widget.report['imageUrl'] != null &&
                        widget.report['imageUrl'].isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width,
                          height: 220, // Fixed height for the image container
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: Image.network(
                                  widget.report['imageUrl'],
                                  width: double.infinity,
                                  height: 220,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              // Delete button
                              Positioned(
                                top: 12,
                                left: 12,
                                child: CircleAvatar(
                                  radius: 22,
                                  backgroundColor: const Color(0xFFE83333),
                                  child: Image.asset(
                                    "assets/images/Bin.png",
                                    width: 22,
                                    height: 22,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              // Edit button
                              Positioned(
                                top: 12,
                                right: 12,
                                child: CircleAvatar(
                                  radius: 22,
                                  backgroundColor: kBlue,
                                  child: Image.asset(
                                    "assets/images/edit-pencil.png",
                                    width: 22,
                                    height: 22,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              // Upvote button
                              Positioned(
                                left: 12,
                                bottom: 12,
                                child: _chip(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.arrow_upward,
                                          color: kBlue, size: 20),
                                      const SizedBox(width: 6),
                                      Text(
                                        "$upvotes",
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                  onTap: () => setState(() => upvotes++),
                                ),
                              ),
                              // Share button
                              Positioned(
                                right: 12,
                                bottom: 12,
                                child: _chip(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.share_outlined,
                                          color: kBlue, size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        "Share",
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  onTap: () {},
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),

                const SizedBox(height: 12),

                // ===== ADDRESS PILL =====
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    color: kPillBg,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.report != null &&
                                  widget.report['location'] != null &&
                                  widget.report['location']['address'] != null
                              ? widget.report['location']['address']
                              : "N/A", // Default to "N/A" if location or address is null
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: const Color(0xFF0A1F44),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.location_on_outlined, color: kBlue),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ===== DESCRIPTION HEADING =====
                Text("Description :", style: _h20),
                const SizedBox(height: 8),

                // ===== BIG DESCRIPTION BOX =====
                Container(
                  decoration: BoxDecoration(
                    color: kPillBg,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.report != null &&
                                  widget.report['description'] != null
                              ? widget.report['description']
                              : "No description available", // Default text if description is null
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Adding a line separator between the description and date/time
                        Divider(
                          color: Colors.grey[300],
                          thickness: 1,
                        ),
                        const SizedBox(height: 8),

                        // Date and Time Display (Updated positioning)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              formatDate(widget.report != null &&
                                      widget.report['createdAt'] != null
                                  ? widget.report['createdAt']
                                  : "No Date Available"), // Default value if createdAt is null
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                            ),
                            Text(
                              formatTime(widget.report != null &&
                                      widget.report['createdAt'] != null
                                  ? widget.report['createdAt']
                                  : "No Time Available"), // Default value if createdAt is null
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.grey[500],
                              ),
                            )
                          ],
                        ),
                        const SizedBox(
                            height: 12), // Added space below the date and time
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // ===== CATEGORY =====
                Text("Category :", style: _h20),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  decoration: BoxDecoration(
                    color: kPillBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    widget.report != null && widget.report['category'] != null
                        ? widget.report['category']
                        : "N/A", // Default text if category is null
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: const Color(0xFF0A1F44),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ===== PRIORITY =====
                Row(
                  children: [
                    Text("Priority :  ", style: _h20),
                    Text(
                      widget.report != null && widget.report['priority'] != null
                          ? widget.report['priority'].toString()
                          : "N/A", // Default text if priority is null
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    ...List.generate(
                      5,
                      (i) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Icon(
                          i <
                                  (widget.report['priority'] ??
                                      0) // Adjusting stars based on priority
                              ? Icons.star
                              : Icons.star_border,
                          color: kBlue,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ===== TRACK PROGRESS BUTTON =====
                Center(
                  child: GestureDetector(
                    onTap: () {
                      // Navigator.pushNamed(context, '/progress');
                    },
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
                        "Track  Progress",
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
        ));
  }

  Widget _chip({required Widget child, VoidCallback? onTap}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.black, width: 1),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

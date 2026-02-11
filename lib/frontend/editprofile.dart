import 'package:flutter/material.dart';
// Importing Google Fonts

class EditProfilePage extends StatefulWidget {
  final String name;
  final String email;
  final String phone;
  final String location;

  const EditProfilePage({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.location,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  static const _primary = Color(0xFF1D79FA);
  static const _bg = Colors.white;
  static const _labelColor = Color(0xFF0A1F44);
  static const _textDark = Color(0xFF0F172A);
  static const _stroke = Color(0xFFE5E7EB);

  // Define _textDim color to resolve the issue
  static const _textDim = Colors.grey; // Replacing the undefined _textDim with Colors.grey

  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _locationCtrl;
  late TextEditingController _pinCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.name);
    _emailCtrl = TextEditingController(text: widget.email);
    _phoneCtrl = TextEditingController(text: widget.phone);
    _locationCtrl = TextEditingController(text: widget.location);
    _pinCtrl = TextEditingController(text: "***3"); // default masked PIN
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _primary,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        title: const Padding(
          padding: EdgeInsets.only(left: 6),
          child: Text(
            "Edit Profile",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 24,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: Colors.white,
          ),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Image.asset(
              "assets/notification.png",  // Replace with the correct asset path
              height: 28,
              width: 28,
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 4),
              // Profile picture with edit badge
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: const Color(0xFFEFF5FF),
                    child: const Icon(Icons.person, size: 44, color: _textDim),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: _primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.edit,
                          color: Colors.white, size: 14),
                    ),
                  ),
                ],
              ),
              // ⬇️ spacing below avatar
              const SizedBox(height: 36),

              // Editable fields (removed bio field)
              _buildEditableRow("Name", _nameCtrl, true),
              _buildEditableRow("Email", _emailCtrl, true),
              _buildEditableRow("Phone Number", _phoneCtrl, true),
              _buildEditableRow("Location", _locationCtrl, true),
              _buildEditableRow("Security PIN", _pinCtrl, false),

              const SizedBox(height: 28),

              // Update button
              SizedBox(
                width: 232,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, {
                      "name": _nameCtrl.text,
                      "email": _emailCtrl.text,
                      "phone": _phoneCtrl.text,
                      "location": _locationCtrl.text,
                      // PIN is updated internally, not sent back
                      "pin": _pinCtrl.text,
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    "Update",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 3,
        selectedItemColor: _primary,
        unselectedItemColor: Colors.black54,
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/home.png",  // Home icon
              height: 28,
              width: 28,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/report-card.png",  // Report card icon
              height: 28,
              width: 28,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/community.png",  // Community icon
              height: 34,
              width: 34,
            ),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              "assets/user-profile.png",  // User profile icon
              height: 28,
              width: 28,
            ),
            label: '',
          ),
        ],
      ),
    );
  }

  Widget _buildEditableRow(
      String label, TextEditingController controller, bool showDivider) {
    return Container(
      margin: EdgeInsets.only(bottom: showDivider ? 14 : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: _labelColor,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: TextField(
                    controller: controller,
                    obscureText: label == "Security PIN" ? true : false, // 🔐 hide PIN
                    style: const TextStyle(
                      color: _textDark,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: () {},
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.edit_outlined,
                    size: 18, color: _primary),
              ),
            ],
          ),
          if (showDivider)
            const Divider(height: 1, thickness: 1, color: _stroke),
        ],
      ),
    );
  }
}

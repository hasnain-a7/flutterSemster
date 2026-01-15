import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Screens/ai_resume/ai_resume_screen.dart';
import '../Screens/ai_resume/saved_pdf_screen.dart';
import '../Screens/decorations/instructional_screen.dart';
import '../Screens/manual_resume_create.dart';
// remove this line if not used
import '../Screens/pdf_viewer/pdf_picker_screen.dart';

import '../Screens/profile_screen.dart';
import '../Screens/chat/chat_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Screens/login_screen.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const primaryBlue = Color(0xFF0074FF);

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[100],
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle("Quick Actions"),
            _quickActions(context),
            const SizedBox(height: 24),
            _sectionTitle("Resume Builder"),
            _featureCard(
              icon: Icons.assessment_outlined,
              title: "AI Resume",
              description:
                  "Build an ATS-optimized resume using Artificial Intelligence.",
              buttonText: "Build Now",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AIResumeScreen()),
                );
              },
            ),
            _featureCard(
              icon: Icons.auto_awesome_outlined,
              title: "AI Chatbot",
              description:
                  "Chat with AI to generate content and improve your resume.",
              buttonText: "Start Chat",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ChatScreen()),
                );
              },
            ),
            _featureCard(
              icon: Icons.style_outlined,
              title: "Manual Resume",
              description: "Create a professional resume manually.",
              buttonText: "Create Now",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ManualResumeScreen()),
                );
              },
            ),
            _featureCard(
              icon: Icons.picture_as_pdf_outlined,
              title: "PDF Viewer",
              description: "Open and sign your PDF documents.",
              buttonText: "Open PDF",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PdfPickerScreen()),
                );
              },
            ),
            const SizedBox(height: 24),
            _sectionTitle("PDF Tools"),
            _pdfTools(),
          ],
        ),
      ),
    );
  }

  // ---------------- APP BAR ----------------

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: primaryBlue,
      elevation: 0,
      title: Text(
        "Resume Builder",
        style: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.info_outline, color: Colors.white),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => InstructionScreen()),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.person_outline, color: Colors.white),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ProfileScreen()),
            );
          },
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Colors.white),
          onSelected: (value) {
            if (value == 'logout') _logout(context);
          },
          itemBuilder: (_) => [
            _popupItem(Icons.person, "Profile"),
            _popupItem(Icons.settings, "Settings"),
            _popupItem(Icons.logout, "Logout", color: Colors.red),
          ],
        ),
      ],
    );
  }

  PopupMenuItem<String> _popupItem(IconData icon, String text, {Color? color}) {
    return PopupMenuItem(
      value: text.toLowerCase(),
      child: Row(
        children: [
          Icon(icon, color: color ?? primaryBlue),
          const SizedBox(width: 12),
          Text(
            text,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- SECTIONS ----------------

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ---------------- QUICK ACTIONS ----------------

  Widget _quickActions(BuildContext context) {
    final List<Map<String, dynamic>> items = [
      {'icon': Icons.upload, 'label': 'Upload'},
      {'icon': Icons.share, 'label': 'Share'},
      {'icon': Icons.save, 'label': 'Save'},
      {'icon': Icons.collections_bookmark, 'label': 'My Resumes'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (_, index) {
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            if (index == 3) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SavedPdfsScreen()),
              );
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                )
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(items[index]['icon'], color: primaryBlue),
                const SizedBox(height: 6),
                Text(
                  items[index]['label'],
                  style: GoogleFonts.poppins(fontSize: 12),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------- FEATURE CARD ----------------

  Widget _featureCard({
    required IconData icon,
    required String title,
    required String description,
    required String buttonText,
    required VoidCallback onPressed,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: primaryBlue, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(buttonText),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- PDF TOOLS ----------------

  Widget _pdfTools() {
    return Row(
      children: [
        Expanded(child: _toolTile(Icons.image, "Image → PDF")),
        const SizedBox(width: 12),
        Expanded(child: _toolTile(Icons.text_fields, "Extract Text")),
      ],
    );
  }

  Widget _toolTile(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
          )
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: primaryBlue),
          const SizedBox(height: 8),
          Text(label, style: GoogleFonts.poppins(fontSize: 13)),
        ],
      ),
    );
  }

  // ---------------- LOGOUT ----------------

  void _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
      (_) => false,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Screens/manual_resume_screens/pdf_viewer_screen.dart';
import '../../database/local_db.dart';
import 'dart:io';

class PreviewRecordScreen extends StatefulWidget {
  const PreviewRecordScreen({super.key});

  @override
  _PreviewRecordScreenState createState() => _PreviewRecordScreenState();
}

class _PreviewRecordScreenState extends State<PreviewRecordScreen> {
  Map<String, dynamic>? personalDetails;
  List<Map<String, dynamic>> educationDetails = [];
  List<Map<String, dynamic>> skills = [];
  List<Map<String, dynamic>> experience = [];
  List<Map<String, dynamic>> objectives = [];

  final gradientColors = [Color(0xFF3f51b5), Color(0xFF9c27b0)];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    final user = await LocalDatabase.getUser();
    if (user != null) {
      final userId = user['id'];

      final personal = await LocalDatabase.getPersonalDetails(userId);
      final education = await LocalDatabase.getEducationDetails(userId);
      final skillsData = await LocalDatabase.getSkills(userId);
      final experienceData = await LocalDatabase.getExperience(userId);
      final objectivesData = await LocalDatabase.getObjectives(userId);

      setState(() {
        personalDetails = personal;
        educationDetails = education;
        skills = skillsData;
        experience = experienceData;
        objectives = objectivesData;
      });
    }
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: gradientColors[0],
        ),
      ),
    );
  }

  Widget _buildLabelValue(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Text(
        "$label: $value",
        style: GoogleFonts.poppins(fontSize: 16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: Text("Preview Resume", style: GoogleFonts.poppins()),
      //   backgroundColor: gradientColors[0],
      // ),
      body: ListView(
        padding: EdgeInsets.all(16.0),
        children: [
          if (personalDetails != null) ...[
            _buildSectionTitle("Personal Details"),
            _buildLabelValue("Name", personalDetails!['name'] ?? ''),
            _buildLabelValue("Email", personalDetails!['email'] ?? ''),
            _buildLabelValue("Contact", personalDetails!['contact_no'] ?? ''),
            _buildLabelValue("Address", personalDetails!['address'] ?? ''),
            _buildLabelValue("LinkedIn", personalDetails!['linkedin_id'] ?? ''),
            if (personalDetails!['image'] != null &&
                personalDetails!['image'].isNotEmpty)
              Center(
                child: ClipOval(
                  child: SizedBox(
                    width: 150,
                    height: 150,
                    child: Image.file(
                      File(personalDetails!['image']),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Icon(Icons.error, size: 50, color: Colors.red),
                    ),
                  ),
                ),
              ),
          ],
          if (educationDetails.isNotEmpty) ...[
            _buildSectionTitle("Education Details"),
            ...educationDetails.map((edu) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  "${edu['degree']} at ${edu['institute']} (${edu['year']})",
                  style: GoogleFonts.poppins(fontSize: 16),
                ),
              );
            }),
          ],
          if (skills.isNotEmpty) ...[
            _buildSectionTitle("Skills"),
            Wrap(
              spacing: 8.0,
              children: skills.map((skill) {
                return Chip(
                  label:
                      Text(skill['skill_name'], style: GoogleFonts.poppins()),
                  backgroundColor: gradientColors[0].withOpacity(0.1),
                );
              }).toList(),
            ),
          ],
          if (experience.isNotEmpty) ...[
            _buildSectionTitle("Experience"),
            ...experience.map((exp) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${exp['name']} at ${exp['company_name']} (${exp['duration']})",
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    Text(
                      exp['description'] ?? '',
                      style: GoogleFonts.poppins(fontSize: 14),
                    ),
                  ],
                ),
              );
            }),
          ],
          if (objectives.isNotEmpty) ...[
            _buildSectionTitle("Objective"),
            Text(
              objectives[0]['description'] ?? '',
              style: GoogleFonts.poppins(fontSize: 16),
            ),
          ],
          SizedBox(height: 30),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 14),
              backgroundColor: gradientColors[0],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              if (personalDetails != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PdfViewerScreen(
                      name: personalDetails!['name'] ?? '',
                      email: personalDetails!['email'] ?? '',
                      contact: personalDetails!['contact_no'] ?? '',
                      address: personalDetails!['address'] ?? '',
                      linkedinId: personalDetails!['linkedin_id'] ?? '',
                      imagePath: personalDetails!['image'] ?? '',
                      objective: objectives.isNotEmpty
                          ? objectives[0]['description'] ?? ''
                          : '',
                      skills:
                          skills.map((s) => s['skill_name'] as String).toList(),
                      education: educationDetails
                          .map<Map<String, String>>((e) => {
                                'degree': (e['degree'] ?? '').toString(),
                                'institution':
                                    (e['institute'] ?? '').toString(),
                                'year': (e['year'] ?? '').toString(),
                              })
                          .toList(),
                      experience: experience
                          .map<Map<String, String>>((e) => {
                                'position': (e['name'] ?? '').toString(),
                                'company': (e['company_name'] ?? '').toString(),
                                'duration': (e['duration'] ?? '').toString(),
                                'description':
                                    (e['description'] ?? '').toString(),
                              })
                          .toList(),
                    ),
                  ),
                );
              }
            },
            child: Text("Generate Resume PDF",
                style: GoogleFonts.poppins(fontSize: 16, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

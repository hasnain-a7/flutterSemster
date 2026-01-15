import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../database/local_db.dart';

class ExperienceScreen extends StatefulWidget {
  const ExperienceScreen({super.key});

  @override
  _ExperienceScreenState createState() => _ExperienceScreenState();
}

class _ExperienceScreenState extends State<ExperienceScreen> {
  List<Map<String, dynamic>> _experienceList = [];
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  int? userId;

  @override
  void initState() {
    super.initState();
    _loadUserIdAndData();
  }

  Future<void> _loadUserIdAndData() async {
    final data = await LocalDatabase.getUser();
    if (data != null && data['id'] != null) {
      userId = data['id'];
      await _loadExperience(userId!);
    }
  }

  Future<void> _loadExperience(int userId) async {
    final entries = await LocalDatabase.getExperience(userId);
    setState(() {
      _experienceList = entries;
    });
  }

  void _addNewExperience() async {
    final name = _nameController.text.trim();
    final duration = _durationController.text.trim();
    final company = _companyController.text.trim();
    final description = _descriptionController.text.trim();

    if (name.isNotEmpty &&
        duration.isNotEmpty &&
        company.isNotEmpty &&
        description.isNotEmpty &&
        userId != null) {
      await LocalDatabase.insertExperience({
        'user_id': userId,
        'name': name,
        'duration': duration,
        'company_name': company,
        'description': description,
      });

      _nameController.clear();
      _durationController.clear();
      _companyController.clear();
      _descriptionController.clear();

      await _loadExperience(userId!);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Experience added successfully!',
              style: GoogleFonts.poppins()),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Future<void> _deleteExperience(int experienceId) async {
    if (userId != null) {
      await LocalDatabase.deleteExperience(userId!, experienceId);
      await _loadExperience(userId!);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Experience deleted successfully!',
              style: GoogleFonts.poppins()),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {String? hint}) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      style: GoogleFonts.poppins(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildTextField(_nameController, "Experience Name"),
              SizedBox(height: 12),
              _buildTextField(_durationController, "Duration",
                  hint: "2020-2021 / 6 months"),
              SizedBox(height: 12),
              _buildTextField(_companyController, "Company Name"),
              SizedBox(height: 12),
              _buildTextField(_descriptionController, "Description"),
              SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _addNewExperience,
                icon: Icon(Icons.add),
                label: Text("Add New Experience", style: GoogleFonts.poppins()),
              ),
              SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: _experienceList.length,
                  itemBuilder: (context, index) {
                    final exp = _experienceList[index];
                    return Card(
                      margin: EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(exp['name'],
                                style: GoogleFonts.poppins(
                                    fontSize: 16, fontWeight: FontWeight.w600)),
                            SizedBox(height: 6),
                            Text("Company: ${exp['company_name']}",
                                style: GoogleFonts.poppins()),
                            SizedBox(height: 6),
                            Text("Duration: ${exp['duration']}",
                                style: GoogleFonts.poppins()),
                            SizedBox(height: 6),
                            Text(exp['description'],
                                style: GoogleFonts.poppins()),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: IconButton(
                                icon: Icon(Icons.delete_outline,
                                    color: Colors.red),
                                onPressed: () => _deleteExperience(exp['id']),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

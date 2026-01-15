import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../database/local_db.dart';

class EducationDetailsScreen extends StatefulWidget {
  const EducationDetailsScreen({super.key});

  @override
  _EducationDetailsScreenState createState() => _EducationDetailsScreenState();
}

class _EducationDetailsScreenState extends State<EducationDetailsScreen> {
  List<Map<String, TextEditingController>> _educationList = [];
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
      await _loadExistingEducation(userId!);
    }
  }

  Future<void> _loadExistingEducation(int userId) async {
    final entries = await LocalDatabase.getEducationDetails(userId);
    if (entries.isNotEmpty) {
      setState(() {
        _educationList =
            entries.map<Map<String, TextEditingController>>((entry) {
          return {
            'degree': TextEditingController(text: entry['degree']),
            'institute': TextEditingController(text: entry['institute']),
            'year': TextEditingController(text: entry['year']),
          };
        }).toList();
      });
    } else {
      _addNewEntry();
    }
  }

  void _addNewEntry() {
    setState(() {
      _educationList.add({
        'degree': TextEditingController(),
        'institute': TextEditingController(),
        'year': TextEditingController(),
      });
    });
  }

  void _removeEntry(int index) async {
    final degree = _educationList[index]['degree']!.text.trim();

    setState(() {
      _educationList.removeAt(index);
    });

    if (userId != null) {
      await LocalDatabase.deleteSingleEducationDetail(userId!, degree);
    }
  }

  Future<void> _saveEducationData() async {
    if (userId == null) return;

    // Delete education details that no longer exist in the UI
    final existingEntries = await LocalDatabase.getEducationDetails(userId!);
    for (var entry in existingEntries) {
      final degree = entry['degree'];
      bool existsInUI =
          _educationList.any((item) => item['degree']!.text.trim() == degree);
      if (!existsInUI) {
        await LocalDatabase.deleteSingleEducationDetail(userId!, degree);
      }
    }

    // Save the new or updated education entries
    for (var entry in _educationList) {
      await LocalDatabase.insertEducationDetail({
        'user_id': userId,
        'degree': entry['degree']!.text.trim(),
        'institute': entry['institute']!.text.trim(),
        'year': entry['year']!.text.trim(),
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Education details saved!", style: GoogleFonts.poppins()),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildInput(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      style: GoogleFonts.poppins(),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: _educationList.length,
                  itemBuilder: (context, index) {
                    final item = _educationList[index];
                    return Card(
                      margin: EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _buildInput("Degree", item['degree']!),
                            SizedBox(height: 10),
                            _buildInput("Institute", item['institute']!),
                            SizedBox(height: 10),
                            _buildInput("Year (e.g. 2019-2021)", item['year']!),
                            Align(
                              alignment: Alignment.centerRight,
                              child: IconButton(
                                icon: Icon(Icons.delete_outline,
                                    color: Colors.red),
                                onPressed: () => _removeEntry(index),
                              ),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              FilledButton.icon(
                onPressed: _addNewEntry,
                icon: Icon(Icons.add),
                label: Text("Add New", style: GoogleFonts.poppins()),
              ),
              SizedBox(height: 10),
              FilledButton(
                onPressed: _saveEducationData,
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                ),
                child: Text("Save", style: GoogleFonts.poppins(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

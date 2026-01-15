import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'preview_screen.dart';

class AIResumeScreen extends StatefulWidget {
  const AIResumeScreen({super.key});

  @override
  State<AIResumeScreen> createState() => _AIResumeScreenState();
}

class _AIResumeScreenState extends State<AIResumeScreen> {
  final _formKey = GlobalKey<FormState>();
  final picker = ImagePicker();

  File? _image;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final contactController = TextEditingController();
  final addressController = TextEditingController();
  final jobTitleController = TextEditingController();
  final professionController = TextEditingController();

  String selectedField = 'Computer Science';
  List<String> fields = [
    'Computer Science',
    'Information Technology',
    'Software Engineering',
    'Data Science',
    'AI & ML',
    'Other',
  ];

  List<Map<String, String>> educationList = [
    {"degree": "", "year": "", "institute": ""}
  ];
  List<Map<String, String>> workExperienceList = [
    {"company": "", "position": "", "year": ""}
  ];

  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        style: GoogleFonts.poppins(),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (value) =>
            value == null || value.isEmpty ? 'Enter $label' : null,
      ),
    );
  }

  Widget _buildDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<String>(
        initialValue: selectedField,
        style: GoogleFonts.poppins(color: Colors.black),
        decoration: InputDecoration(
          labelText: 'Field',
          labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onChanged: (value) => setState(() => selectedField = value!),
        items: fields
            .map((f) => DropdownMenuItem(value: f, child: Text(f)))
            .toList(),
      ),
    );
  }

  Widget _buildEducationFields() {
    return _buildSection(
      title: "Education Details",
      children: [
        for (int i = 0; i < educationList.length; i++)
          Column(
            children: [
              _buildDynamicInput(
                  "Degree", (val) => educationList[i]["degree"] = val),
              _buildDynamicInput("Year (e.g. 2018–2020)",
                  (val) => educationList[i]["year"] = val),
              _buildDynamicInput(
                  "Institute", (val) => educationList[i]["institute"] = val),
              const Divider(),
            ],
          ),
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              educationList.add({"degree": "", "year": "", "institute": ""});
            });
          },
          icon: const Icon(Icons.add),
          label: const Text("Add More Education"),
        ),
      ],
    );
  }

  Widget _buildWorkExperienceFields() {
    return _buildSection(
      title: "Work Experience",
      children: [
        for (int i = 0; i < workExperienceList.length; i++)
          Column(
            children: [
              _buildDynamicInput(
                  "Company", (val) => workExperienceList[i]["company"] = val),
              _buildDynamicInput(
                  "Position", (val) => workExperienceList[i]["position"] = val),
              _buildDynamicInput("Year (e.g. 2020–2021 or 6 months)",
                  (val) => workExperienceList[i]["year"] = val),
              const Divider(),
            ],
          ),
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              workExperienceList
                  .add({"company": "", "position": "", "year": ""});
            });
          },
          icon: const Icon(Icons.add),
          label: const Text("Add More Experience"),
        ),
      ],
    );
  }

  Widget _buildDynamicInput(String label, Function(String) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onChanged: onChanged,
        validator: (value) =>
            value == null || value.isEmpty ? 'Enter $label' : null,
      ),
    );
  }

  Widget _buildSection(
      {required String title, required List<Widget> children}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: GoogleFonts.poppins(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("AI Resume Builder",
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey[200],
                  backgroundImage: _image != null ? FileImage(_image!) : null,
                  child: _image == null
                      ? Icon(Icons.camera_alt,
                          size: 30, color: Colors.grey[700])
                      : null,
                ),
              ),
              const SizedBox(height: 20),
              _buildTextField(nameController, 'Name'),
              _buildTextField(emailController, 'Email'),
              _buildTextField(contactController, 'Contact'),
              _buildTextField(addressController, 'Address'),
              _buildTextField(jobTitleController, 'Job Title'),
              _buildDropdown(),
              _buildTextField(professionController, 'Profession'),
              _buildEducationFields(),
              _buildWorkExperienceFields(),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.preview),
                  label: Text(
                    "Preview Resume",
                    style: GoogleFonts.poppins(
                        fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PreviewScreen(
                            name: nameController.text,
                            email: emailController.text,
                            contact: contactController.text,
                            address: addressController.text,
                            jobTitle: jobTitleController.text,
                            field: selectedField,
                            profession: professionController.text,
                            image: _image,
                            educationList: educationList,
                            experienceList: workExperienceList,
                          ),
                        ),
                      );
                    }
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

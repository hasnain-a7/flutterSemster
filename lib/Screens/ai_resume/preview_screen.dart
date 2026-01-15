import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:shar/Screens/ai_resume/pdf_service.dart';
import '../../resume_templates/ats_templates/template_fifth.dart';
import '../../resume_templates/ats_templates/template_fourth.dart';
import '../../resume_templates/ats_templates/template_sixth.dart';
import '../../resume_templates/ats_templates/template_three.dart';
import 'dart:typed_data';
import 'dart:io';

import '../../resume_templates/ats_templates/template_two.dart';
import '../../resume_templates/ats_templates/template_one.dart';
import 'ai_service.dart';
import 'pdf_viewer_screen.dart';

class PreviewScreen extends StatefulWidget {
  final String name;
  final String email;
  final String contact;
  final String address;
  final String jobTitle;
  final String field;
  final String profession;
  final File? image;
  final List<Map<String, String>> educationList;
  final List<Map<String, String>> experienceList;

  const PreviewScreen({
    super.key,
    required this.name,
    required this.email,
    required this.contact,
    required this.address,
    required this.jobTitle,
    required this.field,
    required this.profession,
    required this.image,
    required this.educationList,
    required this.experienceList,
  });

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController contactController;
  late TextEditingController addressController;
  late TextEditingController jobTitleController;
  late TextEditingController professionController;
  late TextEditingController objectiveController;

  List<TextEditingController> degreeControllers = [];
  List<TextEditingController> instituteControllers = [];
  List<TextEditingController> yearControllers = [];

  List<TextEditingController> companyControllers = [];
  List<TextEditingController> positionControllers = [];
  List<TextEditingController> workYearControllers = [];
  List<TextEditingController> descriptionControllers = [];
  List<TextEditingController> achievementControllers = [];
  List<TextEditingController> skillCategoryControllers = [];
  List<List<TextEditingController>> skillControllers = [];

  late String selectedField;
  Map<String, dynamic>? _resumeData;
  bool _isLoading = true;

  int selectedTemplate = 1;

  @override
  void initState() {
    super.initState();
    selectedField = widget.field;

    nameController = TextEditingController(text: widget.name);
    emailController = TextEditingController(text: widget.email);
    contactController = TextEditingController(text: widget.contact);
    addressController = TextEditingController(text: widget.address);
    jobTitleController = TextEditingController(text: widget.jobTitle);
    professionController = TextEditingController(text: widget.profession);
    objectiveController = TextEditingController();

    _generateResumeData();
  }

  Future<void> _generateResumeData() async {
    setState(() => _isLoading = true);

    final aiService = AIService();
    final resumeData = await aiService.generateResume(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      contact: contactController.text.trim(),
      address: addressController.text.trim(),
      jobTitle: jobTitleController.text.trim(),
      field: selectedField,
      profession: professionController.text.trim(),
      educationList: widget.educationList,
      experienceList: widget.experienceList,
    );

    _resumeData = resumeData;
    objectiveController.text = resumeData['objective'] ?? '';

    degreeControllers.clear();
    instituteControllers.clear();
    yearControllers.clear();
    for (var edu in resumeData['education']) {
      degreeControllers.add(TextEditingController(text: edu['degree']));
      instituteControllers.add(TextEditingController(text: edu['institute']));
      yearControllers.add(TextEditingController(text: edu['year']));
    }

    companyControllers.clear();
    positionControllers.clear();
    workYearControllers.clear();
    descriptionControllers.clear();
    achievementControllers.clear();
    for (var exp in resumeData['workExperience']) {
      companyControllers.add(TextEditingController(text: exp['company']));
      positionControllers.add(TextEditingController(text: exp['position']));
      workYearControllers.add(TextEditingController(text: exp['year']));
      descriptionControllers
          .add(TextEditingController(text: exp['description']));
      achievementControllers
          .add(TextEditingController(text: exp['keyAchievements']));
    }

    skillCategoryControllers.clear();
    skillControllers.clear();
    for (var category in resumeData['skills']) {
      skillCategoryControllers
          .add(TextEditingController(text: category['title']));
      List<TextEditingController> categorySkills = [];
      for (var skill in category['skills']) {
        categorySkills.add(TextEditingController(text: skill));
      }
      skillControllers.add(categorySkills);
    }

    setState(() => _isLoading = false);
  }

  Future<void> _showTemplateSelectionPopup() async {
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Select Resume Template'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                _buildSelectableTemplate(
                  index: 1,
                  imagePath: 'assets/images/t1.jpg',
                  setState: setState,
                ),
                const SizedBox(height: 10),
                _buildSelectableTemplate(
                  index: 2,
                  imagePath: 'assets/images/resume1.jpg',
                  setState: setState,
                ),
                const SizedBox(height: 10),
                _buildSelectableTemplate(
                  index: 3,
                  imagePath: 'assets/images/t2.jpg',
                  setState: setState,
                ),
                const SizedBox(height: 10),
                _buildSelectableTemplate(
                  index: 4,
                  imagePath: 'assets/images/template1.jpg',
                  setState: setState,
                ),
                const SizedBox(height: 10),
                _buildSelectableTemplate(
                  index: 5,
                  imagePath: 'assets/images/template2.jpg',
                  setState: setState,
                ),
                const SizedBox(height: 10),
                _buildSelectableTemplate(
                  index: 6,
                  imagePath: 'assets/images/template3.jpg',
                  setState: setState,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _generatePDFWithTemplate(selectedTemplate);
              },
              child: const Text("Generate"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectableTemplate({
    required int index,
    required String imagePath,
    required void Function(void Function()) setState,
  }) {
    return GestureDetector(
      onTap: () => setState(() => selectedTemplate = index),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: selectedTemplate == index ? Colors.blue : Colors.transparent,
            width: 3,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: Image.asset(imagePath, height: 150),
        ),
      ),
    );
  }

  Future<void> _generatePDFWithTemplate(int templateNumber) async {
    if (_resumeData == null) return;

    _resumeData!['objective'] = objectiveController.text;
    _resumeData!['education'] = List.generate(degreeControllers.length, (i) {
      return {
        'degree': degreeControllers[i].text,
        'institute': instituteControllers[i].text,
        'year': yearControllers[i].text,
      };
    });

    _resumeData!['workExperience'] =
        List.generate(companyControllers.length, (i) {
      return {
        'company': companyControllers[i].text,
        'position': positionControllers[i].text,
        'year': workYearControllers[i].text,
        'description': descriptionControllers[i].text,
        'keyAchievements': achievementControllers[i].text,
      };
    });

    _resumeData!['skills'] =
        List.generate(skillCategoryControllers.length, (i) {
      return {
        'title': skillCategoryControllers[i].text,
        'skills': skillControllers[i].map((c) => c.text).toList(),
      };
    });

    Uint8List pdf;
    switch (templateNumber) {
      case 1:
        pdf = await ModernTemplate.createPDF(_resumeData!, widget.image);
        break;
      case 2:
        pdf = await TemplateProfessional.createPDF(_resumeData!, widget.image);
        break;
      case 3:
        pdf = await TemplateCreative.createPDF(_resumeData!, widget.image);
        break;
      case 4:
        pdf = await TemplateTwo.createPDF(_resumeData!, widget.image);
        break;
      case 5:
        pdf = await TemplateATS1.createPDF(_resumeData!, widget.image);
        break;
      case 6:
        pdf = await TemplateProfessional1.createPDF(_resumeData!, widget.image);
        break;
      case 7:
      default:
        pdf = await ModernTemplate.createPDF(_resumeData!, widget.image);
        break;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PDFViewerScreen(pdfData: pdf),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        style: GoogleFonts.poppins(),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _buildEditableSections() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Objective",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        _buildTextField(objectiveController, 'Objective'),
        const SizedBox(height: 20),
        Text("Education",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        ...List.generate(degreeControllers.length, (index) {
          return Column(
            children: [
              _buildTextField(degreeControllers[index], 'Degree'),
              _buildTextField(instituteControllers[index], 'Institute'),
              _buildTextField(yearControllers[index], 'Year'),
              const SizedBox(height: 10),
            ],
          );
        }),
        const SizedBox(height: 20),
        Text("Work Experience",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        ...List.generate(companyControllers.length, (index) {
          return Column(
            children: [
              _buildTextField(positionControllers[index], 'Position'),
              _buildTextField(companyControllers[index], 'Company'),
              _buildTextField(workYearControllers[index], 'Year'),
              _buildTextField(descriptionControllers[index], 'Description'),
              _buildTextField(
                  achievementControllers[index], 'Key Achievements'),
              const SizedBox(height: 10),
            ],
          );
        }),
        const SizedBox(height: 20),
        Text("Skills", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        ...List.generate(skillCategoryControllers.length, (categoryIndex) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(
                  skillCategoryControllers[categoryIndex], 'Category Title'),
              ...List.generate(skillControllers[categoryIndex].length,
                  (skillIndex) {
                return _buildTextField(
                    skillControllers[categoryIndex][skillIndex],
                    'Skill ${skillIndex + 1}');
              }),
              const SizedBox(height: 10),
            ],
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: Text("Preview Resume", style: GoogleFonts.poppins())),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage:
                        widget.image != null ? FileImage(widget.image!) : null,
                    child: widget.image == null
                        ? const Icon(Icons.camera_alt)
                        : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(nameController, 'Name'),
                  _buildTextField(emailController, 'Email'),
                  _buildTextField(contactController, 'Contact'),
                  _buildTextField(addressController, 'Address'),
                  _buildTextField(jobTitleController, 'Job Title'),
                  _buildTextField(professionController, 'Profession'),
                  const SizedBox(height: 16),
                  _buildEditableSections(),
                  const SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: _showTemplateSelectionPopup,
                      child: Text("Select Template & Generate",
                          style: GoogleFonts.poppins()),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../database/local_db.dart';

class PersonalDetailsScreen extends StatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  _PersonalDetailsScreenState createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends State<PersonalDetailsScreen> {
  File? _selectedImage;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _linkedinController = TextEditingController();

  int? userId;
  final themeColor = Color(0xFF6A11CB);

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final data = await LocalDatabase.getUser();
    if (data != null && data['id'] != null) {
      setState(() {
        userId = data['id'];
      });
      _loadUserData(data['id']);
    } else {
      _showCustomSnackBar("Error: User ID not found!", isError: true);
    }
  }

  Future<void> _loadUserData(int userId) async {
    final userData = await LocalDatabase.getPersonalDetails(userId);
    if (userData != null) {
      setState(() {
        _nameController.text = userData['name'] ?? '';
        _emailController.text = userData['email'] ?? '';
        _addressController.text = userData['address'] ?? '';
        _linkedinController.text = userData['linkedin_id'] ?? '';
        _contactController.text = userData['contact_no'] ?? '';
        if (userData['image'] != null) {
          _selectedImage = File(userData['image']);
        }
      });
    }
  }

  Future<void> _pickImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveUserData() async {
    if (userId == null) {
      _showCustomSnackBar("Error: User ID not found!", isError: true);
      return;
    }

    Map<String, dynamic> userData = {
      'id': userId,
      'name': _nameController.text,
      'email': _emailController.text,
      'contact_no': _contactController.text,
      'image': _selectedImage?.path,
      'address': _addressController.text,
      'linkedin_id': _linkedinController.text,
    };

    await LocalDatabase.savePersonalDetails(userData);
    _showCustomSnackBar("Details saved successfully!");
  }

  void _showCustomSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: isError ? Colors.red : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 90,
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage: _selectedImage != null
                      ? FileImage(_selectedImage!)
                      : null,
                  child: _selectedImage == null
                      ? Icon(Icons.camera_alt,
                          size: 40, color: Colors.grey.shade700)
                      : null,
                ),
              ),
              SizedBox(height: 20),
              _buildTextField("Name", _nameController),
              _buildTextField("Email", _emailController,
                  keyboardType: TextInputType.emailAddress),
              _buildTextField("Contact Number", _contactController,
                  keyboardType: TextInputType.phone),
              _buildTextField("Address", _addressController),
              _buildTextField("LinkedIn ID", _linkedinController),
              SizedBox(height: 30),
              ElevatedButton(
                onPressed: _saveUserData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  elevation: 4,
                  shadowColor: themeColor.withOpacity(0.4),
                ),
                child: Text(
                  "Save",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(labelText: label),
        style: GoogleFonts.poppins(),
      ),
    );
  }
}

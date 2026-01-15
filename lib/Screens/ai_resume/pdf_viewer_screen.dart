import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:typed_data';
import 'dart:io';
import 'package:intl/intl.dart';
import '../../database/local_db.dart'; // Assuming this is your db_helper file

class PDFViewerScreen extends StatelessWidget {
  final Uint8List pdfData;
  final String resumeName; // Add a name for the resume

  const PDFViewerScreen({
    super.key,
    required this.pdfData,
    this.resumeName = "AI_Generated_Resume", // Default name
  });

  Future<void> _savePDF(BuildContext context) async {
    try {
      // 1. Get current user ID
      final userData = await LocalDatabase.getUser();
      if (userData == null || userData['id'] == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error: User not logged in")),
        );
        return;
      }
      final userId = userData['id'] as int;

      // 2. Save to device storage
      final dir = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final fileName = 'resume_$timestamp.pdf';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(pdfData);

      // 3. Save record to database
      await LocalDatabase.savePdfRecord(
        userId: userId,
        filePath: file.path,
        originalName: resumeName,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Resume saved successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving resume: ${e.toString()}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Generated Resume"),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () => _savePDF(context),
          )
        ],
      ),
      body: SfPdfViewer.memory(pdfData),
    );
  }
}

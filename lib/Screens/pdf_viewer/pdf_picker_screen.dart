import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'pdf_viewer_screen.dart';

class PdfPickerScreen extends StatefulWidget {
  const PdfPickerScreen({super.key});

  @override
  _PdfPickerScreenState createState() => _PdfPickerScreenState();
}

class _PdfPickerScreenState extends State<PdfPickerScreen> {
  File? _pdfFile;

  Future<void> pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _pdfFile = File(result.files.single.path!);
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PdfViewerScreen(pdfPath: _pdfFile!.path),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Pick a PDF')),
      body: Center(
        child: ElevatedButton(
          onPressed: pickPdf,
          child: Text('Select PDF from Device'),
        ),
      ),
    );
  }
}

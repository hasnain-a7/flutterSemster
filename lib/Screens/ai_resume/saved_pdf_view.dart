import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'dart:io';
import 'dart:typed_data';

class PDFViewerScreen extends StatelessWidget {
  final String? pdfPath;
  final Uint8List? pdfData;
  final String pdfName;

  const PDFViewerScreen({
    super.key,
    this.pdfPath,
    this.pdfData,
    this.pdfName = "Resume",
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(pdfName),
      ),
      body: pdfPath != null
          ? SfPdfViewer.file(File(pdfPath!))
          : pdfData != null
              ? SfPdfViewer.memory(pdfData!)
              : Center(child: Text('No PDF to display')),
    );
  }
}

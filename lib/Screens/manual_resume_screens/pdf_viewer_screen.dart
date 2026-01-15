import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

class PdfViewerScreen extends StatelessWidget {
  final String name;
  final String email;
  final String contact;
  final String address;
  final String linkedinId;
  final String imagePath;
  final String objective;
  final List<String> skills;
  final List<Map<String, String>> education;
  final List<Map<String, String>> experience;

  const PdfViewerScreen({
    super.key,
    required this.name,
    required this.email,
    required this.contact,
    required this.address,
    required this.linkedinId,
    required this.imagePath,
    required this.objective,
    required this.skills,
    required this.education,
    required this.experience,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Resume PDF")),
      body: PdfPreview(
        build: (format) => _generatePdf(),
      ),
    );
  }

  Future<Uint8List> _generatePdf() async {
    final pdf = pw.Document();
    final baseColor = PdfColors.blueGrey900;
    final accentColor = PdfColors.blueGrey800;

    final headerStyle = pw.TextStyle(
      fontSize: 24,
      fontWeight: pw.FontWeight.bold,
      color: baseColor,
    );

    final sectionHeadingStyle = pw.TextStyle(
      fontSize: 14,
      fontWeight: pw.FontWeight.bold,
      color: accentColor,
    );

    final contentStyle = pw.TextStyle(
      fontSize: 10,
      color: PdfColors.black,
    );

    final bulletPointStyle = contentStyle.copyWith(
      fontWeight: pw.FontWeight.normal,
    );

    pdf.addPage(
      pw.Page(
        margin: pw.EdgeInsets.all(36),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Header Section
            pw.Center(
              child: pw.Column(
                children: [
                  pw.Text(name.toUpperCase(), style: headerStyle),
                  pw.SizedBox(height: 4),
                  pw.Text("Software Development",
                      style: contentStyle.copyWith(
                          fontWeight: pw.FontWeight.bold)),
                ],
              ),
            ),
            pw.SizedBox(height: 8),

            // Contact Information
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(contact, style: contentStyle),
                pw.Text(email, style: contentStyle),
                pw.Text(address, style: contentStyle),
              ],
            ),
            pw.Divider(),
            pw.SizedBox(height: 12),

            // Summary Section
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("SUMMARY", style: sectionHeadingStyle),
                pw.SizedBox(height: 6),
                pw.Text(objective, style: contentStyle),
              ],
            ),
            pw.SizedBox(height: 16),

            // Education Section
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("EDUCATION", style: sectionHeadingStyle),
                pw.SizedBox(height: 6),
                ...education.map((edu) => pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(edu['institution'] ?? '',
                            style: contentStyle.copyWith(
                                fontWeight: pw.FontWeight.bold)),
                        pw.Text("${edu['degree']} | ${edu['year']}",
                            style: contentStyle),
                        pw.SizedBox(height: 8),
                      ],
                    )),
              ],
            ),
            pw.SizedBox(height: 16),

            // Technical Skills Section
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("TECHNICAL SKILLS", style: sectionHeadingStyle),
                pw.SizedBox(height: 6),
                pw.Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: skills
                      .map((skill) => pw.Text(
                            "• $skill",
                            style: contentStyle,
                          ))
                      .toList(),
                ),
              ],
            ),
            pw.SizedBox(height: 16),

            // Experience Section
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("WORK EXPERIENCE", style: sectionHeadingStyle),
                pw.SizedBox(height: 6),
                ...experience.map((exp) => pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(exp['position'] ?? '',
                            style: contentStyle.copyWith(
                                fontWeight: pw.FontWeight.bold)),
                        pw.Text("${exp['company']} | ${exp['duration']}",
                            style: contentStyle.copyWith(
                                color: PdfColors.grey600)),
                        pw.SizedBox(height: 4),
                        ...(exp['description']?.split('\n') ?? [])
                            .map((bullet) => pw.Padding(
                                  padding: pw.EdgeInsets.only(left: 8),
                                  child: pw.Text("• $bullet",
                                      style: bulletPointStyle),
                                )),
                        pw.SizedBox(height: 12),
                      ],
                    )),
              ],
            ),

            // Certifications Section
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("CERTIFICATIONS", style: sectionHeadingStyle),
                pw.SizedBox(height: 6),
                pw.Text("• Certified Web Professional-Web Developer",
                    style: contentStyle),
                pw.Text("• Java Development Certified Professional",
                    style: contentStyle),
              ],
            ),
          ],
        ),
      ),
    );

    return pdf.save();
  }
}

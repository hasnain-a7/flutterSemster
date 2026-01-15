import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class TemplateTwo {
  static Future<Uint8List> createPDF(
      Map<String, dynamic> data, File? image) async {
    final pdf = pw.Document();

    final profileImage =
        image != null ? pw.MemoryImage(await image.readAsBytes()) : null;

    final baseStyle = pw.TextStyle(fontSize: 10, color: PdfColors.black);
    // final headingStyle = pw.TextStyle(
    //   fontSize: 14,
    //   fontWeight: pw.FontWeight.bold,
    //   color: PdfColors.black,
    // );
    final subHeadingStyle = pw.TextStyle(
      fontSize: 12,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.black,
    );

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          margin: pw.EdgeInsets.all(20),
        ),
        build: (context) => [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Left Sidebar
              pw.Container(
                width: 160,
                color: PdfColors.grey300,
                padding: pw.EdgeInsets.all(10),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    if (profileImage != null)
                      pw.Container(
                        width: 80,
                        height: 80,
                        margin: pw.EdgeInsets.only(bottom: 10),
                        decoration: pw.BoxDecoration(
                          shape: pw.BoxShape.circle,
                          image: pw.DecorationImage(
                            image: profileImage,
                            fit: pw.BoxFit.cover,
                          ),
                        ),
                      ),
                    pw.Text(data['name'] ?? '',
                        style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.black)),
                    pw.SizedBox(height: 6),
                    pw.Text(data['jobTitle'] ?? '',
                        style: pw.TextStyle(fontSize: 10)),
                    pw.Divider(),
                    pw.Text('Contact', style: subHeadingStyle),
                    pw.SizedBox(height: 4),
                    pw.Text(data['email'] ?? '', style: baseStyle),
                    pw.Text(data['contact'] ?? '', style: baseStyle),
                    pw.Text(data['address'] ?? '', style: baseStyle),
                    if (data['linkedin'] != null &&
                        data['linkedin'].toString().isNotEmpty)
                      pw.Text('LinkedIn:\n${data['linkedin']}',
                          style: baseStyle),
                    pw.SizedBox(height: 12),
                    pw.Text('Skills', style: subHeadingStyle),
                    pw.SizedBox(height: 6),
                    if (data['skills'] != null)
                      ...List<pw.Widget>.from(
                        data['skills'].map<pw.Widget>((category) => pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(category['title'],
                                    style: pw.TextStyle(
                                        fontSize: 10,
                                        fontWeight: pw.FontWeight.bold)),
                                pw.Wrap(
                                  spacing: 4,
                                  runSpacing: 4,
                                  children: [
                                    for (var skill in category['skills'])
                                      pw.Text("• $skill", style: baseStyle),
                                  ],
                                ),
                                pw.SizedBox(height: 6),
                              ],
                            )),
                      ),
                  ],
                ),
              ),

              pw.SizedBox(width: 12),

              // Main Content Area
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Objective', style: subHeadingStyle),
                    pw.Divider(),
                    pw.Text(data['objective'] ?? '', style: baseStyle),
                    pw.SizedBox(height: 12),

                    // Education
                    pw.Text("Education", style: subHeadingStyle),
                    pw.Divider(),
                    if (data['education'] != null)
                      ...List<pw.Widget>.from(
                        data['education'].map<pw.Widget>((edu) => pw.Padding(
                              padding: pw.EdgeInsets.only(bottom: 8),
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Text("${edu['degree'] ?? ''}",
                                      style: pw.TextStyle(
                                          fontSize: 11,
                                          fontWeight: pw.FontWeight.bold)),
                                  pw.Text(
                                      "${edu['institute'] ?? ''} | ${edu['year'] ?? ''}",
                                      style: baseStyle),
                                ],
                              ),
                            )),
                      ),

                    pw.SizedBox(height: 12),

                    // Work Experience
                    pw.Text("Work Experience", style: subHeadingStyle),
                    pw.Divider(),
                    if (data['workExperience'] != null)
                      ...List<pw.Widget>.from(
                        data['workExperience'].map<pw.Widget>((exp) =>
                            pw.Padding(
                              padding: pw.EdgeInsets.only(bottom: 8),
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Text("${exp['position'] ?? ''}",
                                      style: pw.TextStyle(
                                          fontSize: 11,
                                          fontWeight: pw.FontWeight.bold)),
                                  pw.Text(
                                      "${exp['company'] ?? ''} | ${exp['year'] ?? ''}",
                                      style: baseStyle),
                                  if (exp['description'] != null &&
                                      exp['description'].toString().isNotEmpty)
                                    pw.Text(
                                        "Description: ${exp['description']}",
                                        style: baseStyle),
                                  if (exp['keyAchievements'] != null &&
                                      exp['keyAchievements']
                                          .toString()
                                          .isNotEmpty)
                                    pw.Text(
                                        "Achievements: ${exp['keyAchievements']}",
                                        style: baseStyle),
                                ],
                              ),
                            )),
                      ),

                    pw.SizedBox(height: 12),

                    // Projects
                    if (data['projects'] != null &&
                        data['projects'].isNotEmpty) ...[
                      pw.Text("Projects", style: subHeadingStyle),
                      pw.Divider(),
                      ...List<pw.Widget>.from(
                        data['projects'].map<pw.Widget>((project) => pw.Padding(
                              padding: pw.EdgeInsets.only(bottom: 8),
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Text(project['title'] ?? '',
                                      style: pw.TextStyle(
                                          fontWeight: pw.FontWeight.bold)),
                                  pw.Text(project['description'] ?? '',
                                      style: baseStyle),
                                ],
                              ),
                            )),
                      ),
                    ]
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return pdf.save();
  }
}

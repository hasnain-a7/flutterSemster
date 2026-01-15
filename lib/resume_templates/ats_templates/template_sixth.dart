import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class ModernTemplate {
  static Future<Uint8List> createPDF(
      Map<String, dynamic> data, File? image) async {
    final pdf = pw.Document();

    final profileImage =
        image != null ? pw.MemoryImage(await image.readAsBytes()) : null;

    final titleStyle = pw.TextStyle(
      fontSize: 18,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.indigo800,
    );

    final subtitleStyle = pw.TextStyle(
      fontSize: 12,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.indigo600,
    );

    final contentStyle = pw.TextStyle(
      fontSize: 10,
      color: PdfColors.grey800,
    );

    pw.Container sectionHeader(String title) => pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 6, top: 12),
          child: pw.Text(title.toUpperCase(), style: subtitleStyle),
        );

    pw.Bullet bullet(String text) => pw.Bullet(
          text: text,
          style: contentStyle,
          bulletColor: PdfColors.indigo600,
        );

    pdf.addPage(
      pw.Page(
        pageTheme: pw.PageTheme(
          margin: pw.EdgeInsets.all(20),
        ),
        build: (context) => pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Left Sidebar
            pw.Container(
              width: 140,
              color: PdfColors.indigo50,
              padding: pw.EdgeInsets.all(12),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  if (profileImage != null)
                    pw.Container(
                      width: 80,
                      height: 80,
                      decoration: pw.BoxDecoration(
                        shape: pw.BoxShape.circle,
                        image: pw.DecorationImage(
                          image: profileImage,
                          fit: pw.BoxFit.cover,
                        ),
                      ),
                    ),
                  pw.SizedBox(height: 12),
                  pw.Text(data['name'] ?? '',
                      style: titleStyle.copyWith(fontSize: 16),
                      textAlign: pw.TextAlign.center),
                  pw.SizedBox(height: 4),
                  pw.Text(data['jobTitle'] ?? '',
                      style: contentStyle.copyWith(
                          fontSize: 9, fontStyle: pw.FontStyle.italic),
                      textAlign: pw.TextAlign.center),
                  pw.SizedBox(height: 10),
                  pw.Divider(),
                  pw.Text('Contact Info', style: subtitleStyle),
                  pw.SizedBox(height: 6),
                  pw.Text(data['email'] ?? '', style: contentStyle),
                  pw.Text(data['contact'] ?? '', style: contentStyle),
                  pw.Text(data['address'] ?? '', style: contentStyle),
                  if (data['linkedin'] != null &&
                      data['linkedin'].toString().isNotEmpty)
                    pw.Text(data['linkedin'], style: contentStyle),
                ],
              ),
            ),

            // Right Main Content
            pw.Expanded(
              child: pw.Container(
                padding: pw.EdgeInsets.symmetric(horizontal: 16),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // Objective
                    sectionHeader("Objective"),
                    pw.Text(data['objective'] ?? '', style: contentStyle),

                    // Experience
                    if (data['workExperience'] != null &&
                        data['workExperience'].isNotEmpty) ...[
                      sectionHeader("Work Experience"),
                      ...data['workExperience'].map<pw.Widget>((exp) {
                        return pw.Container(
                          margin: pw.EdgeInsets.only(bottom: 8),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(exp['position'] ?? '',
                                  style: subtitleStyle),
                              pw.Text(
                                  "${exp['company'] ?? ''} | ${exp['year'] ?? ''}",
                                  style: contentStyle),
                              if (exp['description'] != null)
                                bullet(exp['description']),
                              if (exp['keyAchievements'] != null)
                                bullet(exp['keyAchievements']),
                            ],
                          ),
                        );
                      }).toList(),
                    ],

                    // Education
                    if (data['education'] != null &&
                        data['education'].isNotEmpty) ...[
                      sectionHeader("Education"),
                      ...data['education'].map<pw.Widget>((edu) {
                        return pw.Container(
                          margin: pw.EdgeInsets.only(bottom: 6),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(edu['degree'] ?? '',
                                  style: subtitleStyle),
                              pw.Text("${edu['institute']} | ${edu['year']}",
                                  style: contentStyle),
                            ],
                          ),
                        );
                      }).toList(),
                    ],

                    // Skills
                    if (data['skills'] != null &&
                        data['skills'].isNotEmpty) ...[
                      sectionHeader("Skills"),
                      ...data['skills'].map<pw.Widget>((cat) {
                        return pw.Container(
                          margin: pw.EdgeInsets.only(bottom: 6),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(cat['title'], style: subtitleStyle),
                              pw.Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  for (var skill in cat['skills'])
                                    pw.Container(
                                      padding: pw.EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: pw.BoxDecoration(
                                        color: PdfColors.indigo100,
                                        borderRadius:
                                            pw.BorderRadius.circular(4),
                                      ),
                                      child: pw.Text(skill,
                                          style: contentStyle.copyWith(
                                              fontSize: 9)),
                                    )
                                ],
                              )
                            ],
                          ),
                        );
                      }).toList(),
                    ],

                    // Projects
                    if (data['projects'] != null &&
                        data['projects'].isNotEmpty) ...[
                      sectionHeader("Projects"),
                      ...data['projects'].map<pw.Widget>((project) {
                        return pw.Container(
                          margin: pw.EdgeInsets.only(bottom: 8),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(project['title'] ?? '',
                                  style: subtitleStyle),
                              pw.Text(project['description'] ?? '',
                                  style: contentStyle),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return pdf.save();
  }
}

import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class TemplateCreative {
  static Future<Uint8List> createPDF(
    Map<String, dynamic> data,
    File? image,
  ) async {
    final pdf = pw.Document();
    final profileImage =
        image != null ? pw.MemoryImage(await image.readAsBytes()) : null;

    // Define color palette
    final PdfColor primary = PdfColors.indigo800;
    final PdfColor secondary = PdfColors.grey600;
    final PdfColor bgAccent = PdfColor.fromInt(0xFFEDF2FF);

    // Text styles
    final nameStyle = pw.TextStyle(
      fontSize: 28,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.white,
    );
    final titleStyle = pw.TextStyle(
      fontSize: 14,
      fontStyle: pw.FontStyle.italic,
      color: PdfColors.white,
    );
    final headerText = pw.TextStyle(
      fontSize: 12,
      fontWeight: pw.FontWeight.bold,
      color: primary,
    );
    final normalText = pw.TextStyle(
      fontSize: 10,
      color: PdfColors.black,
      height: 1.2,
    );

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(margin: pw.EdgeInsets.all(24)),
        build: (context) => [
          // Header Banner
          pw.Stack(
            overflow: pw.Overflow.visible,
            children: [
              pw.Container(
                width: double.infinity,
                height: 80,
                decoration: pw.BoxDecoration(color: primary),
                padding: pw.EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Text(data['name'] ?? '', style: nameStyle),
                    pw.SizedBox(height: 4),
                    pw.Text(data['jobTitle'] ?? '', style: titleStyle),
                  ],
                ),
              ),
              if (profileImage != null)
                pw.Positioned(
                  top: 40,
                  right: 24,
                  child: pw.Container(
                    width: 80,
                    height: 80,
                    decoration: pw.BoxDecoration(
                      shape: pw.BoxShape.circle,
                      image: pw.DecorationImage(
                        image: profileImage,
                        fit: pw.BoxFit.cover,
                      ),
                      border: pw.Border.all(color: PdfColors.white, width: 3),
                    ),
                  ),
                ),
            ],
          ),

          pw.SizedBox(height: 16),

          // Two-column layout
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Left Sidebar
              pw.Container(
                width: 160,
                color: bgAccent,
                padding: pw.EdgeInsets.all(12),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Contact', style: headerText),
                    pw.Divider(color: secondary),
                    if (data['email'] != null)
                      pw.Text('✉ ${data['email']}', style: normalText),
                    if (data['contact'] != null)
                      pw.Text('☎ ${data['contact']}', style: normalText),
                    if (data['address'] != null)
                      pw.Text('📍 ${data['address']}', style: normalText),
                    if (data['linkedin'] != null &&
                        data['linkedin'].toString().isNotEmpty)
                      pw.Text('🔗 ${data['linkedin']}', style: normalText),
                    pw.SizedBox(height: 12),
                    pw.Text('Skills', style: headerText),
                    pw.Divider(color: secondary),
                    if (data['skills'] != null)
                      ...List<pw.Widget>.from(
                        data['skills'].map<pw.Widget>((cat) {
                          return pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(cat['title'] ?? '',
                                  style: normalText.copyWith(
                                      fontWeight: pw.FontWeight.bold)),
                              pw.Wrap(
                                spacing: 4,
                                runSpacing: 4,
                                children: [
                                  for (var skill in cat['skills'])
                                    pw.Container(
                                      padding: pw.EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: pw.BoxDecoration(
                                        color: primary,
                                        borderRadius:
                                            pw.BorderRadius.circular(4),
                                      ),
                                      child: pw.Text(
                                        skill,
                                        style: normalText.copyWith(
                                            color: PdfColors.white,
                                            fontSize: 9),
                                      ),
                                    ),
                                ],
                              ),
                              pw.SizedBox(height: 6),
                            ],
                          );
                        }),
                      ),
                  ],
                ),
              ),

              pw.SizedBox(width: 16),

              // Main Content
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // Objective
                    pw.Container(
                      padding: pw.EdgeInsets.only(bottom: 4),
                      decoration: pw.BoxDecoration(
                        border: pw.Border(
                            left: pw.BorderSide(color: primary, width: 4)),
                      ),
                      child: pw.Padding(
                        padding: pw.EdgeInsets.only(left: 8),
                        child: pw.Text('Objective', style: headerText),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(data['objective'] ?? '', style: normalText),

                    pw.SizedBox(height: 12),

                    // Education
                    pw.Container(
                      padding: pw.EdgeInsets.only(bottom: 4),
                      decoration: pw.BoxDecoration(
                        border: pw.Border(
                            left: pw.BorderSide(color: primary, width: 4)),
                      ),
                      child: pw.Padding(
                        padding: pw.EdgeInsets.only(left: 8),
                        child: pw.Text('Education', style: headerText),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    if (data['education'] != null)
                      ...List<pw.Widget>.from(
                        data['education'].map<pw.Widget>((edu) => pw.Padding(
                              padding: pw.EdgeInsets.only(bottom: 6),
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Text(edu['degree'] ?? '',
                                      style: normalText.copyWith(
                                          fontWeight: pw.FontWeight.bold)),
                                  pw.Text(
                                      '${edu['institute'] ?? ''} • ${edu['year'] ?? ''}',
                                      style: normalText),
                                ],
                              ),
                            )),
                      ),

                    pw.SizedBox(height: 12),

                    // Experience
                    pw.Container(
                      padding: pw.EdgeInsets.only(bottom: 4),
                      decoration: pw.BoxDecoration(
                        border: pw.Border(
                            left: pw.BorderSide(color: primary, width: 4)),
                      ),
                      child: pw.Padding(
                        padding: pw.EdgeInsets.only(left: 8),
                        child: pw.Text('Experience', style: headerText),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    if (data['workExperience'] != null)
                      ...List<pw.Widget>.from(
                        data['workExperience'].map<pw.Widget>((exp) =>
                            pw.Padding(
                              padding: pw.EdgeInsets.only(bottom: 8),
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Text(exp['position'] ?? '',
                                      style: normalText.copyWith(
                                          fontWeight: pw.FontWeight.bold)),
                                  pw.Text(
                                      '${exp['company'] ?? ''} • ${exp['year'] ?? ''}',
                                      style: normalText),
                                  if (exp['description'] != null &&
                                      exp['description'].toString().isNotEmpty)
                                    pw.Bullet(
                                        text: exp['description'],
                                        style: normalText),
                                  if (exp['keyAchievements'] != null &&
                                      exp['keyAchievements']
                                          .toString()
                                          .isNotEmpty)
                                    pw.Bullet(
                                        text: exp['keyAchievements'],
                                        style: normalText),
                                ],
                              ),
                            )),
                      ),

                    pw.SizedBox(height: 12),

                    // Projects
                    if (data['projects'] != null &&
                        data['projects'].isNotEmpty) ...[
                      pw.Container(
                        padding: pw.EdgeInsets.only(bottom: 4),
                        decoration: pw.BoxDecoration(
                          border: pw.Border(
                              left: pw.BorderSide(color: primary, width: 4)),
                        ),
                        child: pw.Padding(
                          padding: pw.EdgeInsets.only(left: 8),
                          child: pw.Text('Projects', style: headerText),
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      ...List<pw.Widget>.from(
                        data['projects'].map<pw.Widget>((proj) => pw.Padding(
                              padding: pw.EdgeInsets.only(bottom: 8),
                              child: pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Text(proj['title'] ?? '',
                                      style: normalText.copyWith(
                                          fontWeight: pw.FontWeight.bold)),
                                  pw.Text(proj['description'] ?? '',
                                      style: normalText),
                                ],
                              ),
                            )),
                      ),
                    ],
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

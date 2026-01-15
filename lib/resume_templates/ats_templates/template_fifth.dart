import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class TemplateProfessional1 {
  static Future<Uint8List> createPDF(
      Map<String, dynamic> data, File? image) async {
    final pdf = pw.Document();

    final profileImage =
        image != null ? pw.MemoryImage(await image.readAsBytes()) : null;

    final baseStyle = pw.TextStyle(fontSize: 10, color: PdfColors.grey800);
    final headerStyle = pw.TextStyle(
        fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900);
    final subHeader = pw.TextStyle(
        fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.blue800);
    final sectionTitleStyle = pw.TextStyle(
        fontSize: 14,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.indigo800);

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(margin: pw.EdgeInsets.all(24)),
        build: (context) => [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Left Sidebar
              pw.Container(
                width: 150,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    if (profileImage != null)
                      pw.Container(
                        width: 100,
                        height: 100,
                        margin: pw.EdgeInsets.only(bottom: 16),
                        decoration: pw.BoxDecoration(
                          shape: pw.BoxShape.circle,
                          image: pw.DecorationImage(
                            image: profileImage,
                            fit: pw.BoxFit.cover,
                          ),
                          border: pw.Border.all(color: PdfColors.indigo900),
                        ),
                      ),
                    pw.Text(data['name'] ?? '', style: headerStyle),
                    pw.SizedBox(height: 4),
                    pw.Text(data['jobTitle'] ?? '', style: baseStyle),
                    pw.SizedBox(height: 12),
                    pw.Text("Contact", style: subHeader),
                    pw.Divider(color: PdfColors.grey400),
                    pw.Text(data['email'] ?? '', style: baseStyle),
                    pw.Text(data['contact'] ?? '', style: baseStyle),
                    pw.Text(data['address'] ?? '', style: baseStyle),
                    if (data['linkedin'] != null &&
                        data['linkedin'].toString().isNotEmpty)
                      pw.Text('LinkedIn: ${data['linkedin']}',
                          style: baseStyle),
                    pw.SizedBox(height: 16),
                    pw.Text("Skills", style: subHeader),
                    pw.Divider(color: PdfColors.grey400),
                    if (data['skills'] != null)
                      ...List<pw.Widget>.from(
                        data['skills'].map<pw.Widget>((cat) {
                          return pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(cat['title'],
                                  style: baseStyle.copyWith(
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
                                        color: PdfColors.indigo50,
                                        borderRadius:
                                            pw.BorderRadius.circular(3),
                                      ),
                                      child: pw.Text(skill,
                                          style:
                                              baseStyle.copyWith(fontSize: 9)),
                                    )
                                ],
                              ),
                              pw.SizedBox(height: 8),
                            ],
                          );
                        }),
                      ),
                  ],
                ),
              ),
              pw.SizedBox(width: 20),

              // Right Section
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text("Objective", style: sectionTitleStyle),
                    pw.SizedBox(height: 4),
                    pw.Text(data['objective'] ?? '', style: baseStyle),
                    pw.SizedBox(height: 12),
                    pw.Text("Education", style: sectionTitleStyle),
                    pw.SizedBox(height: 6),
                    if (data['education'] != null)
                      ...List<pw.Widget>.from(data['education'].map<pw.Widget>(
                        (edu) => pw.Container(
                          margin: pw.EdgeInsets.only(bottom: 6),
                          child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text("${edu['degree'] ?? ''}",
                                    style: baseStyle.copyWith(
                                        fontWeight: pw.FontWeight.bold)),
                                pw.Text(
                                    "${edu['institute'] ?? ''} | ${edu['year'] ?? ''}",
                                    style: baseStyle),
                              ]),
                        ),
                      )),
                    pw.SizedBox(height: 12),
                    pw.Text("Work Experience", style: sectionTitleStyle),
                    pw.SizedBox(height: 6),
                    if (data['workExperience'] != null)
                      ...List<pw.Widget>.from(data['workExperience']
                          .map<pw.Widget>((exp) => pw.Container(
                                margin: pw.EdgeInsets.only(bottom: 8),
                                child: pw.Column(
                                    crossAxisAlignment:
                                        pw.CrossAxisAlignment.start,
                                    children: [
                                      pw.Text(exp['position'] ?? '',
                                          style: baseStyle.copyWith(
                                              fontWeight: pw.FontWeight.bold)),
                                      pw.Text(
                                          "${exp['company'] ?? ''} | ${exp['year'] ?? ''}",
                                          style: baseStyle),
                                      if (exp['description'] != null)
                                        pw.Text("• ${exp['description']}",
                                            style: baseStyle),
                                      if (exp['keyAchievements'] != null)
                                        pw.Text("• ${exp['keyAchievements']}",
                                            style: baseStyle),
                                    ]),
                              ))),
                    pw.SizedBox(height: 12),
                    if (data['projects'] != null &&
                        data['projects'].isNotEmpty) ...[
                      pw.Text("Projects", style: sectionTitleStyle),
                      pw.SizedBox(height: 6),
                      ...List<pw.Widget>.from(data['projects'].map<pw.Widget>(
                        (project) => pw.Container(
                          margin: pw.EdgeInsets.only(bottom: 6),
                          child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(project['title'] ?? '',
                                    style: baseStyle.copyWith(
                                        fontWeight: pw.FontWeight.bold)),
                                pw.Text(project['description'] ?? '',
                                    style: baseStyle),
                              ]),
                        ),
                      )),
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

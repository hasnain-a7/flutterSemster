import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class TemplateProfessional {
  static Future<Uint8List> createPDF(
      Map<String, dynamic> data, File? image) async {
    final pdf = pw.Document();

    final profileImage =
        image != null ? pw.MemoryImage(await image.readAsBytes()) : null;

    final baseStyle = pw.TextStyle(fontSize: 10, color: PdfColors.black);
    final headingStyle = pw.TextStyle(
      fontSize: 22,
      fontWeight: pw.FontWeight.bold,
      fontStyle: pw.FontStyle.italic,
      color: PdfColors.indigo900,
    );
    final subHeadingStyle = pw.TextStyle(
      fontSize: 14,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.indigo700,
    );

    pw.Container sectionTitle(String title) => pw.Container(
          margin: const pw.EdgeInsets.only(top: 16, bottom: 4),
          child: pw.Text(title, style: subHeadingStyle),
        );

    final divider = pw.Divider(thickness: 1, color: PdfColors.grey300);

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(margin: pw.EdgeInsets.all(32)),
        build: (context) => [
          // Header with Image and Name
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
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
                    boxShadow: [
                      pw.BoxShadow(
                        blurRadius: 4,
                        color: PdfColors.grey400,
                      ),
                    ],
                  ),
                ),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(data['name'] ?? '', style: headingStyle),
                    pw.SizedBox(height: 4),
                    pw.Text(data['jobTitle'] ?? '',
                        style: baseStyle.copyWith(fontSize: 11)),
                    pw.Text(data['email'] ?? '', style: baseStyle),
                    pw.Text(data['contact'] ?? '', style: baseStyle),
                    pw.Text(data['address'] ?? '', style: baseStyle),
                    if (data['linkedin'] != null &&
                        data['linkedin'].toString().isNotEmpty)
                      pw.Text('LinkedIn: ${data['linkedin']}',
                          style: baseStyle),
                  ],
                ),
              )
            ],
          ),

          divider,

          // Objective
          sectionTitle("Objective"),
          pw.Text(data['objective'] ?? '', style: baseStyle),

          // Education
          sectionTitle("Education"),
          if (data['education'] != null)
            ...List<pw.Widget>.from(
              data['education'].map<pw.Widget>((edu) => pw.Container(
                    margin: pw.EdgeInsets.only(bottom: 6),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("${edu['degree'] ?? ''}",
                            style: baseStyle.copyWith(
                                fontSize: 11, fontWeight: pw.FontWeight.bold)),
                        pw.Text(
                            "${edu['institute'] ?? ''} | ${edu['year'] ?? ''}",
                            style: baseStyle),
                      ],
                    ),
                  )),
            ),

          // Work Experience
          sectionTitle("Work Experience"),
          if (data['workExperience'] != null)
            ...List<pw.Widget>.from(
              data['workExperience'].map<pw.Widget>((exp) => pw.Container(
                    margin: pw.EdgeInsets.only(bottom: 8),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(exp['position'] ?? '',
                            style: baseStyle.copyWith(
                                fontWeight: pw.FontWeight.bold, fontSize: 11)),
                        pw.Text(
                            "${exp['company'] ?? ''} | ${exp['year'] ?? ''}",
                            style: baseStyle),
                        if (exp['description'] != null &&
                            exp['description'].toString().isNotEmpty)
                          pw.Text("• ${exp['description']}", style: baseStyle),
                        if (exp['keyAchievements'] != null &&
                            exp['keyAchievements'].toString().isNotEmpty)
                          pw.Text("• ${exp['keyAchievements']}",
                              style: baseStyle),
                      ],
                    ),
                  )),
            ),

          // Skills
          sectionTitle("Skills"),
          if (data['skills'] != null)
            ...List<pw.Widget>.from(
              data['skills'].map<pw.Widget>((category) {
                return pw.Container(
                  margin: pw.EdgeInsets.only(bottom: 6),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(category['title'],
                          style: baseStyle.copyWith(
                              fontWeight: pw.FontWeight.bold)),
                      pw.Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (var skill in category['skills'])
                            pw.Container(
                              padding: pw.EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: pw.BoxDecoration(
                                color: PdfColors.indigo50,
                                borderRadius:
                                    pw.BorderRadius.all(pw.Radius.circular(4)),
                              ),
                              child: pw.Text(skill,
                                  style: baseStyle.copyWith(fontSize: 9)),
                            ),
                        ],
                      )
                    ],
                  ),
                );
              }),
            ),

          // Projects
          if (data['projects'] != null && data['projects'].isNotEmpty) ...[
            sectionTitle("Projects"),
            ...List<pw.Widget>.from(
              data['projects'].map<pw.Widget>((project) => pw.Container(
                    margin: pw.EdgeInsets.only(bottom: 8),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(project['title'] ?? '',
                            style: baseStyle.copyWith(
                                fontWeight: pw.FontWeight.bold)),
                        pw.Text(project['description'] ?? '', style: baseStyle),
                      ],
                    ),
                  )),
            ),
          ],
        ],
      ),
    );

    return pdf.save();
  }
}

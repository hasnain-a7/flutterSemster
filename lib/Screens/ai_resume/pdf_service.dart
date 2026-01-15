// import 'dart:io';
// import 'dart:typed_data';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:pdf/pdf.dart';

// class PDFService {
//   Future<Uint8List> createPDF(Map<String, dynamic> data, File? image) async {
//     final pdf = pw.Document();

//     final profileImage =
//         image != null ? pw.MemoryImage(await image.readAsBytes()) : null;

//     final baseColor = PdfColors.blueGrey900;
//     final accentColor = PdfColors.blueGrey100;
//     final headingStyle = pw.TextStyle(
//       fontSize: 14,
//       fontWeight: pw.FontWeight.bold,
//       color: baseColor,
//     );

//     final contentStyle = pw.TextStyle(
//       fontSize: 10,
//       color: PdfColors.black,
//     );

//     pdf.addPage(
//       pw.MultiPage(
//         pageTheme: pw.PageTheme(
//           margin: pw.EdgeInsets.all(24),
//           buildBackground: (context) => pw.FullPage(
//             ignoreMargins: true,
//             child: pw.Container(color: PdfColors.white),
//           ),
//         ),
//         build: (context) => [
//           pw.Row(
//             crossAxisAlignment: pw.CrossAxisAlignment.start,
//             children: [
//               // LEFT SIDEBAR
//               pw.Container(
//                 width: 150,
//                 padding: pw.EdgeInsets.all(12),
//                 color: accentColor,
//                 child: pw.Column(
//                   crossAxisAlignment: pw.CrossAxisAlignment.center,
//                   children: [
//                     if (profileImage != null)
//                       pw.Container(
//                         width: 80,
//                         height: 80,
//                         decoration: pw.BoxDecoration(
//                           shape: pw.BoxShape.circle,
//                           image: pw.DecorationImage(
//                             image: profileImage,
//                             fit: pw.BoxFit.cover,
//                           ),
//                         ),
//                       ),
//                     pw.SizedBox(height: 12),
//                     pw.Text(data['name'] ?? '',
//                         textAlign: pw.TextAlign.center,
//                         style: pw.TextStyle(
//                           fontSize: 14,
//                           fontWeight: pw.FontWeight.bold,
//                           color: baseColor,
//                         )),
//                     pw.SizedBox(height: 10),
//                     pw.Divider(),
//                     pw.Text("Contact",
//                         style: headingStyle.copyWith(fontSize: 12)),
//                     pw.SizedBox(height: 6),
//                     pw.Text(data['email'] ?? '', style: contentStyle),
//                     pw.Text(data['contact'] ?? '', style: contentStyle),
//                     pw.Text(data['address'] ?? '', style: contentStyle),
//                     pw.SizedBox(height: 10),
//                     pw.Divider(),
//                     pw.Text("Skills",
//                         style: headingStyle.copyWith(fontSize: 12)),
//                     pw.SizedBox(height: 6),
//                     if (data['skills'] != null)
//                       pw.Column(
//                         crossAxisAlignment: pw.CrossAxisAlignment.start,
//                         children: [
//                           pw.Text("Skills", style: headingStyle),
//                           pw.SizedBox(height: 6),
//                           ...List<pw.Widget>.from(
//                             data['skills'].map<pw.Widget>((category) {
//                               return pw.Column(
//                                 crossAxisAlignment: pw.CrossAxisAlignment.start,
//                                 children: [
//                                   pw.Text(category['title'],
//                                       style:
//                                           headingStyle.copyWith(fontSize: 12)),
//                                   pw.SizedBox(height: 4),
//                                   pw.Wrap(
//                                     spacing: 4,
//                                     runSpacing: 4,
//                                     children: [
//                                       for (var skill in category['skills'])
//                                         pw.Container(
//                                           padding: pw.EdgeInsets.symmetric(
//                                               horizontal: 6, vertical: 3),
//                                           decoration: pw.BoxDecoration(
//                                             color: PdfColors.grey400,
//                                             borderRadius:
//                                                 pw.BorderRadius.circular(4),
//                                           ),
//                                           child: pw.Text(skill.toString(),
//                                               style: pw.TextStyle(
//                                                   fontSize: 9,
//                                                   color: PdfColors.black)),
//                                         ),
//                                     ],
//                                   ),
//                                   pw.SizedBox(height: 8),
//                                 ],
//                               );
//                             }),
//                           ),
//                         ],
//                       ),
//                   ],
//                 ),
//               ),

//               pw.SizedBox(width: 20),

//               // MAIN CONTENT SECTION
//               pw.Expanded(
//                 child: pw.Column(
//                   crossAxisAlignment: pw.CrossAxisAlignment.start,
//                   children: [
//                     // Objective
//                     pw.Text("Objective", style: headingStyle),
//                     pw.SizedBox(height: 4),
//                     pw.Text(data['objective'] ?? '', style: contentStyle),
//                     pw.SizedBox(height: 12),

//                     // Education
//                     pw.Text("Education", style: headingStyle),
//                     pw.SizedBox(height: 6),
//                     if (data['education'] != null)
//                       ...List<pw.Widget>.from(
//                         data['education'].map<pw.Widget>((edu) => pw.Column(
//                               crossAxisAlignment: pw.CrossAxisAlignment.start,
//                               children: [
//                                 pw.Text(edu['degree'] ?? '',
//                                     style: pw.TextStyle(
//                                         fontWeight: pw.FontWeight.bold,
//                                         fontSize: 11)),
//                                 pw.Text(
//                                   "${edu['institute'] ?? ''} | ${edu['year'] ?? ''}",
//                                   style: contentStyle,
//                                 ),
//                                 pw.SizedBox(height: 8),
//                               ],
//                             )),
//                       ),

//                     pw.SizedBox(height: 12),

//                     // Experience
//                     pw.Text("Work Experience", style: headingStyle),
//                     pw.SizedBox(height: 6),
//                     if (data['workExperience'] != null)
//                       ...List<pw.Widget>.from(
//                         data['workExperience']
//                             .map<pw.Widget>((exp) => pw.Column(
//                                   crossAxisAlignment:
//                                       pw.CrossAxisAlignment.start,
//                                   children: [
//                                     pw.Text(exp['position'] ?? '',
//                                         style: pw.TextStyle(
//                                             fontWeight: pw.FontWeight.bold,
//                                             fontSize: 11)),
//                                     pw.Text(
//                                       "${exp['company'] ?? ''} | ${exp['year'] ?? ''}",
//                                       style: contentStyle.copyWith(
//                                           color: PdfColors.blueGrey),
//                                     ),
//                                     pw.SizedBox(height: 4),
//                                     pw.Text(
//                                         "Description: ${exp['description'] ?? ''}",
//                                         style: contentStyle),
//                                     pw.SizedBox(height: 2),
//                                     pw.Text(
//                                         "Achievements: ${exp['keyAchievements'] ?? ''}",
//                                         style: contentStyle),
//                                     pw.SizedBox(height: 8),
//                                   ],
//                                 )),
//                       ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );

//     return pdf.save();
//   }
// }

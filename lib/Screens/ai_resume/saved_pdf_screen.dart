// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:shar/database/local_db.dart';
// import 'package:shar/Screens/ai_resume/saved_pdf_view.dart';
// import 'dart:typed_data';
// import 'dart:io';

// class SavedPdfsScreen extends StatefulWidget {
//   @override
//   _SavedPdfsScreenState createState() => _SavedPdfsScreenState();
// }

// class _SavedPdfsScreenState extends State<SavedPdfsScreen> {
//   List<Map<String, dynamic>> _pdfs = [];
//   bool _isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadPdfs();
//   }

//   Future<void> _loadPdfs() async {
//     try {
//       final userData = await LocalDatabase.getUser();
//       if (userData != null && userData['id'] != null) {
//         final pdfs = await LocalDatabase.getUserPdfs(userData['id']);
//         setState(() {
//           _pdfs = pdfs;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//       });
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error loading PDFs: ${e.toString()}')),
//       );
//     }
//   }

//   Future<void> _deletePdf(int id, String filePath) async {
//     try {
//       // Delete from database
//       await LocalDatabase.deletePdfRecord(id);

//       // Delete from storage
//       final file = File(filePath);
//       if (await file.exists()) {
//         await file.delete();
//       }

//       // Refresh the list
//       await _loadPdfs();

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('PDF deleted successfully')),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error deleting PDF: ${e.toString()}')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Saved Resumes',
//           style: GoogleFonts.poppins(
//             fontSize: 20,
//             fontWeight: FontWeight.bold,
//             color: Colors.white,
//           ),
//         ),
//         backgroundColor: const Color(0xFF0074FF),
//       ),
//       body: _isLoading
//           ? Center(child: CircularProgressIndicator())
//           : _pdfs.isEmpty
//               ? Center(
//                   child: Text(
//                     'No saved resumes found',
//                     style: GoogleFonts.poppins(fontSize: 18),
//                   ),
//                 )
//               : ListView.builder(
//                   itemCount: _pdfs.length,
//                   itemBuilder: (context, index) {
//                     final pdf = _pdfs[index];
//                     return Card(
//                       margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                       child: ListTile(
//                         leading: Icon(Icons.picture_as_pdf, color: Colors.red),
//                         title: Text(
//                           pdf['original_name'] ?? 'Untitled Resume',
//                           style: GoogleFonts.poppins(),
//                         ),
//                         subtitle: Text(
//                           'Saved on ${DateTime.parse(pdf['modified_at']).toLocal()}',
//                           style: GoogleFonts.poppins(fontSize: 12),
//                         ),
//                         trailing: IconButton(
//                           icon: Icon(Icons.delete, color: Colors.red),
//                           onPressed: () =>
//                               _deletePdf(pdf['id'], pdf['file_path']),
//                         ),
//                         onTap: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (context) => PDFViewerScreen(
//                                 pdfPath: pdf['file_path'],
//                                 pdfName: pdf['original_name'],
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     );
//                   },
//                 ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../database/local_db.dart';
import '../../Screens/ai_resume/saved_pdf_view.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';

class SavedPdfsScreen extends StatefulWidget {
  const SavedPdfsScreen({super.key});

  @override
  _SavedPdfsScreenState createState() => _SavedPdfsScreenState();
}

class _SavedPdfsScreenState extends State<SavedPdfsScreen> {
  List<Map<String, dynamic>> _pdfs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPdfs();
  }

  Future<void> _loadPdfs() async {
    try {
      final userData = await LocalDatabase.getUser();
      if (userData != null && userData['id'] != null) {
        final pdfs = await LocalDatabase.getUserPdfs(userData['id']);
        setState(() {
          _pdfs = pdfs;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading PDFs: ${e.toString()}')),
      );
    }
  }

  Future<void> _deletePdf(int id, String filePath) async {
    try {
      // Delete from database
      await LocalDatabase.deletePdfRecord(id);

      // Delete from storage
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }

      // Refresh the list
      await _loadPdfs();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting PDF: ${e.toString()}')),
      );
    }
  }

  void _showShareDialog(
      BuildContext context, String filePath, String fileName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Share PDF'),
        content: Text('Do you want to share "$fileName"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final file = XFile(filePath);
              await Share.shareXFiles([file],
                  text: 'Sharing my resume: $fileName');
            },
            child: Text('Share'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Saved Resumes',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF0074FF),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _pdfs.isEmpty
              ? Center(
                  child: Text(
                    'No saved resumes found',
                    style: GoogleFonts.poppins(fontSize: 18),
                  ),
                )
              : ListView.builder(
                  itemCount: _pdfs.length,
                  itemBuilder: (context, index) {
                    final pdf = _pdfs[index];
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: Icon(Icons.picture_as_pdf, color: Colors.red),
                        title: Text(
                          pdf['original_name'] ?? 'Untitled Resume',
                          style: GoogleFonts.poppins(),
                        ),
                        subtitle: Text(
                          'Saved on ${DateTime.parse(pdf['modified_at']).toLocal()}',
                          style: GoogleFonts.poppins(fontSize: 12),
                        ),
                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () =>
                              _deletePdf(pdf['id'], pdf['file_path']),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PDFViewerScreen(
                                pdfPath: pdf['file_path'],
                                pdfName: pdf['original_name'],
                              ),
                            ),
                          );
                        },
                        onLongPress: () {
                          _showShareDialog(
                            context,
                            pdf['file_path'],
                            pdf['original_name'] ?? 'Untitled Resume',
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}

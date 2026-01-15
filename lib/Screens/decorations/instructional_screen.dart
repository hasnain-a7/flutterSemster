import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class InstructionScreen extends StatelessWidget {
  const InstructionScreen({super.key});

  final List<Map<String, String>> instructions = const [
    {
      "question": "What is RESUMEEE?",
      "answer":
          "RESUMEEE is an AI-powered resume builder that helps you create professional, ATS-friendly resumes quickly and easily."
    },
    {
      "question": "How do I build a resume?",
      "answer":
          "Just enter your personal details, education, skills, experience, and let our AI do the rest. You can preview and download the resume as PDF."
    },
    {
      "question": "Is the resume ATS-friendly?",
      "answer":
          "Yes, our AI crafts resumes that are optimized for Applicant Tracking Systems (ATS)."
    },
    {
      "question": "Can I edit my resume after generation?",
      "answer":
          "Yes, you can update your details anytime and regenerate the resume."
    },
    {
      "question": "What file format does the resume download in?",
      "answer":
          "Your resume is downloaded in PDF format, ready to be shared or printed."
    },
    {
      "question": "Is an internet connection required?",
      "answer":
          "Yes, for AI-powered features and resume generation, an active internet connection is needed."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'How to Use',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF0074FF),
        foregroundColor: Colors.white,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: instructions.length,
        itemBuilder: (context, index) {
          return InstructionTile(
            question: instructions[index]['question']!,
            answer: instructions[index]['answer']!,
          );
        },
      ),
    );
  }
}

class InstructionTile extends StatelessWidget {
  final String question;
  final String answer;

  const InstructionTile({
    super.key,
    required this.question,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ExpansionTile(
          title: Text(
            question,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0, left: 16, right: 16),
              child: Text(
                answer,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey[800],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

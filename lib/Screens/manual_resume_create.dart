import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Screens/dashboard.dart';
import '../../Screens/manual_resume_screens/education_details_screen.dart';
import './manual_resume_screens/experience_screen.dart';
import './manual_resume_screens/objectives_screen.dart';
import './manual_resume_screens/personal_details_screen.dart';
import './manual_resume_screens/skills_screen.dart';
import './manual_resume_screens/preview_record_screen.dart';

class ManualResumeScreen extends StatefulWidget {
  const ManualResumeScreen({super.key});

  @override
  _ManualResumeScreenState createState() => _ManualResumeScreenState();
}

class _ManualResumeScreenState extends State<ManualResumeScreen> {
  int _selectedIndex = 0;
  late PageController _pageController;

  final List<Widget> _screens = [
    PersonalDetailsScreen(),
    EducationDetailsScreen(),
    SkillsScreen(),
    ExperienceScreen(),
    ObjectiveScreen(),
    PreviewRecordScreen(),
  ];

  final List<Color> gradientColors = [
    const Color(0xFF6A11CB),
    const Color(0xFF2575FC)
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Manual Resume Builder",
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (context) => DashboardPage()));
          },
          icon: Icon(Icons.arrow_back),
          color: Colors.white,
        ),
      ),
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        physics: BouncingScrollPhysics(),
        children: _screens, // optional smooth scroll
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: gradientColors[0],
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.poppins(),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Personal"),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: "Education"),
          BottomNavigationBarItem(icon: Icon(Icons.build), label: "Skills"),
          BottomNavigationBarItem(icon: Icon(Icons.work), label: "Experience"),
          BottomNavigationBarItem(
              icon: Icon(Icons.assignment), label: "Objectives"),
          BottomNavigationBarItem(icon: Icon(Icons.preview), label: "Preview"),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Screens/dashboard.dart';
import '../../Screens/login_screen.dart';
import '../../database/local_db.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  int currentPage = 0;
  bool _showSplash = false;

  List<Map<String, String>> splashData = [
    {
      "text": "Welcome to RESUMEEE, Build Your Perfect Resume!",
      "image": "assets/images/splash1.jpg"
    },
    {
      "text": "ATS-Optimized Resumes That Get Noticed \nBy Top Employers",
      "image": "assets/images/splash2.png"
    },
    {
      "text": "AI-Powered Resume Builder \nCraft Winning Resumes in Minutes",
      "image": "assets/images/splash3.png"
    },
  ];

  @override
  void initState() {
    super.initState();
    _checkUserLoginStatus();
  }

  Future<void> _checkUserLoginStatus() async {
    final userData = await LocalDatabase.getUser();

    if (userData != null && userData['id'] != null) {
      // If user is already logged in, redirect to dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => DashboardPage()),
      );
    } else {
      // Else, show splash screen after slight delay (optional)
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() => _showSplash = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: !_showSplash
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    Expanded(
                      flex: 3,
                      child: PageView.builder(
                        onPageChanged: (value) {
                          setState(() {
                            currentPage = value;
                          });
                        },
                        itemCount: splashData.length,
                        itemBuilder: (context, index) => SplashContent(
                          image: splashData[index]["image"],
                          text: splashData[index]['text'],
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: <Widget>[
                            const Spacer(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                splashData.length,
                                (index) => AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  margin: const EdgeInsets.only(right: 5),
                                  height: 6,
                                  width: currentPage == index ? 20 : 6,
                                  decoration: BoxDecoration(
                                    color: currentPage == index
                                        ? const Color.fromARGB(255, 14, 58, 255)
                                        : const Color(0xFFD8D8D8),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ),
                            const Spacer(flex: 3),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => LoginScreen()),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor:
                                    const Color.fromARGB(255, 5, 124, 251),
                                foregroundColor: Colors.white,
                                minimumSize: const Size(double.infinity, 48),
                                shape: const RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(16)),
                                ),
                              ),
                              child: Text(
                                "Continue",
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const Spacer(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class SplashContent extends StatelessWidget {
  final String? text, image;
  const SplashContent({
    super.key,
    this.text,
    this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const Spacer(),
        Text(
          "Resumeee",
          style: GoogleFonts.poppins(
            fontSize: 32,
            color: const Color.fromARGB(255, 0, 106, 255),
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          text ?? "",
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
        const Spacer(flex: 2),
        Image.asset(
          image ?? "",
          fit: BoxFit.contain,
          height: 265,
          width: 235,
        ),
      ],
    );
  }
}

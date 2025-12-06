import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:provider/provider.dart'; // NEW: Needed for Dark Mode
import '../providers/settings_provider.dart'; // NEW: Access settings
import 'login_screen.dart';
import 'result_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final User? user = FirebaseAuth.instance.currentUser;

  // List of screens
  final List<Widget> _screens = [
    const DashboardTab(),
    const HistoryScreen(),
    const ProfileScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // --- DARK MODE LOGIC ---
    final isDark = Provider.of<SettingsProvider>(context).isDarkMode;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final navBarColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor, // Dynamic Background

      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: bgColor, // Dynamic AppBar
        title: Row(
          children: [
            const Icon(Icons.auto_awesome, color: Color(0xFF3F51B5)),
            const SizedBox(width: 8),
            Text(
              "Captionify",
              style: GoogleFonts.poppins(color: textColor, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 20),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.orange.withOpacity(0.5)),
            ),
            child: Row(
              children: [
                const Icon(Icons.local_fire_department, color: Colors.orange, size: 20),
                const SizedBox(width: 5),
                Text("3", style: GoogleFonts.poppins(color: Colors.orange, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),

      body: _screens[_currentIndex],

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: navBarColor,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          selectedItemColor: const Color(0xFF3F51B5),
          unselectedItemColor: Colors.grey,
          backgroundColor: navBarColor, // Dynamic Nav Bar
          showSelectedLabels: false,
          showUnselectedLabels: false,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.bookmark_border), label: "Saved"),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: "Profile"),
            BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), label: "Settings"),
          ],
        ),
      ),
    );
  }
}

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  // --- UPDATED: Picker Options now respect Dark Mode ---
  Future<void> _showPickerOptions(BuildContext context) async {
    final isDark = Provider.of<SettingsProvider>(context, listen: false).isDarkMode;
    final bgColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    showModalBottomSheet(
      context: context,
      backgroundColor: bgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library, color: Color(0xFF3F51B5)),
                title: Text('Photo Gallery', style: TextStyle(color: textColor)),
                onTap: () {
                  _pickImage(context, ImageSource.gallery);
                  Navigator.of(ctx).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera, color: Color(0xFF3F51B5)),
                title: Text('Camera', style: TextStyle(color: textColor)),
                onTap: () {
                  _pickImage(context, ImageSource.camera);
                  Navigator.of(ctx).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 50,
        maxWidth: 800,
      );

      if (pickedFile != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ResultScreen(image: File(pickedFile.path)),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get Dark Mode State
    final isDark = Provider.of<SettingsProvider>(context).isDarkMode;
    final textColor = isDark ? Colors.white : Colors.black87;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInDown(
            child: Text(
              "What are we posting today?",
              style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w600, color: textColor), // Dynamic Color
            ),
          ),
          const SizedBox(height: 20),

          // Upload Area (Colors here are fixed gradient/white icons, which look good in both modes)
          FadeInUp(
            duration: const Duration(milliseconds: 500),
            child: Container(
              width: double.infinity,
              height: 250,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3F51B5), Color(0xFF00BCD4)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF3F51B5).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 10)),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showPickerOptions(context),
                  borderRadius: BorderRadius.circular(25),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add_a_photo_outlined, size: 40, color: Colors.white),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        "Upload Photo",
                        style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      Text(
                        "or take a selfie",
                        style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 30),

          FadeInRight(
            delay: const Duration(milliseconds: 300),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Trending Styles 🔥", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)), // Dynamic Color
                Text("See All", style: GoogleFonts.poppins(color: const Color(0xFF3F51B5))),
              ],
            ),
          ),
          const SizedBox(height: 15),

          SizedBox(
            height: 100,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildStyleCard("Funny", "😂", Colors.orange, isDark),
                _buildStyleCard("Romantic", "❤️", Colors.pink, isDark),
                _buildStyleCard("Witty", "😎", Colors.purple, isDark),
                _buildStyleCard("Savage", "💀", Colors.black, isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Updated Style Card to look good in Dark Mode
  Widget _buildStyleCard(String title, String emoji, Color color, bool isDark) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 15),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : color.withOpacity(0.1), // Dark card in dark mode
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 30)),
          const SizedBox(height: 5),
          Text(
              title,
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87 // Dynamic Text
              )
          ),
        ],
      ),
    );
  }
}
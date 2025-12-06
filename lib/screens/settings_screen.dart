import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart'; // Import Provider
import '../providers/settings_provider.dart'; // Import the Brain
import 'login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    await GoogleSignIn().signOut();
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Access the Settings Brain
    final settings = Provider.of<SettingsProvider>(context);
    final isDark = settings.isDarkMode;
    final textColor = isDark ? Colors.white : Colors.black87;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.grey.shade50,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Text("Settings", style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: const Color(0xFF3F51B5))),
            const SizedBox(height: 20),

            // SECTION 1: PREFERENCES
            _buildSectionHeader("Preferences", isDark),
            _buildCard(cardColor, [
              // Dark Mode Toggle
              _buildSwitchTile("Dark Mode", Icons.dark_mode_outlined, settings.isDarkMode, (val) => settings.toggleTheme(val), textColor),
              _buildDivider(isDark),
              // Auto Copy Toggle
              _buildSwitchTile("Auto-Copy Captions", Icons.copy_all, settings.autoCopy, (val) => settings.toggleAutoCopy(val), textColor),
              _buildDivider(isDark),
              // Hashtags Toggle
              _buildSwitchTile("Include Hashtags", Icons.tag, settings.includeHashtags, (val) => settings.toggleHashtags(val), textColor),
            ]),

            const SizedBox(height: 25),

            // SECTION 2: PERSONALITY
            _buildSectionHeader("Personality Adjustment", isDark),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Caption Tone", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: textColor)),
                      Text(settings.personality < 0.5 ? "Casual" : "Professional",
                          style: const TextStyle(color: Color(0xFF3F51B5), fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Slider(
                    value: settings.personality,
                    activeColor: const Color(0xFF3F51B5),
                    inactiveColor: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                    onChanged: (val) => settings.setPersonality(val),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Casual", style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                      Text("Professional", style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // SECTION 3: ACCOUNT
            _buildSectionHeader("Account & Support", isDark),
            _buildCard(cardColor, [
              _buildActionTile("Manage Account", Icons.person_outline, () {}, textColor),
              _buildDivider(isDark),
              _buildActionTile("Help & Feedback", Icons.help_outline, () {}, textColor),
              _buildDivider(isDark),
              _buildActionTile("Log Out", Icons.logout, () => _logout(context), textColor, isDestructive: true),
            ]),

            const SizedBox(height: 30),
            Center(child: Text("Version 1.0.0", style: TextStyle(color: Colors.grey.shade400))),
          ],
        ),
      ),
    );
  }

  // --- HELPERS ---
  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 5),
      child: Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600)),
    );
  }

  Widget _buildCard(Color color, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSwitchTile(String title, IconData icon, bool value, Function(bool) onChanged, Color textColor) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeColor: const Color(0xFF3F51B5),
      title: Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w500, color: textColor)),
      secondary: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: const Color(0xFF3F51B5).withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(icon, color: const Color(0xFF3F51B5), size: 20),
      ),
    );
  }

  Widget _buildActionTile(String title, IconData icon, VoidCallback onTap, Color textColor, {bool isDestructive = false}) {
    return ListTile(
      onTap: onTap,
      title: Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w500, color: isDestructive ? Colors.red : textColor)),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDestructive ? Colors.red.withOpacity(0.1) : const Color(0xFF3F51B5).withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: isDestructive ? Colors.red : const Color(0xFF3F51B5), size: 20),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(height: 1, thickness: 1, color: isDark ? Colors.grey.shade800 : Colors.grey.shade100, indent: 60, endIndent: 20);
  }
}
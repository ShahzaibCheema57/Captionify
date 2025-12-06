import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:convert'; // For decoding Base64 images
import 'package:provider/provider.dart'; // NEW: For Dark Mode
import '../providers/settings_provider.dart'; // NEW: Access settings

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // --- DARK MODE LOGIC ---
    final isDark = Provider.of<SettingsProvider>(context).isDarkMode;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final borderColor = isDark ? Colors.transparent : Colors.grey.shade100;

    return Scaffold(
      backgroundColor: bgColor, // Dynamic Background
      body: StreamBuilder(
        // 1. Listen to the database in real-time
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user?.uid)
            .collection('history')
            .orderBy('date', descending: true) // Newest first
            .snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          // Loading State
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF3F51B5)));
          }

          // Error State
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}", style: TextStyle(color: textColor)));
          }

          // Empty State
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 10),
                  Text("No saved captions yet.", style: GoogleFonts.poppins(color: Colors.grey)),
                ],
              ),
            );
          }

          // 2. Build the List
          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              var data = doc.data() as Map<String, dynamic>;

              return FadeInUp(
                delay: Duration(milliseconds: index * 100), // Staggered animation
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: cardColor, // Dynamic Card Color
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5)),
                    ],
                    border: Border.all(color: borderColor), // Dynamic Border
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // A. The Image (Decoded from Base64)
                      if (data['imageBase64'] != null)
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                          child: Image.memory(
                            base64Decode(data['imageBase64']),
                            width: double.infinity,
                            height: 200,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                          ),
                        ),

                      // B. The Caption & Style
                      Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF3F51B5).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    (data['style'] ?? 'Default').toString().toUpperCase(),
                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF3F51B5)),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  onPressed: () {
                                    // Delete from database
                                    doc.reference.delete();
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              data['caption'] ?? "No Caption",
                              style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  height: 1.5,
                                  color: textColor // Dynamic Text Color
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
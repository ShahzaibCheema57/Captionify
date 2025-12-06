import 'package:flutter/material.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:animate_do/animate_do.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart'; // For Clipboard
import 'package:share_plus/share_plus.dart'; // For Sharing
import 'package:cloud_firestore/cloud_firestore.dart'; // For Database
import 'package:firebase_auth/firebase_auth.dart'; // For User ID

class ResultScreen extends StatefulWidget {
  final File image;

  const ResultScreen({super.key, required this.image});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  // ---------------------------------------------------------
  // PASTE YOUR NGROK URL HERE
  final String serverUrl = "https://shahzaibcheema-caption-api.hf.space";
  // ---------------------------------------------------------

  bool isLoading = false;
  bool isSaving = false;
  String? errorMessage;
  String generatedCaption = "";
  String selectedStyle = "default";

  final List<String> styles = ["default", "funny", "romantic", "witty", "short"];

  // --- 1. AI Generation Logic ---
  Future<void> generateCaptions() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
      generatedCaption = "";
    });

    try {
      var request = http.MultipartRequest('POST', Uri.parse("$serverUrl/generate-caption"));
      request.files.add(await http.MultipartFile.fromPath('image', widget.image.path));
      request.fields['style'] = selectedStyle;

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        setState(() {
          generatedCaption = data['caption'];
        });
      } else {
        setState(() { errorMessage = "Server Error: ${response.statusCode}"; });
      }
    } catch (e) {
      setState(() { errorMessage = "Connection Failed: Make sure Colab is running!"; });
    } finally {
      setState(() { isLoading = false; });
    }
  }

  // --- 2. Copy to Clipboard ---
  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: generatedCaption));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Caption copied!"), duration: Duration(seconds: 1)),
    );
  }

  // --- 3. Share Caption ---
  void _shareCaption() {
    Share.share(generatedCaption);
  }

  // --- 4. Save to Firebase Firestore ---
  // --- Updated Save Logic (Base64 Strategy - No Storage Bucket Needed) ---
  Future<void> _saveToHistory() async {
    if (generatedCaption.isEmpty) return;
    setState(() => isSaving = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // 1. Convert Image File to Base64 String
        List<int> imageBytes = await widget.image.readAsBytes();
        String base64Image = base64Encode(imageBytes);

        // 2. Save directly to Firestore
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('history')
            .add({
          'caption': generatedCaption,
          'style': selectedStyle,
          'date': DateTime.now().toIso8601String(),
          'imageBase64': base64Image, // Saving the image code itself
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Saved to History!"), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Generate Caption", style: GoogleFonts.poppins(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Preview
            FadeInDown(
              child: Container(
                height: 300,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
                  image: DecorationImage(image: FileImage(widget.image), fit: BoxFit.cover),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Style Selector
            Text("Choose a Style:", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: styles.map((style) {
                  bool isSelected = selectedStyle == style;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ChoiceChip(
                      label: Text(style.toUpperCase()),
                      selected: isSelected,
                      selectedColor: const Color(0xFF3F51B5),
                      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
                      onSelected: (selected) => setState(() => selectedStyle = style),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 30),

            // Generate Button
            isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF3F51B5)))
                : SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: generateCaptions,
                icon: const Icon(Icons.auto_awesome),
                label: const Text("Generate Captions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3F51B5),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Error Message
            if (errorMessage != null)
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(errorMessage!, style: const TextStyle(color: Colors.red)),
              ),

            // Results Area
            if (generatedCaption.isNotEmpty)
              FadeInUp(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF3F51B5).withOpacity(0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("✨ AI Suggestion:", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: const Color(0xFF3F51B5))),
                      const SizedBox(height: 10),
                      Text(generatedCaption, style: GoogleFonts.poppins(fontSize: 16)),
                      const SizedBox(height: 20),

                      // ACTION BUTTONS (Copy, Share, Save)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildActionButton(Icons.copy, "Copy", _copyToClipboard),
                          _buildActionButton(Icons.share, "Share", _shareCaption),
                          _buildActionButton(Icons.bookmark_border, "Save", _saveToHistory, isLoading: isSaving),
                        ],
                      )
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap, {bool isLoading = false}) {
    return Column(
      children: [
        IconButton(
          onPressed: onTap,
          icon: isLoading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(icon, color: const Color(0xFF3F51B5)),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Privacy Policy"),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Text(
            '''
At Spotly, we value your privacy. This Privacy Policy explains how we collect, use, and protect your information.

1. **Data Collection**  
We collect only necessary personal data such as email, name, and location for booking services.

2. **Usage**  
Your information is used strictly for app functionality and notifications.

3. **Third-Party Sharing**  
We do not sell or share your data with third-party services unless required by law.

4. **Security**  
Your data is securely stored using Firebase Authentication and Database services.

5. **Contact**  
If you have any concerns, email us at support@spotly.app.

''',
            style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
          ),
        ),
      ),
    );
  }
}

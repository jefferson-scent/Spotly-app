import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Terms of Service"),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Text(
            '''
Welcome to Spotly. By using this app, you agree to the following terms:

1. **Usage Agreement**  
You must use the app for lawful purposes only.

2. **User Responsibility**  
You are responsible for maintaining your account security and booking accuracy.

3. **Modification**  
We reserve the right to change features or terms at any time.

4. **Termination**  
Accounts may be suspended or deleted if misuse is detected.

5. **Contact**  
For questions, email developer@spotly.app.

''',
            style: GoogleFonts.poppins(fontSize: 16, color: Colors.black87),
          ),
        ),
      ),
    );
  }
}

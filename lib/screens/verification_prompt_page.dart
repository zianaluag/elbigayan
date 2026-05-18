import 'package:flutter/material.dart';
import 'verification_page.dart';

class VerificationPromptPage extends StatelessWidget {
  const VerificationPromptPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false),
      body: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 30, horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              heading,
              description,
              const SizedBox(height: 40),
              doItNowButton(context),
              const SizedBox(height: 15),
              skipButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget get icon => const Padding(
    padding: EdgeInsets.only(bottom: 20),
    child: Icon(Icons.verified_user, size: 100, color: Color(0xFF892E25)),
  );

  Widget get heading => const Padding(
    padding: EdgeInsets.only(bottom: 20),
    child: Text(
      "Verify Your Identity",
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        fontFamily: "ArchivoBlack",
      ),
      textAlign: TextAlign.center,
    ),
  );

  Widget get description => const Padding(
    padding: EdgeInsets.only(bottom: 10),
    child: Text(
      "Take a quick selfie to earn your Verified badge. Verified users can post and request food items in the community.",
      style: TextStyle(fontSize: 16),
      textAlign: TextAlign.center,
    ),
  );

  Widget doItNowButton(BuildContext context) => ElevatedButton(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF892E25),
      foregroundColor: Colors.white,
      minimumSize: const Size(double.infinity, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    onPressed: () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const VerificationPage()),
      );
    },
    child: const Text(
      "Do it now",
      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
    ),
  );

  Widget skipButton(BuildContext context) => ElevatedButton(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xFF892E25),
      minimumSize: const Size(double.infinity, 50),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: Color(0xFF892E25), width: 2),
      ),
    ),
    onPressed: () => Navigator.pop(context),
    child: const Text(
      "Skip for now",
      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
    ),
  );
}

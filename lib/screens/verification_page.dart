import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  String? _base64Image;

  // camera-only selfie, same quality settings as modal_post
  Future<void> _pickSelfie() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      imageQuality: 25,
      maxWidth: 400,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _base64Image = base64Encode(bytes);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Verification",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF8B3A3A),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (_base64Image == null) ...[
                const Icon(
                  Icons.camera_front,
                  size: 100,
                  color: Color(0xFF892E25),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Take a Verification Selfie",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 15),
                const Text(
                  "Make sure your face is clearly visible and well-lit. This selfie will be saved to your account for identity verification.",
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                openCameraButton,
              ] else
                preview,
            ],
          ),
        ),
      ),
    );
  }

  Widget get openCameraButton => ElevatedButton.icon(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF892E25),
      foregroundColor: Colors.white,
      minimumSize: const Size(double.infinity, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    ),
    onPressed: _pickSelfie,
    icon: const Icon(Icons.camera_alt),
    label: const Text(
      "Open Camera",
      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
    ),
  );

  Widget get preview => Container(
    height: 300,
    width: double.infinity,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      image: DecorationImage(
        image: MemoryImage(base64Decode(_base64Image!)),
        fit: BoxFit.cover,
      ),
    ),
  );
}

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'signup_page.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _formKey = GlobalKey<FormState>();
  String? email;
  String? password;
  bool showSignInErrorMessage = false;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const SizedBox(width: 56)),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 30),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    logo,
                    Align(alignment: Alignment.centerLeft, child: heading),
                    Align(alignment: Alignment.centerLeft, child: emailText),
                    emailField,
                    Align(alignment: Alignment.centerLeft, child: passwordText),
                    passwordField,
                    showSignInErrorMessage ? signInErrorMessage : Container(),
                    submitButton,
                    divider,
                    signupButton,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget get logo => Padding(
    padding: EdgeInsets.only(bottom: 10),
    child: Image.asset(
      'lib/assets/elbigayan_logo.png',
      fit: BoxFit.cover,
      width: 270,
      height: 270,
      errorBuilder: (context, error, stackTrace) =>
          const Icon(Icons.restaurant, color: Color(0xFF8B3A3A)),
    ),
  );

  Widget get heading => const Padding(
    padding: EdgeInsets.only(bottom: 30),
    child: Text(
      "Sign In",
      style: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.bold,
        fontFamily: "ArchivoBlack",
      ),
      textAlign: TextAlign.left,
    ),
  );

  Widget get emailText => const Padding(
    padding: EdgeInsets.only(bottom: 1),
    child: Text("Email", style: TextStyle(fontSize: 16)),
  );

  Widget get emailField => Padding(
    padding: const EdgeInsets.only(bottom: 30),
    child: TextFormField(
      decoration: const InputDecoration(
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF892E25)),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF892E25), width: 3),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.red),
        ),
        prefixIcon: Icon(Icons.email, color: Color(0xFFb8b8b8)),
        label: Text("Enter your email"),
        hintText: "juandelacruz09@gmail.com",
      ),
      onSaved: (value) => setState(() => email = value),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Please enter your email";
        }
        return null;
      },
    ),
  );

  Widget get passwordText => const Padding(
    padding: EdgeInsets.only(bottom: 1),
    child: Text("Password", style: TextStyle(fontSize: 16)),
  );

  Widget get passwordField => Padding(
    padding: const EdgeInsets.only(bottom: 30),
    child: TextFormField(
      decoration: const InputDecoration(
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF892E25)),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF892E25), width: 3),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.red),
        ),
        prefixIcon: Icon(Icons.lock, color: Color(0xFFb8b8b8)),
        label: Text("Enter your password"),
        hintText: "******",
      ),
      obscureText: true,
      onSaved: (value) => setState(() => password = value),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Please enter your password";
        }
        return null;
      },
    ),
  );

  Widget get signInErrorMessage => const Padding(
    padding: EdgeInsets.only(bottom: 30),
    child: Text(
      "Invalid email or password",
      style: TextStyle(color: Colors.red),
    ),
  );

  Widget get submitButton => ElevatedButton(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF892E25),
      foregroundColor: Colors.white,
      minimumSize: Size(double.infinity, 50),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(6),
      ),
    ),
    onPressed: _isLoading
        ? null
        : () async {
            if (_formKey.currentState!.validate()) {
              _formKey.currentState!.save();
              setState(() => _isLoading = true);
              String? message = await context.read<UserAuthProvider>().signIn(
                email!,
                password!,
              );
              setState(() {
                _isLoading = false;
                showSignInErrorMessage = message != null && message.isNotEmpty;
              });
            }
          },
    child: _isLoading
        ? const SizedBox(
            height: 16,
            width: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Text(
            "Login",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
  );

  Widget get divider => const Padding(
    padding: EdgeInsets.only(bottom: 10, top: 10),
    child: Row(
      children: [
        Expanded(child: Divider(thickness: 2, color: Colors.grey)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Text("OR"),
        ),
        Expanded(child: Divider(thickness: 2, color: Colors.grey)),
      ],
    ),
  );

  Widget get signupButton => ElevatedButton(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xFF892E25),
      minimumSize: Size(double.infinity, 50),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(6),
        side: BorderSide(color: Color(0xFF892E25), width: 2),
      ),
    ),
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const SignUpPage()),
      );
    },
    child: const Text(
      "Create an Account",
      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
    ),
  );
}

Widget get bottomShape => Align(
  alignment: AlignmentGeometry.bottomCenter,
  child: Container(
    width: double.infinity,
    height: 1000,
    color: const Color(0xFF892E25),
  ),
);

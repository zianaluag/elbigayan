import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'verification_prompt_page.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpState();
}

class _SignUpState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  String? firstName;
  String? lastName;
  String? username;
  String? email;
  String? password;
  String? errorMessage;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 30),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                logo,
                Align(alignment: Alignment.centerLeft, child: heading),
                firstNameField,
                lastNameField,
                usernameField,
                emailField,
                passwordField,
                errorMessage != null ? signUpErrorMessage : Container(),
                submitButton,
              ],
            ),
          ),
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
      "Sign Up",
      style: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.bold,
        fontFamily: "ArchivoBlack",
      ),
      textAlign: TextAlign.left,
    ),
  );

  Widget get firstNameField => Padding(
    padding: const EdgeInsets.only(bottom: 15),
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
        label: Text("First Name"),
      ),
      onSaved: (value) => setState(() => firstName = value),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "First name is required";
        }
        return null;
      },
    ),
  );

  Widget get lastNameField => Padding(
    padding: const EdgeInsets.only(bottom: 15),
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
        label: Text("Last Name"),
      ),
      onSaved: (value) => setState(() => lastName = value),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Last name is required";
        }
        return null;
      },
    ),
  );

  Widget get usernameField => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: TextFormField(
      maxLength: 10,
      decoration: const InputDecoration(
        counterText: "",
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
        label: Text("Username"),
      ),
      onSaved: (value) => setState(() => username = value),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Username is required";
        }
        return null;
      },
    ),
  );

  Widget get emailField => Padding(
    padding: const EdgeInsets.only(bottom: 15),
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
        label: Text("Email"),
        hintText: "Enter a valid email",
      ),
      onSaved: (value) => setState(() => email = value),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Please enter a valid email format";
        }
        return null;
      },
    ),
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
        label: Text("Password"),
        hintText: "At least 8 characters",
      ),
      obscureText: true,
      onSaved: (value) => setState(() => password = value),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Please enter a valid password";
        }
        return null;
      },
    ),
  );

  Widget get signUpErrorMessage => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Text(errorMessage ?? '', style: const TextStyle(color: Colors.red)),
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
              String? message = await context.read<UserAuthProvider>().signUp(
                email!,
                password!,
                firstName!,
                lastName!,
                username!,
              );
              setState(() {
                _isLoading = false;
                errorMessage = message;
              });
              if (mounted && message == null) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const VerificationPromptPage(),
                  ),
                );
              }
            }
          },
    child: _isLoading
        ? const SizedBox(
            height: 16,
            width: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Text(
            "Sign Up",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
  );
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpState();
}

class _SignUpState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  String? email;
  String? password;
  String? firstName;
  String? lastName;
  String? username;
  String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sign Up"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.all(30),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                heading,
                firstNameField,
                lastNameField,
                emailField,
                passwordField,
                if (errorMessage != null) signUpErrorMessage,
                submitButton,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget get heading => const Padding(
    padding: EdgeInsets.only(bottom: 30),
    child: Text(
      "Sign Up",
      style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
    ),
  );

  Widget get firstNameField => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: TextFormField(
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        label: Text("First Name"),
      ),
      onSaved: (value) => setState(() => firstName = value!.trim()),
      validator: (value) => value == null || value.trim().isEmpty
          ? "First name is required"
          : null,
    ),
  );

  Widget get lastNameField => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: TextFormField(
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        label: Text("Last Name"),
      ),
      onSaved: (value) => setState(() => lastName = value!.trim()),
      validator: (value) => value == null || value.trim().isEmpty
          ? "Last name is required"
          : null,
    ),
  );

  Widget get usernameField => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: TextFormField(
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        label: Text("Username"),
      ),
      onSaved: (value) => setState(() => username = value!.trim()),
      validator: (value) => value == null || value.trim().isEmpty
          ? "Username is required"
          : null,
    ),
  );

  Widget get emailField => Padding(
    padding: const EdgeInsets.only(bottom: 30),
    child: TextFormField(
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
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
        border: OutlineInputBorder(),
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
    padding: const EdgeInsets.only(bottom: 30),
    child: Text(errorMessage ?? '', style: const TextStyle(color: Colors.red)),
  );

  Widget get submitButton => ElevatedButton(
    onPressed: () async {
      if (_formKey.currentState!.validate()) {
        _formKey.currentState!.save();

        String? message = await context.read<UserAuthProvider>().signUp(
          email!,
          password!,
          firstName!,
          lastName!,
          username!,
        );

        setState(() {
          if (message != null && message.isNotEmpty) {
            errorMessage = message;
          } else {
            errorMessage = null;
          }
        });

        if (mounted && (message == null || message.isEmpty)) {
          Navigator.pop(context);
        }
      }
    },
    child: const Text("Sign Up"),
  );
}

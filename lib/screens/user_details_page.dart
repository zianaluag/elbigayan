import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'feed_page.dart'; 
import 'signin_page.dart';

class UserDetailsPage extends StatefulWidget {
  final User? user;
  const UserDetailsPage({super.key, required this.user});

  @override
  UserDetailsPageState createState() => UserDetailsPageState();
}

class UserDetailsPageState extends State<UserDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  String? firstName;
  String? lastName;
  String? nickname;
  String? username;
  List<String> selectedTags = [];

  bool isEditing = false;
  bool hasChanges = false;

  final List<String> _availableTags = [
    'Vegan',
    'Home-Cooked',
    'Raw Ingredients',
    'Halal',
    'Snack',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(widget.user!.uid)
        .get();

    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      setState(() {
        firstName = data['firstName'];
        lastName = data['lastName'];
        nickname = data['nickname'] ?? "";
        username = data['username'] ?? "";
        selectedTags = data.containsKey('dietaryTags')
            ? List<String>.from(data['dietaryTags'])
            : [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (firstName == null || lastName == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF8B3A3A),
        elevation: 0,
        toolbarHeight: 80,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => FeedPage(user: widget.user!),
              ),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                context.read<UserAuthProvider>().signOut();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const SignInPage()),
                  (route) => false,
                );
              }
            },
          ),
        ],
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const CircleAvatar(
                    radius: 40,
                    child: Icon(Icons.person, size: 40),
                  ),
                  const SizedBox(height: 20),

                  isEditing
                      ? Column(
                          children: [
                            TextFormField(
                              initialValue: firstName,
                              decoration: const InputDecoration(
                                hintText: "Enter first name",
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (_) =>
                                  setState(() => hasChanges = true),
                              onSaved: (val) => firstName = val,
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              initialValue: lastName,
                              decoration: const InputDecoration(
                                hintText: "Enter last name",
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (_) =>
                                  setState(() => hasChanges = true),
                              onSaved: (val) => lastName = val,
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              initialValue: nickname,
                              decoration: const InputDecoration(
                                hintText: "Enter nickname",
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (_) =>
                                  setState(() => hasChanges = true),
                              onSaved: (val) => nickname = val,
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              initialValue: username,
                              decoration: const InputDecoration(
                                hintText: "Enter username",
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (_) =>
                                  setState(() => hasChanges = true),
                              onSaved: (val) => username = val,
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "$firstName $lastName",
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () {
                                    setState(() {
                                      isEditing = true;
                                      hasChanges = true;
                                    });
                                  },
                                ),
                              ],
                            ),
                            if (nickname != null && nickname!.isNotEmpty)
                              Text(
                                "\"$nickname\"",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.grey,
                                ),
                              ),
                            if (username != null && username!.isNotEmpty)
                              Text(
                                "@$username",
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                          ],
                        ),

                  const SizedBox(height: 20),

                  Wrap(
                    spacing: 8,
                    alignment: WrapAlignment.center,
                    children: _availableTags.map((tag) {
                      final isSelected = selectedTags.contains(tag);
                      return ChoiceChip(
                        label: Text(tag),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            hasChanges = true;
                            if (selected) {
                              selectedTags.add(tag);
                            } else {
                              selectedTags.remove(tag);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 30),

                  if (hasChanges)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B3A3A),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        _formKey.currentState!.save();
                        await context
                            .read<UserAuthProvider>()
                            .updateUserProfile({
                              "firstName": firstName,
                              "lastName": lastName,
                              "nickname": nickname,
                              "username": username,
                              "dietaryTags": selectedTags,
                            });

                        if (!mounted) return;
                        
                        setState(() {
                          isEditing = false;
                          hasChanges = false;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Profile updated")),
                        );
                      },
                      child: const Text("Save Changes"),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

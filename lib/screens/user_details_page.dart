import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../providers/auth_provider.dart';
import 'feed_page.dart';
import 'verification_page.dart';
import 'package:geocoding/geocoding.dart';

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
  String? username;
  List<String> selectedTags = [];

  double discoveryRadius = 10.0;
  double? latitude;
  double? longitude;
  bool isLocating = false;

  bool isEditing = false;
  bool hasChanges = false;

  bool isVerified = false;

  bool notifyNewItems = true;

  String? addressName;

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
        username = data['username'] ?? "";
        selectedTags = data.containsKey('dietaryTags')
            ? List<String>.from(data['dietaryTags'])
            : [];
        discoveryRadius = (data['discoveryRadius'] ?? 10.0).toDouble();
        latitude = data['latitude'];
        longitude = data['longitude'];
        isVerified = data['isVerified'] ?? false;
        addressName = data['addressName'];
        notifyNewItems = data['notifyNewItems'] ?? true;
      });
    }
  }

  Future<void> _getLocation() async {
    setState(() => isLocating = true);
    final messenger = ScaffoldMessenger.of(context);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text("Please turn on your phone's GPS/Location setting."),
          ),
        );
        if (mounted) setState(() => isLocating = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text("Location permission denied. Cannot update GPS."),
            ),
          );
          if (mounted) setState(() => isLocating = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              "Permissions permanently denied. Please enable in phone settings.",
            ),
          ),
        );
        if (mounted) setState(() => isLocating = false);
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 15),
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      Placemark place = placemarks[0];
      String formattedAddress =
          "${place.locality}, ${place.administrativeArea}";

      if (mounted) {
        setState(() {
          latitude = position.latitude;
          longitude = position.longitude;
          addressName = formattedAddress;
          hasChanges = true;
          isLocating = false;
        });
      }

      messenger.showSnackBar(
        SnackBar(content: Text("Location set to: $formattedAddress")),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text("Failed to get location: $e")),
      );
      if (mounted) setState(() => isLocating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (firstName == null || lastName == null)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF8B3A3A),
        elevation: 0,
        toolbarHeight: 80,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => FeedPage(user: widget.user!)),
          ),
        ),

        title: const Text(
          "Profile Settings",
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
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15),
                          child: Column(
                            children: [
                              TextFormField(
                                initialValue: firstName,
                                decoration: const InputDecoration(
                                  hintText: "Enter first name",
                                ),
                                onChanged: (_) =>
                                    setState(() => hasChanges = true),
                                onSaved: (val) => firstName = val,
                              ),
                              const SizedBox(
                                height: 15,
                              ), // Spacing between fields
                              TextFormField(
                                initialValue: lastName,
                                decoration: const InputDecoration(
                                  hintText: "Enter last name",
                                ),
                                onChanged: (_) =>
                                    setState(() => hasChanges = true),
                                onSaved: (val) => lastName = val,
                              ),
                              const SizedBox(height: 15),
                              TextFormField(
                                initialValue: username,
                                maxLength: 10,
                                decoration: const InputDecoration(
                                  hintText: "Enter username",
                                  counterText: "",
                                ),
                                onChanged: (_) =>
                                    setState(() => hasChanges = true),
                                onSaved: (val) => username = val,
                              ),
                            ],
                          ),
                        )
                      : Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  ("$firstName $lastName").length > 20
                                      ? "${("$firstName $lastName").substring(0, 20)}..."
                                      : "$firstName $lastName",
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (isVerified) ...[
                                  const SizedBox(width: 5),
                                  const Icon(
                                    Icons.verified,
                                    color: Colors.green,
                                    size: 22,
                                  ),
                                ],
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () => setState(() {
                                    isEditing = true;
                                    hasChanges = true;
                                  }),
                                ),
                              ],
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

                  if (!isVerified) ...[
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF892E25),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const VerificationPage(),
                          ),
                        ).then((_) => _loadUserData());
                      },
                      icon: const Icon(Icons.verified_user),
                      label: const Text(
                        "Get Verified",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                  const Divider(),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "Dietary Preferences",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Wrap(
                          spacing: 8,
                          alignment: WrapAlignment.center,
                          children: _availableTags.map((tag) {
                            return ChoiceChip(
                              label: Text(tag),
                              selected: selectedTags.contains(tag),
                              onSelected: (selected) {
                                setState(() {
                                  hasChanges = true;
                                  selected
                                      ? selectedTags.add(tag)
                                      : selectedTags.remove(tag);
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        const Divider(),
                        const Text(
                          "Discovery Settings",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.location_on,
                              color: latitude != null
                                  ? Colors.green
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              latitude != null
                                  ? "Location Set"
                                  : "Location Not Set",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton(
                              onPressed: _getLocation,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueGrey,
                                foregroundColor: Colors.white,
                                minimumSize: const Size(80, 30),
                              ),
                              child: isLocating
                                  ? const SizedBox(
                                      width: 15,
                                      height: 15,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
                                      "Update GPS",
                                      style: TextStyle(fontSize: 12),
                                    ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Max Distance: ${discoveryRadius.toInt()} km",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Slider(
                          value: discoveryRadius,
                          min: 1,
                          max: 50,
                          divisions: 49,
                          activeColor: const Color(0xFF8B3A3A),
                          label: "${discoveryRadius.toInt()} km",
                          onChanged: (val) => setState(() {
                            discoveryRadius = val;
                            hasChanges = true;
                          }),
                        ),

                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "New Item Alerts",
                              style: TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Switch(
                              value: notifyNewItems,
                              activeThumbColor: const Color(0xFF8B3A3A),
                              onChanged: isEditing
                                  ? (val) => setState(() {
                                      notifyNewItems = val;
                                      hasChanges = true;
                                    })
                                  : null,
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),
                        if (hasChanges)
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8B3A3A),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () async {
                              _formKey.currentState!.save();
                              final messenger = ScaffoldMessenger.of(context);
                              final authProvider = context
                                  .read<UserAuthProvider>();

                              try {
                                Map<String, dynamic> updatedData = {
                                  "firstName": firstName,
                                  "lastName": lastName,
                                  "username": username,
                                  "dietaryTags": selectedTags,
                                  "discoveryRadius": discoveryRadius,
                                  "latitude": latitude,
                                  "longitude": longitude,
                                  "addressName": addressName,
                                  "notifyNewItems": notifyNewItems,
                                };

                                await FirebaseFirestore.instance
                                    .collection("users")
                                    .doc(widget.user!.uid)
                                    .update(updatedData);

                                authProvider.updateUserProfile(updatedData);

                                if (mounted) {
                                  setState(() {
                                    isEditing = false;
                                    hasChanges = false;
                                  });
                                }

                                messenger.showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Profile and Location updated successfully!",
                                    ),
                                  ),
                                );
                              } catch (e) {
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "Failed to save to database: $e",
                                    ),
                                  ),
                                );
                              }
                            },
                            child: const Text(
                              "SAVE CHANGES",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                      ],
                    ),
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

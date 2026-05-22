import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../models/food_item_model.dart';
import '../providers/food_item_provider.dart';
import '../providers/auth_provider.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geocoding/geocoding.dart';

class PostModal extends StatefulWidget {
  final String type;
  final FoodItem? item;

  const PostModal({super.key, required this.type, this.item});

  @override
  State<PostModal> createState() => _PostModalState();
}

class _PostModalState extends State<PostModal> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  bool _isPosting = false;

  String? _selectedCategory;
  DateTime? _selectedDate;
  String? _base64Image;
  String? _base64Image2;

  final List<String> _categories = [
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
    if (widget.item != null) {
      _titleController.text = widget.item!.title;
      _descController.text = widget.item!.description;
      _quantityController.text = widget.item!.quantity.toString();
      _selectedCategory = widget.item!.category;
      _selectedDate = widget.item!.expirationDate;
      _base64Image = widget.item!.imageUrl;
      _base64Image2 = widget.item!.imageUrl2;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF8B3A3A),
              onPrimary: Colors.white,
              onSurface: Color(0xFF2C2C2C),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _showImageSourceSheet(int number) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              if (number == 0)
                ListTile(
                  leading: const Icon(
                    Icons.photo_library,
                    color: Color(0xFF8B3A3A),
                  ),
                  title: const Text(
                    'PHOTO LIBRARY',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: Color(0xFF2C2C2C),
                    ),
                  ),
                  onTap: () {
                    _pickImage(ImageSource.gallery, "Item");
                    Navigator.of(context).pop();
                  },
                ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF8B3A3A)),
                title: const Text(
                  'CAMERA',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: Color(0xFF2C2C2C),
                  ),
                ),
                onTap: () {
                  if (number == 0) {
                    _pickImage(ImageSource.camera, "Item");
                  } else {
                    _pickImage(ImageSource.camera, "Expiry");
                  }

                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source, String target) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: source,
      imageQuality: 25,
      maxWidth: 400,
    );

    if (image != null && target == "Item") {
      final bytes = await image.readAsBytes();
      setState(() {
        _base64Image = base64Encode(bytes);
      });
    } else if ((image != null && target == "Expiry")) {
      final bytes = await image.readAsBytes();
      setState(() {
        _base64Image2 = base64Encode(bytes);
      });
    }
  }

  InputDecoration _customInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey[700], fontSize: 14),
      filled: true,
      fillColor: Theme.of(context).inputDecorationTheme.fillColor,
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFF8B3A3A), width: 1),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFF8B3A3A), width: 2),
      ),
      errorBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      widget.type == 'Edit'
                          ? Icons.edit_note
                          : Icons.add_circle_outline,
                      size: 32,
                      color: const Color(0xFF8B3A3A),
                    ),
                    Text(
                      widget.type == 'Edit' ? 'EDIT POST' : "CREATE POST",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                GestureDetector(
                  onTap: () {
                    _showImageSourceSheet(0);
                  },
                  child: Container(
                    height: 160,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: const Color(0xFF8B3A3A),
                        width: 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _base64Image != null
                        ? Image.memory(
                            base64Decode(_base64Image!),
                            fit: BoxFit.cover,
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_a_photo,
                                size: 40,
                                color: Color(0xFF8B3A3A),
                              ),
                              SizedBox(height: 12),
                              Text(
                                "TAP TO ADD PHOTO",
                                style: TextStyle(
                                  color: Color(0xFF8B3A3A),
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  maxLength: 20,
                  controller: _titleController,
                  decoration: _customInputDecoration('ITEM NAME'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descController,
                  maxLines: 3,
                  decoration: _customInputDecoration(
                    'DESCRIPTION',
                  ).copyWith(alignLabelWithHint: true),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _quantityController,
                        keyboardType: TextInputType.text,
                        decoration: _customInputDecoration('QTY'),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Required'
                            : int.tryParse(v.trim()) == null
                            ? 'Invalid'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down,
                          color: Color(0xFF8B3A3A),
                        ),
                        initialValue: _selectedCategory,
                        decoration: _customInputDecoration('CATEGORY'),
                        items: _categories
                            .map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Text(c, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _selectedCategory = v),
                        validator: (v) => v == null ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () => _selectDate(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: const Color(0xFF8B3A3A),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 18,
                              color: _selectedDate == null
                                  ? Colors.grey[600]
                                  : const Color(0xFF8B3A3A),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _selectedDate == null
                                  ? 'SELECT EXPIRY DATE'
                                  : DateFormat(
                                      'MMMM dd, yyyy',
                                    ).format(_selectedDate!).toUpperCase(),
                              style: TextStyle(
                                fontSize: 14,
                                color: _selectedDate == null
                                    ? Colors.grey[700]
                                    : const Color(0xFF2C2C2C),
                                fontWeight: _selectedDate == null
                                    ? FontWeight.normal
                                    : FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                GestureDetector(
                  onTap: () {
                    _showImageSourceSheet(1);
                  },
                  child: Container(
                    height: 160,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: const Color(0xFF8B3A3A),
                        width: 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _base64Image2 != null
                        ? Image.memory(
                            base64Decode(_base64Image2!),
                            fit: BoxFit.cover,
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.schedule,
                                size: 40,
                                color: Color(0xFF8B3A3A),
                              ),
                              SizedBox(height: 12),

                              Text(
                                "TIMESTAMPED EXPIRY DATE",
                                style: TextStyle(
                                  color: Color(0xFF8B3A3A),
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              Text(
                                'Make sure the photo is clear',
                                style: TextStyle(color: Color(0xFF8B3A3A)),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(
                            color: Color(0xFF8B3A3A),
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        child: const Text(
                          "CANCEL",
                          style: TextStyle(
                            color: Color(0xFF8B3A3A),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isPosting
                            ? null
                            : () async {
                                if (_selectedDate == null) {
                                  Fluttertoast.showToast(
                                    msg: "Please pick an expiry date",
                                  );
                                  return;
                                }
                                if (_base64Image2 == null) {
                                  Fluttertoast.showToast(
                                    msg:
                                        "Please add TIMESTAMPED expiry date photo",
                                  );
                                  return;
                                }

                                if (_formKey.currentState!.validate()) {
                                  _formKey.currentState!.save();

                                  setState(() {
                                    _isPosting = true;
                                  });

                                  try {
                                    final currentUser = context
                                        .read<UserAuthProvider>()
                                        .currentUser!;
                                    String fetchedUserName =
                                        currentUser.displayName ??
                                        currentUser.email!.split('@')[0];

                                    try {
                                      DocumentSnapshot userDoc =
                                          await FirebaseFirestore.instance
                                              .collection('users')
                                              .doc(currentUser.uid)
                                              .get();
                                      if (userDoc.exists &&
                                          userDoc.data() != null) {
                                        var data =
                                            userDoc.data()
                                                as Map<String, dynamic>;
                                        if (data.containsKey('username') &&
                                            data['username']
                                                .toString()
                                                .isNotEmpty) {
                                          fetchedUserName = data['username'];
                                        }
                                      }
                                    } catch (e) {
                                      debugPrint(
                                        "Failed to fetch custom username: $e",
                                      );
                                    }

                                    double? currentLat;
                                    double? currentLng;
                                    Map<String, dynamic>? currentGeo;
                                    String? currentAddress;
                                    try {
                                      bool serviceEnabled =
                                          await Geolocator.isLocationServiceEnabled();
                                      if (serviceEnabled) {
                                        LocationPermission permission =
                                            await Geolocator.checkPermission();
                                        if (permission ==
                                            LocationPermission.denied) {
                                          permission =
                                              await Geolocator.requestPermission();
                                        }
                                        if (permission ==
                                                LocationPermission.whileInUse ||
                                            permission ==
                                                LocationPermission.always) {
                                          Position pos =
                                              await Geolocator.getCurrentPosition(
                                                desiredAccuracy:
                                                    LocationAccuracy.low,
                                              );
                                          currentLat = pos.latitude;
                                          currentLng = pos.longitude;
                                          GeoFirePoint firePoint = GeoFirePoint(
                                            GeoPoint(currentLat, currentLng),
                                          );
                                          currentGeo = firePoint.data;

                                          List<Placemark> placemarks =
                                              await placemarkFromCoordinates(
                                                currentLat,
                                                currentLng,
                                              );
                                          if (placemarks.isNotEmpty) {
                                            Placemark place = placemarks[0];
                                            currentAddress =
                                                "${place.locality}, ${place.administrativeArea}";
                                          } else {
                                            currentAddress = "Unknown Location";
                                          }
                                        }
                                      }
                                    } catch (e) {
                                      debugPrint("Location fetch failed: $e");
                                    }

                                    if (!context.mounted) return;

                                    FoodItem temp = FoodItem(
                                      userId: currentUser.uid,
                                      userName: fetchedUserName,
                                      title: _titleController.text.trim(),
                                      description: _descController.text.trim(),
                                      category: _selectedCategory!,
                                      quantity: _quantityController.text.trim(),
                                      expirationDate: _selectedDate!,
                                      createdAt: widget.type == 'Add'
                                          ? DateTime.now()
                                          : widget.item!.createdAt,
                                      imageUrl: _base64Image,
                                      imageUrl2: _base64Image2,
                                      latitude: currentLat,
                                      longitude: currentLng,
                                      geo: currentGeo,
                                      address: currentAddress,
                                    );

                                    if (widget.type == 'Add') {
                                      await context
                                          .read<FoodItemProvider>()
                                          .addFoodItem(temp);
                                    } else {
                                      await context
                                          .read<FoodItemProvider>()
                                          .editFoodItem(widget.item!.id!, temp);
                                    }

                                    if (mounted) {
                                      Navigator.pop(context);
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      setState(() {
                                        _isPosting = false;
                                      });
                                    }
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8B3A3A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        child: _isPosting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                widget.type == 'Add' ? 'PUBLISH' : 'UPDATE',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

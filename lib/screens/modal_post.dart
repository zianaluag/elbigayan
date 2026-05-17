import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../models/food_item_model.dart';
import '../providers/food_item_provider.dart';
import '../providers/auth_provider.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  String? _selectedCategory;
  DateTime? _selectedDate;
  String? _base64Image;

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
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _showImageSourceSheet() async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Photo Library'),
                onTap: () {
                  _pickImage(ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () {
                  _pickImage(ImageSource.camera);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: source,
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
    return AlertDialog(
      title: Text(widget.type == 'Edit' ? 'Edit Post' : "${widget.type} Post"),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_base64Image != null)
                Container(
                  height: 150,
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    image: DecorationImage(
                      image: MemoryImage(base64Decode(_base64Image!)),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ElevatedButton.icon(
                onPressed: _showImageSourceSheet,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Add Photo'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(40),
                ),
              ),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Item Name'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.text,
                      decoration: const InputDecoration(labelText: 'Qty'),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _selectedCategory,
                      hint: const Text('Category'),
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
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _selectedDate == null
                        ? 'No Date'
                        : DateFormat('yyyy-MM-dd').format(_selectedDate!),
                  ),
                  TextButton(
                    onPressed: () => _selectDate(context),
                    child: const Text('Pick Expiry'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () async {
            if (_selectedDate == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Please pick an expiry date")),
              );
              return;
            }

            if (_formKey.currentState!.validate()) {
              _formKey.currentState!.save();

              final currentUser = context.read<UserAuthProvider>().currentUser!;

              double? currentLat;
              double? currentLng;
              Map<String, dynamic>? currentGeo;

              try {
                bool serviceEnabled =
                    await Geolocator.isLocationServiceEnabled();
                if (serviceEnabled) {
                  LocationPermission permission =
                      await Geolocator.checkPermission();
                  if (permission == LocationPermission.denied) {
                    permission = await Geolocator.requestPermission();
                  }
                  if (permission == LocationPermission.whileInUse ||
                      permission == LocationPermission.always) {
                    Position pos = await Geolocator.getCurrentPosition(
                      desiredAccuracy: LocationAccuracy.low,
                    );
                    currentLat = pos.latitude;
                    currentLng = pos.longitude;
                    GeoFirePoint firePoint = GeoFirePoint(
                      GeoPoint(currentLat, currentLng),
                    );
                    currentGeo = firePoint.data;
                  }
                }
              } catch (e) {
                debugPrint("Location fetch failed: $e");
              }

              if (!context.mounted) return;

              FoodItem temp = FoodItem(
                userId: currentUser.uid,
                userName:
                    currentUser.displayName ?? currentUser.email!.split('@')[0],
                title: _titleController.text.trim(),
                description: _descController.text.trim(),
                category: _selectedCategory!,
                quantity: _quantityController.text.trim(),
                expirationDate: _selectedDate!,
                createdAt: widget.type == 'Add'
                    ? DateTime.now()
                    : widget.item!.createdAt,
                imageUrl: _base64Image,
                latitude: currentLat,
                longitude: currentLng,
                geo: currentGeo,
              );

              if (widget.type == 'Add') {
                context.read<FoodItemProvider>().addFoodItem(temp);
              } else {
                context.read<FoodItemProvider>().editFoodItem(
                  widget.item!.id!,
                  temp,
                );
              }
              Navigator.pop(context);
            }
          },
          child: Text(widget.type == 'Add' ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}

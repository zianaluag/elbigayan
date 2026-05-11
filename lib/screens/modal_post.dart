import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food_item_model.dart';
import '../providers/food_item_provider.dart';
import '../providers/auth_provider.dart';
import 'package:intl/intl.dart';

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
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Qty'),
                      validator: (v) =>
                          int.tryParse(v ?? '') == null ? 'Invalid' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      hint: const Text('Category'),
                      items: _categories
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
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
          onPressed: () {
            if (_selectedDate == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Please pick an expiry date")),
              );
              return;
            }
            if (_formKey.currentState!.validate()) {
              final currentUser = context.read<UserAuthProvider>().currentUser!;
              FoodItem temp = FoodItem(
                userId: currentUser.uid,
                userName:
                    currentUser.displayName ?? currentUser.email!.split('@')[0],
                title: _titleController.text.trim(),
                description: _descController.text.trim(),
                category: _selectedCategory!,
                quantity: int.parse(_quantityController.text.trim()),
                expirationDate: _selectedDate!,
                createdAt: widget.type == 'Add'
                    ? DateTime.now()
                    : widget.item!.createdAt,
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

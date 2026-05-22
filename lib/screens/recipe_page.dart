import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RecipeSuggestionPage extends StatefulWidget {
  final Stream<List<DocumentSnapshot>> foodStream;

  const RecipeSuggestionPage({super.key, required this.foodStream});

  @override
  State<RecipeSuggestionPage> createState() => _RecipeSuggestionPageState();
}

class _RecipeSuggestionPageState extends State<RecipeSuggestionPage> {
  List<DocumentSnapshot> _availableDocs = [];
  bool _isLoading = true;
  bool _hasError = false;
  StreamSubscription? _subscription;
  Timer? _timeoutTimer;

  @override
  void initState() {
    super.initState();
    _loadDataWithSafetyNet();
  }

  void _loadDataWithSafetyNet() {
    _subscription = widget.foodStream.listen((data) {
      if (mounted) {
        setState(() {
          _availableDocs = data;
          _isLoading = false;
        });
        _timeoutTimer?.cancel(); 
      }
    }, onError: (error) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    });

    _timeoutTimer = Timer(const Duration(seconds: 1), () async {
      if (_isLoading && mounted) {
        try {
          final fallbackData = await FirebaseFirestore.instance
              .collection('food_items')
              .orderBy('createdAt', descending: true)
              .limit(30)
              .get();

          if (mounted) {
            setState(() {
              _availableDocs = fallbackData.docs;
              _isLoading = false;
            });
          }
        } catch (e) {
          if (mounted) {
            setState(() {
              _hasError = true;
              _isLoading = false;
            });
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _timeoutTimer?.cancel();
    super.dispose();
  }

  List<String> _generateRecipes() {
    String allTitles = _availableDocs.map((doc) {
      var data = doc.data() as Map<String, dynamic>;
      return (data['title'] ?? '').toString().toLowerCase();
    }).join(" ");

    List<String> recipes = [];

    if (allTitles.contains("egg") && allTitles.contains("rice")) {
      recipes.add("Egg Fried Rice");
    }
    if (allTitles.contains("tomato") || allTitles.contains("garlic")) {
      recipes.add("Simple Tomato Pasta");
    }
    if (allTitles.contains("banana")) {
      recipes.add("Banana Pancakes");
    }
    if (allTitles.contains("chicken")) {
      recipes.add("Chicken Adobo");
    }
    if (allTitles.contains("pork") && allTitles.contains("soy")) {
      recipes.add("Pork Asado");
    }
    if (allTitles.contains("carrot") || allTitles.contains("cabbage")) {
      recipes.add("Vegetable Stir-fry");
    }

    if (recipes.isEmpty) {
      recipes.add("Creative Mix (Combine your available ingredients!)");
    }

    return recipes;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Recipe Ideas",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF8B3A3A),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_hasError) {
      return const Center(
        child: Text(
          "Error loading recipes.",
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
        ),
      );
    }

    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color(0xFF8B3A3A)),
            SizedBox(height: 16),
            Text("Scanning ingredients..."),
          ],
        ),
      );
    }

    if (_availableDocs.isEmpty) {
      return const Center(
        child: Text(
          "No ingredients available right now.\nPost items to see recipe ideas!",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    List<String> recipes = _generateRecipes();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: recipes.length,
      itemBuilder: (context, index) {
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: Color(0xFF8B3A3A), width: 1),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: const CircleAvatar(
              backgroundColor: Color(0xFF8B3A3A),
              child: Icon(Icons.restaurant_menu, color: Colors.white),
            ),
            title: Text(
              recipes[index],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF2C2C2C),
              ),
            ),
            subtitle: const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: Text(
                "Based on items currently available.",
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
        );
      },
    );
  }
}
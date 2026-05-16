import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../api/firebase_food_item_api.dart';
import '../models/food_item_model.dart';

class FoodItemProvider with ChangeNotifier {
  Stream<QuerySnapshot>? _foodItemsStream;
  FirebaseFoodItemApi firebaseService = FirebaseFoodItemApi();

  Stream<QuerySnapshot>? get foodItemStream => _foodItemsStream;

  void fetchFoodItems(String category) {
    _foodItemsStream = firebaseService.getFilteredFoodItems(category);
    notifyListeners();
  }

  void clearFoodItems() {
    _foodItemsStream = null;
    notifyListeners();
  }

  Future<void> addFoodItem(FoodItem item) async {
    await firebaseService.addFoodItem(item.toJson());
    notifyListeners();
  }

  Future<void> editFoodItem(String id, FoodItem updatedItem) async {
    await firebaseService.editFoodItem(id, updatedItem.toJson());
    notifyListeners();
  }

  Future<void> deleteFoodItem(String id) async {
    await firebaseService.deleteFoodItem(id);
    notifyListeners();
  }

  Future<void> toggleInterest(String id, String userId, bool isInterested) async {
    await firebaseService.toggleInterest(id, userId, isInterested);
    notifyListeners();
  }

  Future<void> reserveFoodItem(String id, String receiverId, String receiverName) async {
    await firebaseService.reserveFoodItem(id, receiverId, receiverName);
    notifyListeners();
  }
}
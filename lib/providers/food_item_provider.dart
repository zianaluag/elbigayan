import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../api/firebase_food_item_api.dart';
import '../models/food_item_model.dart';

class FoodItemProvider with ChangeNotifier {
  Stream<List<DocumentSnapshot>>? _foodItemsStream;
  FirebaseFoodItemApi firebaseService = FirebaseFoodItemApi();

  Stream<List<DocumentSnapshot>>? get foodItemStream => _foodItemsStream;

  void fetchLocalFoodItems(
    double? lat,
    double? lng,
    double radius,
    String category,
    List<String> userTags,
  ) {
    if (lat != null && lng != null) {
      _foodItemsStream = firebaseService.getLocalFoodItems(lat, lng, radius, category, userTags)
          .map((docs) => docs.cast<DocumentSnapshot>())
          .asBroadcastStream();
    } else {
      _foodItemsStream = firebaseService
          .getFilteredFoodItems(category)
          .map((snapshot) => snapshot.docs)
          .asBroadcastStream();
    }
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

  Future<void> toggleInterest(
    String id,
    String userId,
    bool isInterested,
  ) async {
    await firebaseService.toggleInterest(id, userId, isInterested);
    notifyListeners();
  }

  Future<void> reserveFoodItem(
    String id,
    String receiverId,
    String receiverName,
  ) async {
    await firebaseService.reserveFoodItem(id, receiverId, receiverName);
    notifyListeners();
  }

  Future<void> completeStatus(String id) async {
    await firebaseService.completeStatus(id);
    notifyListeners();
  }
}

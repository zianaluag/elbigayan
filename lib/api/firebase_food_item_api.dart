import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseFoodItemApi {
  FirebaseFirestore db = FirebaseFirestore.instance;

  Stream<QuerySnapshot> getFilteredFoodItems(String category) {
    if (category == 'All') {
      return db
          .collection("food_items")
          .orderBy('createdAt', descending: true)
          .limit(15)
          .snapshots();
    }
    return db
        .collection("food_items")
        .where("category", isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .limit(15)
        .snapshots();
  }

  Future<String> addFoodItem(Map<String, dynamic> foodItem) async {
    try {
      await db.collection("food_items").add(foodItem);
      return "Successfully added food item!";
    } on FirebaseException catch (e) {
      return "Error: ${e.code}, ${e.message}";
    }
  }

  Future<String> editFoodItem(
    String id,
    Map<String, dynamic> updatedFoodItem,
  ) async {
    try {
      await db.collection("food_items").doc(id).update(updatedFoodItem);
      return "Successfully updated food item!";
    } on FirebaseException catch (e) {
      return "Error: ${e.code}, ${e.message}";
    }
  }

  Future<String> deleteFoodItem(String id) async {
    try {
      await db.collection("food_items").doc(id).delete();
      return "Successfully deleted food item!";
    } on FirebaseException catch (e) {
      return "Error: ${e.code}, ${e.message}";
    }
  }

  Future<String> toggleInterest(
    String id,
    String userId,
    bool isInterested,
  ) async {
    try {
      if (isInterested) {
        await db.collection("food_items").doc(id).update({
          'interestedUsers': FieldValue.arrayRemove([userId]),
        });
      } else {
        await db.collection("food_items").doc(id).update({
          'interestedUsers': FieldValue.arrayUnion([userId]),
        });
      }
      return "Updated!";
    } on FirebaseException catch (e) {
      return "Error: ${e.code}, ${e.message}";
    }
  }

  Future<String> reserveFoodItem(String id, String receiverId, String receiverName) async {
    try {
      await db.collection("food_items").doc(id).update({
        'status': 'Reserved',
        'receiverId': receiverId,
        'receiverName': receiverName,
      });
      return "Successfully reserved!";
    } on FirebaseException catch (e) {
      return "Error: ${e.message}";
    }
  }
  
}

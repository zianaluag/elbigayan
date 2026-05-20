import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';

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

  Stream<List<DocumentSnapshot<Map<String, dynamic>>>> getLocalFoodItems(
    double lat,
    double lng,
    double radiusInKm,
    String categoryFilter,
    List<String> userTags,
  ) {
    final center = GeoFirePoint(GeoPoint(lat, lng));

    return GeoCollectionReference(db.collection('food_items')).subscribeWithin(
      center: center,
      radiusInKm: radiusInKm,
      field: 'geo',
      geopointFrom: (data) =>
          (data['geo'] as Map<String, dynamic>)['geopoint'] as GeoPoint,
      queryBuilder: (query) {
        if (categoryFilter == 'For You' && userTags.isNotEmpty) {
          return query.where('category', whereIn: userTags);
        } else if (categoryFilter != 'All' && categoryFilter != 'For You') {
          return query.where('category', isEqualTo: categoryFilter);
        }
        return query;
      },
      strictMode: true,
    );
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

  Future<String> reserveFoodItem(
    String id,
    String receiverId,
    String receiverName,
  ) async {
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

  Future<String> completeStatus(String id) async {
    try {
      await db.collection("food_items").doc(id).update({'status': 'Completed'});
      return "Transaction Completed!";
    } on FirebaseException catch (e) {
      return "Error: ${e.message}";
    }
  }
}

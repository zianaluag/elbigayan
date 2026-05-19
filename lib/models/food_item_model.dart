import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

class FoodItem {
  String? id;
  String userId;
  String userName;
  String title;
  String description;
  String category;
  String quantity;
  DateTime expirationDate;
  DateTime? createdAt;
  String status;
  String? imageUrl;
  String? imageUrl2;
  List<String> interestedUsers;
  String? receiverId;
  String? receiverName;
  double? latitude;
  double? longitude;
  Map<String, dynamic>? geo;
  String? address;

  FoodItem({
    this.id,
    required this.userId,
    required this.userName,
    required this.title,
    required this.description,
    required this.category,
    required this.quantity,
    required this.expirationDate,
    this.createdAt,
    this.status = "Available",
    this.imageUrl,
    required this.imageUrl2,
    this.interestedUsers = const [],
    this.receiverId,
    this.receiverName,
    this.latitude,
    this.longitude,
    this.geo,
    this.address,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'],
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? 'Anonymous',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      quantity: json['quantity']?.toString() ?? '',
      expirationDate: json['expirationDate'] != null
          ? (json['expirationDate'] as Timestamp).toDate()
          : DateTime.now(),
      createdAt: json['createdAt'] != null
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      status: json['status'] ?? 'Available',
      imageUrl: json['imageUrl'],
      imageUrl2: json['imageUrl2'],
      interestedUsers: List<String>.from(json['interestedUsers'] ?? []),
      receiverId: json['receiverId'],
      receiverName: json['receiverName'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      geo: json['geo'] as Map<String, dynamic>?,
      address: json['address'],
    );
  }

  static List<FoodItem> fromJsonArray(String jsonData) {
    final Iterable<dynamic> data = jsonDecode(jsonData);
    return data.map<FoodItem>((dynamic d) => FoodItem.fromJson(d)).toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'title': title,
      'description': description,
      'category': category,
      'quantity': quantity,
      'expirationDate': Timestamp.fromDate(expirationDate),
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'status': status,
      'imageUrl': imageUrl,
      'imageUrl2': imageUrl2,
      'interestedUsers': interestedUsers,
      'receiverId': receiverId,
      'receiverName': receiverName,
      'latitude': latitude,
      'longitude': longitude,
      'geo': geo,
      'address': address,
    };
  }
}

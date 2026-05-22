import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../api/notification_api.dart';
import '../models/food_item_model.dart';

class NotificationProvider with ChangeNotifier {
  final NotificationService _notifService;

  StreamSubscription? _subscription;
  bool _isFirstEmission = true;

  NotificationProvider(this._notifService);

  String _formatDistance(double meters) {
    if (meters < 1000) {
      return "${meters.round()}m";
    } else {
      return "${(meters / 1000).toStringAsFixed(1)}km";
    }
  }

  void startWatching({
    required String currentUserId,
    required double lat,
    required double lng,
    required double radius,
    required List<String> dietaryTags,
    required bool notifyNewItems,
  }) {
    _subscription?.cancel();

    if (!notifyNewItems || dietaryTags.isEmpty) return;

    _isFirstEmission = true;

    _subscription = FirebaseFirestore.instance
        .collection('food_items')
        .snapshots()
        .listen((snapshot) {
      // skip the initial load so we only react to new posts
      if (_isFirstEmission) {
        _isFirstEmission = false;
        return;
      }

      for (final change in snapshot.docChanges) {
        // only care about newly added documents
        if (change.type != DocumentChangeType.added) continue;

        final data = change.doc.data() as Map<String, dynamic>;
        final item = FoodItem.fromJson(data);

        // skip own posts
        if (item.userId == currentUserId) continue;

        // skip if category doesn't match any of the user's tags
        if (!dietaryTags.contains(item.category)) continue;

        // skip if item has no location
        if (item.latitude == null || item.longitude == null) continue;

        // skip if item is outside the user's discovery radius
        final distanceInKm = Geolocator.distanceBetween(
              lat,
              lng,
              item.latitude!,
              item.longitude!,
            ) /
            1000;
        if (distanceInKm > radius) continue;

        _notifService.showNewItem(
          "Nag-post ng ${item.title} si ${item.userName}!",
          "Nasa ${_formatDistance(distanceInKm * 1000)} lang mula sa'yo!",
        );
      }
    }, onError: (e) {
      print('[notif] stream error: $e');
    });
  }

  Future<void> setupNotifications() async {
    await _notifService.init();
    await _notifService.requestPermission();
  }

  void stopWatching() {
    _subscription?.cancel();
    _subscription = null;
    _isFirstEmission = true;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
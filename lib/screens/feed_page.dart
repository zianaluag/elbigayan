import 'recipe_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import '../models/food_item_model.dart';
import '../providers/food_item_provider.dart';
import '../providers/notification_provider.dart';
import 'modal_post.dart';
import 'drawer.dart';
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'verification_page.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../providers/message_provider.dart';
import 'dart:async';

class FeedPage extends StatefulWidget {
  final User user;
  const FeedPage({super.key, required this.user});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  int _currentIndex = 0;
  String _selectedFilter = 'All';
  List<String> _myDietaryTags = [];
  double _discoveryRadius = 10.0;
  double? _myLat;
  double? _myLng;
  final List<String> _categories = [
    'All',
    'For You',
    'Vegan',
    'Home-Cooked',
    'Raw Ingredients',
    'Halal',
    'Snack',
    'Other',
  ];
  bool _isUserVerified = false;
  bool _notifyNewItems = true;
  // live listener so verified status updates without leaving the feed
  StreamSubscription<DocumentSnapshot>? _verificationSub;

  @override
  void initState() {
    super.initState();
    _loadUserProfileData();
    _listenToVerification();
  }

  Future<void> _loadUserProfileData() async {
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(widget.user.uid)
        .get();
    if (doc.exists && doc.data() != null) {
      final data = doc.data() as Map<String, dynamic>;
      setState(() {
        if (data.containsKey('dietaryTags')) {
          _myDietaryTags = List<String>.from(data['dietaryTags']);
        }
        if (data.containsKey('discoveryRadius')) {
          _discoveryRadius = (data['discoveryRadius']).toDouble();
        }
        if (data.containsKey('latitude')) _myLat = data['latitude'];
        if (data.containsKey('longitude')) _myLng = data['longitude'];
        _isUserVerified = data['isVerified'] ?? false;
        _notifyNewItems = data['notifyNewItems'] ?? true;
      });

      if (mounted) {
        context.read<FoodItemProvider>().fetchLocalFoodItems(
          _myLat,
          _myLng,
          _discoveryRadius,
          _selectedFilter == 'For You' ? 'All' : _selectedFilter,
          _myDietaryTags,
        );

        if (_myLat != null && _myLng != null) {
          context.read<NotificationProvider>().startWatching(
            currentUserId: widget.user.uid,
            lat: _myLat!,
            lng: _myLng!,
            radius: _discoveryRadius,
            dietaryTags: _myDietaryTags,
            notifyNewItems: _notifyNewItems,
          );
        }
      }
    }
  }

  // keep _isUserVerified in sync with the user doc in firestore
  void _listenToVerification() {
    _verificationSub = FirebaseFirestore.instance
        .collection("users")
        .doc(widget.user.uid)
        .snapshots()
        .listen((doc) {
      if (!mounted || !doc.exists) return;
      final data = doc.data() as Map<String, dynamic>;
      setState(() {
        _isUserVerified = data['isVerified'] ?? false;
      });
    });
  }

  @override
  void dispose() {
    _verificationSub?.cancel();
    super.dispose();
  }

 String _getTimeAgo(DateTime? date) {
    if (date == null) return "JUST NOW";
    Duration diff = DateTime.now().difference(date);

    if (diff.isNegative) return "JUST NOW";
    if (diff.inDays > 0) {
      return diff.inDays == 1 ? "1 DAY AGO" : "${diff.inDays} DAYS AGO";
    }
    if (diff.inHours > 0) {
      return diff.inHours == 1 ? "1 HR AGO" : "${diff.inHours} HRS AGO";
    }
    if (diff.inMinutes > 0) {
      return diff.inMinutes == 1 ? "1 MIN AGO" : "${diff.inMinutes} MINS AGO";
    }
    return "JUST NOW";
  }

  String _getExpiryDate(DateTime? date) {
    if (date == null) return "Expired";
    Duration diff = date.difference(DateTime.now());
    int days = (diff.inSeconds / (24 * 60 * 60)).ceil();

    if (days <= 0) {
      return "0 days";
    } else if (days == 1) {
      return "1 day";
    } else {
      return "$days days";
    }
  }

  void _confirmInterest(FoodItem item, bool isCurrentlyInterested) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isCurrentlyInterested ? "Remove Interest?" : "Confirm Interest",
        ),
        content: Text(
          isCurrentlyInterested
              ? "Do you want to stop being interested in ${item.title}?"
              : "Are you sure you want to express interest in ${item.title}?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              context.read<FoodItemProvider>().toggleInterest(
                item.id!,
                widget.user.uid,
                isCurrentlyInterested,
              );
              Navigator.pop(context);
            },
            child: const Text("Confirm"),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(String itemId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          "Delete Post?",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          "Are you sure you want to permanently delete this post? This cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              context.read<FoodItemProvider>().deleteFoodItem(itemId);
              Navigator.pop(context);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  Future<String> _getUserNickname(String uid) async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    final data = doc.data();
    return data?['userName'] ?? 'Anonymous';
  }

  Widget _buildFeed(List<DocumentSnapshot> docs, int tabIndex) {
    List<DocumentSnapshot> sortedDocs = List.from(docs);

    sortedDocs.sort((a, b) {
      var dataA = a.data() as Map<String, dynamic>;
      var dataB = b.data() as Map<String, dynamic>;
      String statusA = dataA['status'] ?? 'Available';
      String statusB = dataB['status'] ?? 'Available';

      if (tabIndex == 1) {
        List interestedA = dataA['interestedUsers'] ?? [];
        List interestedB = dataB['interestedUsers'] ?? [];

        bool aHasRequests = interestedA.isNotEmpty;
        bool bHasRequests = interestedB.isNotEmpty;

        if (aHasRequests && !bHasRequests) return -1;
        if (!aHasRequests && bHasRequests) return 1;

        Timestamp? timeA = dataA['createdAt'];
        Timestamp? timeB = dataB['createdAt'];
        if (timeA != null && timeB != null) return timeB.compareTo(timeA);
        return 0;
      } else if (tabIndex == 0) {
        if (statusA == 'Reserved' && statusB != 'Reserved') return 1;
        if (statusA != 'Reserved' && statusB == 'Reserved') return -1;

        bool aMatches = _myDietaryTags.contains(dataA['category']);
        bool bMatches = _myDietaryTags.contains(dataB['category']);

        if (aMatches && !bMatches) return -1;
        if (!aMatches && bMatches) return 1;

        if (_myLat != null && _myLng != null) {
          double latA = dataA['latitude'] ?? 0.0;
          double lngA = dataA['longitude'] ?? 0.0;
          double latB = dataB['latitude'] ?? 0.0;
          double lngB = dataB['longitude'] ?? 0.0;

          if (latA != 0.0 && latB != 0.0) {
            double distA = Geolocator.distanceBetween(
              _myLat!,
              _myLng!,
              latA,
              lngA,
            );
            double distB = Geolocator.distanceBetween(
              _myLat!,
              _myLng!,
              latB,
              lngB,
            );

            int distanceComparison = distA.compareTo(distB);
            if (distanceComparison != 0) return distanceComparison;
          }
        }

        Timestamp? timeA = dataA['createdAt'];
        Timestamp? timeB = dataB['createdAt'];
        if (timeA != null && timeB != null) return timeB.compareTo(timeA);
        return 0;
      } else {
        if (statusA == 'Reserved' && statusB != 'Reserved') return -1;
        if (statusA != 'Reserved' && statusB == 'Reserved') return 1;

        Timestamp? timeA = dataA['createdAt'];
        Timestamp? timeB = dataB['createdAt'];
        if (timeA != null && timeB != null) return timeB.compareTo(timeA);
        return 0;
      }
    });

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      itemCount: sortedDocs.length,
      itemBuilder: ((context, index) {
        FoodItem foodItem = FoodItem.fromJson(
          sortedDocs[index].data() as Map<String, dynamic>,
        );
        foodItem.id = sortedDocs[index].id;
        bool isInterested = foodItem.interestedUsers.contains(widget.user.uid);
        bool isDietMatch = _myDietaryTags.contains(foodItem.category);

        String distanceString = "";
        if (_myLat != null &&
            _myLng != null &&
            foodItem.latitude != null &&
            foodItem.longitude != null) {
          double dist =
              Geolocator.distanceBetween(
                _myLat!,
                _myLng!,
                foodItem.latitude!,
                foodItem.longitude!,
              ) /
              1000;
          distanceString = "${dist.toStringAsFixed(1)} km away";
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(15),
            border: (isDietMatch && tabIndex != 1)
                ? Border.all(color: Colors.red, width: 2)
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.grey[300],
                        ),
                        clipBehavior: Clip.hardEdge,
                        child: foodItem.imageUrl != null && foodItem.imageUrl!.isNotEmpty
                            ? GestureDetector(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) => Dialog(
                                      backgroundColor: Colors.transparent,
                                      insetPadding: const EdgeInsets.all(10),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          InteractiveViewer(
                                            panEnabled: true,
                                            minScale: 0.5,
                                            maxScale: 4.0,
                                            child: Image.memory(
                                              base64Decode(foodItem.imageUrl!),
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                          Positioned(
                                            top: 0,
                                            right: 0,
                                            child: IconButton(
                                              icon: const Icon(
                                                Icons.cancel,
                                                color: Colors.white,
                                                size: 30,
                                              ),
                                              onPressed: () => Navigator.pop(context),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                                child: Image.memory(
                                  base64Decode(foodItem.imageUrl!),
                                  fit: BoxFit.cover,
                                  errorBuilder: (c, e, s) => const Icon(
                                    Icons.broken_image,
                                    color: Colors.grey,
                                  ),
                                ),
                              )
                            : const Icon(Icons.fastfood, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                "${foodItem.userName} | ${_getTimeAgo(foodItem.createdAt)} | Expires in ${_getExpiryDate(foodItem.expirationDate)}",
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          children: [
                            Text(
                              foodItem.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue[100],
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: Text(
                                foodItem.quantity,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.yellow[700],
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: Text(
                                foodItem.category.toLowerCase(),
                                style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          foodItem.description,
                          style: TextStyle(
                            fontSize: 11,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (distanceString.isNotEmpty)
                          Text(
                            distanceString,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),

                        if (foodItem.address != null)
                          Text(
                            foodItem.address!,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.blue,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  if (foodItem.userId != widget.user.uid &&
                      foodItem.status == 'Available')
                    ElevatedButton(
                      onPressed: _isUserVerified
                          ? () => _confirmInterest(foodItem, isInterested)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isUserVerified
                            ? (isInterested
                                  ? Colors.red
                                  : const Color(0xFF8B3A3A))
                            : Colors.grey,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      child: Text(
                        isInterested ? "UNINTERESTED" : "INTERESTED",
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else if (foodItem.status == 'Reserved' &&
                      foodItem.userId != widget.user.uid)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange[100],
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Text(
                        "RESERVED",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                    )
                  else if (foodItem.status == 'Completed')
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 21, 63, 30),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Text(
                        "COMPLETED",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),

                  if (tabIndex == 1) ...[
                    const SizedBox(width: 10),

                    IconButton(
                      icon: const Icon(
                        Icons.edit,
                        size: 20,
                        color: Colors.blue,
                      ),
                      onPressed: () => showDialog(
                        context: context,
                        builder: (context) =>
                            PostModal(type: 'Edit', item: foodItem),
                      ),
                    ),

                    IconButton(
                      icon: const Icon(
                        Icons.delete,
                        size: 20,
                        color: Colors.red,
                      ),
                      onPressed: () => _confirmDelete(foodItem.id!),
                    ),

                    if (foodItem.status == "Reserved")
                      IconButton(
                        icon: const Icon(
                          Icons.qr_code,
                          size: 20,
                          color: Colors.lightBlueAccent,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => QrPage(foodItem: foodItem),
                            ),
                          );
                        },
                      ),
                  ],
                ],
              ),
              if (tabIndex == 1) ...[
                const Divider(),
                if (foodItem.status == 'Available') ...[
                  const Text(
                    "Interested Users:",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 5),
                  if (foodItem.interestedUsers.isEmpty)
                    const Text(
                      "No responses yet",
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    )
                  else
                    ...foodItem.interestedUsers.map(
                      (uid) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: InterestedUserTile(
                          userId: uid,
                          onAssign: (username) async {
                            context.read<FoodItemProvider>().reserveFoodItem(
                              foodItem.id!,
                              uid,
                              username,
                            );

                            final interestedUserName = await _getUserNickname(
                              uid,
                            );

                            context.read<MessageProvider>().assignUserToItem(
                              itemId: foodItem.id!,
                              publisherId: widget.user.uid,
                              interestedUserId: uid,
                              publisherName: foodItem.userName,
                              interestedUserName: interestedUserName,
                              itemTitle: foodItem.title,
                            );
                          },
                        ),
                      ),
                    ),
                ] else if (foodItem.status == 'Reserved') ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lock, size: 14, color: Colors.orange),
                        const SizedBox(width: 5),
                        Text(
                          "Reserved for @${foodItem.receiverName}",
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange[800],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ],
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    Stream<List<DocumentSnapshot>>? foodItemsStream = context
        .watch<FoodItemProvider>()
        .foodItemStream;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: const Color(0xFF8B3A3A),
        elevation: 0,
        toolbarHeight: 80,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Row(
          children: [
            Container(
              height: 50,
              width: 50,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.hardEdge,
              child: Image.asset(
                'lib/assets/elbigayan_logo.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.restaurant, color: Color(0xFF8B3A3A)),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.lightbulb, color: Colors.amber, size: 35),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      RecipeSuggestionPage(foodStream: foodItemsStream!),
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: IconButton(
              icon: const Icon(
                Icons.qr_code_scanner,
                color: Colors.white,
                size: 50,
              ),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ScannerPage()),
                );

                if (mounted && result != null) {
                  print("Scanned: $result");
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ScannedPage()),
                  );
                }
              },
            ),
          ),
        ],
      ),
      drawer: DrawerWidget(user: widget.user),
      body: Column(
        children: [
          if (!_isUserVerified)
            Container(
              width: double.infinity,
              color: const Color(0xFF8B3A3A),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      "Get verified to post and request items",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF8B3A3A),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(0, 30),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const VerificationPage(),
                        ),
                      ).then((_) => _loadUserProfileData());
                    },
                    child: const Text(
                      "Verify",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(10),
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B3A3A),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedFilter,
                    icon: const Icon(
                      Icons.arrow_drop_down,
                      color: Colors.white,
                    ),
                    dropdownColor: const Color(0xFF8B3A3A),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    items: _categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (val) {
                      setState(() => _selectedFilter = val!);
                      context.read<FoodItemProvider>().fetchLocalFoodItems(
                        _myLat,
                        _myLng,
                        _discoveryRadius,
                        _selectedFilter == 'For You' ? 'All' : _selectedFilter,
                        _myDietaryTags,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<DocumentSnapshot>>(
              stream: foodItemsStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text("No Items Found in Your Area"),
                  );
                }

                var allDocs = snapshot.data!;

                if (_selectedFilter == 'For You') {
                  allDocs = allDocs.where((d) {
                    var data = d.data() as Map<String, dynamic>;
                    return _myDietaryTags.contains(data['category']);
                  }).toList();
                }

                var community = allDocs
                    .where(
                      (d) =>
                          (d.data() as Map<String, dynamic>)['userId'] !=
                              widget.user.uid &&
                          (d.data() as Map<String, dynamic>)['status'] !=
                              'Completed',
                    )
                    .toList();

                var mine = allDocs
                    .where(
                      (d) =>
                          (d.data() as Map<String, dynamic>)['userId'] ==
                          widget.user.uid,
                    )
                    .toList();

                var interested = allDocs.where((d) {
                  var data = d.data() as Map<String, dynamic>;
                  return (List<String>.from(
                    data['interestedUsers'] ?? [],
                  )).contains(widget.user.uid);
                }).toList();

                if (_currentIndex == 0) return _buildFeed(community, 0);
                if (_currentIndex == 1) return _buildFeed(mine, 1);
                return _buildFeed(interested, 2);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isUserVerified
            ? () => showDialog(
                context: context,
                builder: (context) => const PostModal(type: 'Add'),
              )
            : null,
        backgroundColor: _isUserVerified
            ? const Color(0xFF8B3A3A)
            : Colors.grey,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.people), label: "Community"),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: "My Posts",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.handshake),
            label: "Interested",
          ),
        ],
      ),
    );
  }
}

class InterestedUserTile extends StatelessWidget {
  final String userId;
  final Function(String) onAssign;

  const InterestedUserTile({
    super.key,
    required this.userId,
    required this.onAssign,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection("users").doc(userId).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        var data = snapshot.data!.data() as Map<String, dynamic>?;
        String username = data?['username'] ?? 'Anonymous';
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "@$username",
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              ElevatedButton(
                onPressed: () => onAssign(username),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text("Assign", style: TextStyle(fontSize: 11)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class QrPage extends StatefulWidget {
  final FoodItem foodItem;

  const QrPage({super.key, required this.foodItem});

  @override
  State<QrPage> createState() => _QrPageState();
}

class _QrPageState extends State<QrPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("QR Code")),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: QrImageView(
            data: "${widget.foodItem.id!}validqr",
            version: QrVersions.auto,
            size: 200,
            gapless: false,
            dataModuleStyle: const QrDataModuleStyle(
              dataModuleShape: QrDataModuleShape.square,
              color: Colors.black,
            ),
            eyeStyle: const QrEyeStyle(
              eyeShape: QrEyeShape.square,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}

class ScannerPage extends StatelessWidget {
  const ScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    bool cooldown = false;
    return Scaffold(
      appBar: AppBar(title: const Text("QR Scanner")),
      body: MobileScanner(
        onDetect: (capture) async {
          if (cooldown) return;

          final barcode = capture.barcodes.first;
          final code_with_validation = barcode.rawValue;
          final verification = code_with_validation!.substring(
            code_with_validation.length - 7,
          );
          final code = code_with_validation.substring(
            0,
            code_with_validation.length - 7,
          );

          cooldown = true;

          if (verification == "validqr") {
            print(code);
            print(code);
            print(code);
            print(code);
            context.read<FoodItemProvider>().completeStatus(code);
            Navigator.pop(context, code);
            return;
          } else {
            Fluttertoast.showToast(msg: "Invalid QR");
            await Future.delayed(const Duration(seconds: 2));

            cooldown = false;
          }
        },
      ),
    );
  }
}

class ScannedPage extends StatefulWidget {
  const ScannedPage({super.key});

  @override
  State<ScannedPage> createState() => _ScannedPageState();
}

class _ScannedPageState extends State<ScannedPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                size: 140,
                color: Color(0xFF8B3A3A),
              ),

              const SizedBox(height: 20),

              const Text(
                "Transaction Verified",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8B3A3A),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Thank you for using Elbigayan.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

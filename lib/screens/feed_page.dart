import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food_item_model.dart';
import '../providers/food_item_provider.dart';
import 'modal_post.dart';
import 'drawer.dart';

class FeedPage extends StatefulWidget {
  final User user;
  const FeedPage({super.key, required this.user});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  String _selectedFilter = 'All';
  final List<String> _categories = [
    'All',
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FoodItemProvider>().fetchFoodItems(_selectedFilter);
    });
  }

  String _getTimeAgo(DateTime? date) {
    if (date == null) return "JUST NOW";
    Duration diff = DateTime.now().difference(date);
    if (diff.isNegative) return "JUST NOW";
    if (diff.inDays > 0) return "${diff.inDays} DAY AGO";
    if (diff.inHours > 0) return "${diff.inHours} HR AGO";
    if (diff.inMinutes > 0) return "${diff.inMinutes} MIN AGO";
    return "JUST NOW";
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

  Widget _buildFeed(List<QueryDocumentSnapshot> docs, bool isMyPostsTab) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      itemCount: docs.length,
      itemBuilder: ((context, index) {
        FoodItem foodItem = FoodItem.fromJson(
          docs[index].data() as Map<String, dynamic>,
        );
        foodItem.id = docs[index].id;
        bool isInterested = foodItem.interestedUsers.contains(widget.user.uid);

        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F2F2),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.grey[300],
                ),
                child: foodItem.imageUrl != null
                    ? Image.network(foodItem.imageUrl!, fit: BoxFit.cover)
                    : const Icon(Icons.broken_image, color: Colors.grey),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 8,
                          backgroundColor: Colors.black,
                          child: Icon(
                            Icons.person,
                            size: 10,
                            color: Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          "${foodItem.userName} | ${_getTimeAgo(foodItem.createdAt)} | ${foodItem.interestedUsers.length} INTERESTED",
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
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
                            "${foodItem.quantity}x",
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
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton(
                          onPressed: () =>
                              _confirmInterest(foodItem, isInterested),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isInterested
                                ? Colors.red
                                : const Color(0xFF8B3A3A),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            isInterested ? "UNINTERESTED" : "INTERESTED",
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (isMyPostsTab)
                          Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, size: 20),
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
                                onPressed: () => showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text("Delete Post"),
                                    content: Text(
                                      "Are you sure you want to delete '${foodItem.title}'?",
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text("Cancel"),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          context
                                              .read<FoodItemProvider>()
                                              .deleteFoodItem(foodItem.id!);
                                          Navigator.pop(context);
                                        },
                                        child: const Text("Delete"),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    Stream<QuerySnapshot>? foodItemsStream = context
        .watch<FoodItemProvider>()
        .foodItemStream;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.white,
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
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: "Community"),
              Tab(text: "My Posts"),
              Tab(text: "Interested"),
            ],
          ),
        ),
        drawer: DrawerWidget(user: widget.user),
        body: Column(
          children: [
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
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() => _selectedFilter = val!);
                        context.read<FoodItemProvider>().fetchFoodItems(
                          _selectedFilter,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder(
                stream: foodItemsStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError)
                    return Center(child: Text("Error: ${snapshot.error}"));
                  if (snapshot.connectionState == ConnectionState.waiting)
                    return const Center(child: CircularProgressIndicator());
                  if (!snapshot.hasData || snapshot.data?.docs.isEmpty == true)
                    return const Center(child: Text("No Items Found"));

                  var allDocs = snapshot.data!.docs;
                  var community = allDocs
                      .where(
                        (d) =>
                            (d.data() as Map<String, dynamic>)['userId'] !=
                            widget.user.uid,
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

                  return TabBarView(
                    children: [
                      _buildFeed(community, false),
                      _buildFeed(mine, true),
                      _buildFeed(interested, false),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => showDialog(
            context: context,
            builder: (context) => const PostModal(type: 'Add'),
          ),
          backgroundColor: const Color(0xFF8B3A3A),
          foregroundColor: Colors.white,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

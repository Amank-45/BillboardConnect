
import 'dart:async';

import 'package:billboards/feature/filters/FilterBottomSheet.dart';
import 'package:billboards/feature/filters/filter_notifier.dart';
import 'package:billboards/feature/screens/add_billboards/add_billboard_screen.dart';
import 'package:billboards/feature/screens/billboard_details/view/billboard_details_screen.dart';
import 'package:billboards/feature/screens/cart/view/cart_screen.dart';
import 'package:billboards/feature/service/firebase_service.dart';
import 'package:billboards/ui/views/faqs/faqs.dart';
import 'package:billboards/ui/views/favorite/favorite_screen.dart';
import 'package:billboards/ui/views/home/billboard_image_slider.dart';
import 'package:billboards/ui/views/profile/profile_screen.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:billboards/ui/widgets/dashboard/app_footer.dart';
import 'package:billboards/ui/widgets/dashboard/dashboard_appbar.dart';
import 'package:billboards/ui/widgets/dashboard/filter_buttons.dart';
import 'package:billboards/ui/widgets/dashboard/search_bar.dart';
import 'package:billboards/ui/widgets/sidebar/sidebar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;

class BillboardWithUser {
  final Map<String, dynamic> billboard;
  final Map<String, dynamic> user;

  BillboardWithUser({required this.billboard, required this.user});
}

enum SortOption {
  latest,
  priceLowToHigh,
  priceHighToLow,
}

final searchQueryProvider = StateProvider<String>((ref) => '');
final sortOptionProvider = StateProvider<SortOption>((ref) => SortOption.latest);
final favoriteBillboardsProvider = StateProvider<Set<String>>((ref) => {});

final billboardsWithUserProvider = StreamProvider.autoDispose<List<BillboardWithUser>>((ref) {
  final sortOption = ref.watch(sortOptionProvider);
  final filterState = ref.watch(filterNotifierProvider);
  final searchQuery = ref.watch(searchQueryProvider).toLowerCase().trim();

  final billboardsStream = FirebaseService().getBillboardsStream(
    sortOption: sortOption,
    filter: filterState,
  );

  return billboardsStream.asyncMap((billboards) async {
    if (billboards.isEmpty) {
      return <BillboardWithUser>[];
    }


    final userIds = billboards.map((b) => b['user_id'] as String).toSet().toList();
    final usersSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .where(FieldPath.documentId, whereIn: userIds)
        .get();

    final usersMap = {
      for (var doc in usersSnapshot.docs) doc.id: doc.data(),
    };

    final combinedList = billboards.map((billboard) {
      final userId = billboard['user_id'];
      final userData = usersMap[userId] ?? {'name': 'Deleted User', 'profile_url': ''};

      return BillboardWithUser(billboard: billboard, user: userData);
    }).toList();

    if (searchQuery.isEmpty) {
      return combinedList;
    }
    return combinedList.where((item) {
      final searchName = (item.billboard['search_name'] as String?)?.toLowerCase() ?? '';
      return searchName.contains(searchQuery);
    }).toList();
  });
});
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late TextEditingController _searchController;
  late FocusNode _searchFocusNode;
  Timer? _debounce;


  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
    Future.microtask(() => _loadInitialFavorites());

  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }
  void _onSearchChanged(String query) {
    // Agar pehle se koi timer chal raha hai, to usay cancel kar do
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    // Ek naya timer shuru karo
    _debounce = Timer(const Duration(milliseconds: 500), () {
      // 500ms ke baad, provider ko update karo
      if (mounted) {
        ref.read(searchQueryProvider.notifier).state = query;
      }
    });
  }

  void _loadInitialFavorites() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    final favs = await FirebaseService().fetchFavorites(userId);
    final favIds = favs.map((e) => e['billboard_id'] as String).toSet();

    if (mounted) {
      ref.read(favoriteBillboardsProvider.notifier).state = favIds;
    }
  }
  void _toggleFavorite(WidgetRef ref, Map<String, dynamic> billboard) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    final firebaseService = FirebaseService();
    final String billboardId = billboard['billboard_id'];
    final currentFavorites = ref.read(favoriteBillboardsProvider);

    // Optimistic UI update
    if (currentFavorites.contains(billboardId)) {
      ref.read(favoriteBillboardsProvider.notifier).update((state) => state..remove(billboardId));
      await firebaseService.removeFromFavorites(userId: userId, billboardId: billboardId);
    } else {
      ref.read(favoriteBillboardsProvider.notifier).update((state) => state..add(billboardId));
      await firebaseService.addToFavorites(userId: userId, billboardId: billboardId, billboardData: billboard);
    }
  }
  void _showSortBottomSheet(BuildContext context, WidgetRef ref) {
    // Current selected option get karein taake radio button pehle se select ho
    final currentSortOption = ref.read(sortOptionProvider);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        // StateProvider ko yahan use karein taake bottom sheet mein UI update ho
        return Consumer(
          builder: (context, innerRef, child) {
            final selectedOption = innerRef.watch(sortOptionProvider);
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sort By', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  RadioListTile<SortOption>(
                    title: const Text('Latest First'),
                    value: SortOption.latest,
                    groupValue: selectedOption,
                    onChanged: (value) {
                      ref.read(sortOptionProvider.notifier).state = value!;
                      Navigator.pop(context);
                    },
                  ),
                  RadioListTile<SortOption>(
                    title: const Text('Price: Low to High'),
                    value: SortOption.priceLowToHigh,
                    groupValue: selectedOption,
                    onChanged: (value) {
                      ref.read(sortOptionProvider.notifier).state = value!;
                      Navigator.pop(context);
                    },
                  ),
                  RadioListTile<SortOption>(
                    title: const Text('Price: High to Low'),
                    value: SortOption.priceHighToLow,
                    groupValue: selectedOption,
                    onChanged: (value) {
                      ref.read(sortOptionProvider.notifier).state = value!;
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    final billboardsAsyncValue = ref.watch(billboardsWithUserProvider);
    final favoriteBillboardIds = ref.watch(favoriteBillboardsProvider);
    final searchQuery = ref.watch(searchQueryProvider);


    final _scaffoldKey = GlobalKey<ScaffoldState>();


    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      key: _scaffoldKey,
      appBar: DashboardAppBar(
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
        onFavoritesPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => FavoriteScreen())),
      ),
      drawer: Sidebar(),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(billboardsWithUserProvider),
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              children: [
                SearchBarWidget(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                ),
                FilterButtons(
                  onSortPressed: () => _showSortBottomSheet(context, ref),
                  onFilterPressed: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (context) => const FilterBottomSheet()),
                  onAllPressed: () {
                    ref.read(sortOptionProvider.notifier).state = SortOption.latest;
                    ref.read(filterNotifierProvider.notifier).clearFilters();

                    _searchController.clear();
                    ref.read(searchQueryProvider.notifier).state = '';
                  },

                ),

                billboardsAsyncValue.when(
                  loading: () => const Center(heightFactor: 10, child: CircularProgressIndicator()),
                  error: (err, stack) => Center(child: Text('Error: $err')),
                  data: (billboards) {
                    if (billboards.isEmpty) {
                      if (searchQuery.isNotEmpty) {
                        return Center(
                          heightFactor: 10,
                          child: Text("No results found for '$searchQuery'"),
                        );
                      }
                      return const Center(
                        heightFactor: 10,
                        child: Text('No billboards available.'),
                      );
                    }
          
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: billboards.length,
                      itemBuilder: (context, index) {
                        final item = billboards[index];
                        final billboard = item.billboard;
                        final user = item.user;

                        final timeAgo = formatTimeAgo(billboard['created_at']);
                        final isFavorite = favoriteBillboardIds.contains(billboard['billboard_id']);

                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                          decoration: BoxDecoration(
                            color: AppColors.backgoundclr,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.3),
                                blurRadius: 5,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundImage: NetworkImage(user['profile_url'] ?? ''),
                                      onBackgroundImageError: (exception, stackTrace) {
                                      },
                                      radius: 20,
                                      child: (user['profile_url'] == null || user['profile_url'].isEmpty)
                                          ? const Icon(Icons.person, size: 20)
                                          : null,
                                    ),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          user['name'] ?? 'User Name',
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          timeAgo,
                                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Stack(
                                  children: [
                                    BillboardImageSlider(
                                      image1: billboard['image1_url'],
                                      image2: billboard['image2_url'],
                                    ),
                                    Positioned(
                                      top: 10,
                                      right: 10,
                                      child: IconButton(
                                        icon: Icon(
                                          isFavorite ? Icons.favorite : Icons.favorite_border,
                                          color: isFavorite ? AppColors.primary : AppColors.surface,
                                          size: 30,
                                        ),
                                        onPressed: () => _toggleFavorite(ref, billboard),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 15),
                                Text(
                                  '${billboard['name']}',
                                  style: TextStyle(color: Colors.grey.shade900, fontWeight: FontWeight.bold, fontSize: 18),
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${billboard['price_after_commission']} PKR',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:  AppColors.primary,
                                        foregroundColor: AppColors.surface,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => BillboardDetailsScreen(billboard: billboard),
                                          ),
                                        );
                                      },
                                      child: const Text('Buy', style: TextStyle(fontSize: 14)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigation(
        onHomePressed: () => ref.invalidate(billboardsWithUserProvider),
        onCartPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CartScreen())),
        onFabPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => AddBillboardScreen())),
        onMessagesPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FAQScreen())),
        onProfilePressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProfileScreen())),
      ),
    );
  }
}

// Helper function
String formatTimeAgo(Timestamp? timestamp) {
  if (timestamp == null) {
    return 'Just now';
  }
  return timeago.format(timestamp.toDate());
}
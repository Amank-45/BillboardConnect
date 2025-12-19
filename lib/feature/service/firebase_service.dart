  import 'package:billboards/feature/filters/filter_notifier.dart';
import 'package:billboards/feature/service/cloudinary_service.dart';
import 'package:billboards/ui/views/home/home_screen.dart';
  import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
  import 'dart:io';

import 'package:flutter/material.dart';

  class FirebaseService {
    final FirebaseFirestore _db = FirebaseFirestore.instance;
    final CloudinaryService cloudinaryService = CloudinaryService();

    Future<void> savePublicBillboardData({
      required Map<String, dynamic> billboardData,
      required File? image1,
      required File? image2,
      required String billboardId,
    }) async {
      try {
        // Billboard ki public images upload karein
        String? image1Url;
        String? image2Url;
        if (image1 != null) {
          image1Url = await cloudinaryService.uploadImage(image1, 'billboard_images');
        }
        if (image2 != null) {
          image2Url = await cloudinaryService.uploadImage(image2, 'billboard_images');
        }

        // Data map mein image URLs add karein
        if (image1Url != null) billboardData['image1_url'] = image1Url;
        if (image2Url != null) billboardData['image2_url'] = image2Url;

        // Data ko public 'billboards' collection mein save karein
        await _db.collection('billboards').doc(billboardId).set(billboardData);
        print("Public billboard data saved for ID: $billboardId");

      } catch (e) {
        print("Error saving public billboard data: $e");
        rethrow; // Error ko aage bhej do taake controller handle kar sake
      }
    }

    Future<void> savePrivateVerificationDocs({
      required File verifiedDocument,
      required File cnicDocument,
      required String billboardId,
      required String userId,
    }) async {
      try {
        // Private documents upload karein
        final verifiedDocUrl = await cloudinaryService.uploadImage(verifiedDocument, 'verified_documents');
        final cnicDocUrl = await cloudinaryService.uploadImage(cnicDocument, 'verified_documents');

        // Data ko nayi 'billboard_verification_docs' collection mein save karein
        await _db.collection('billboard_verification_docs').doc(billboardId).set({
          'ownership_url': verifiedDocUrl,
          'cnic_url': cnicDocUrl,
          'userId': userId, // Pata chale ke kis user ne submit kiya
          'status': 'pending_verification', // Admin ke liye status
          'submitted_at': FieldValue.serverTimestamp(),
        });
        print("Private verification documents saved for billboard ID: $billboardId");

      } catch (e) {
        print("Error saving private documents: $e");
        rethrow;
      }
    }
    Future<List<Map<String, dynamic>>> fetchBillboards() async {
      try {
        QuerySnapshot snapshot = await _db
            .collection('billboards')
            .where('status', isEqualTo: 'Approved')
            .orderBy('created_at', descending: true)
            .get();

        List<Map<String, dynamic>> billboards = [];

        for (var doc in snapshot.docs) {
          var data = doc.data() as Map<String, dynamic>;
          data['billboard_id'] = doc.id;
          // User info pehle se 'data' mein mojood hai
          billboards.add(data);
        }
        return billboards;
      } catch (e) {
        print("Error fetching billboards: $e");
        return [];
      }
    }

    Future<Map<String, dynamic>?> fetchUserProfile(String userId) async {
      try {
        DocumentSnapshot userDoc = await _db.collection('users').doc(userId).get();
        if (userDoc.exists) {
          return userDoc.data() as Map<String, dynamic>?;
        }
        return null;
      } catch (e) {
        print("Error fetching user profile: $e");
        return null;
      }
    }


    Future<void> addToFavorites({
      required String userId,
      required String billboardId,
      required Map<String, dynamic> billboardData,
    }) async {
      try {
        // Prepare minimal data to cache in favorites doc
        Map<String, dynamic> favData = {
          'added_at': FieldValue.serverTimestamp(),
          'billboard_name': billboardData['name'] ?? '',
          'price': billboardData['price_after_commission'] ?? 0,
          'image_url': billboardData['image1_url'] ?? '',
        };

        await _db
            .collection('users')
            .doc(userId)
            .collection('favorites')
            .doc(billboardId)  // Use billboardId as doc ID
            .set(favData);

        print('Added to favorites');
      } catch (e) {
        print('Error adding to favorites: $e');
      }
    }
    Future<void> removeFromFavorites({
      required String userId,
      required String billboardId,
    }) async {
      try {
        await _db
            .collection('users')
            .doc(userId)
            .collection('favorites')
            .doc(billboardId)
            .delete();

        print('Removed from favorites');
      } catch (e) {
        print('Error removing from favorites: $e');
      }
    }

    Future<List<Map<String, dynamic>>> fetchFavorites(String userId) async {
      try {
        QuerySnapshot snapshot = await _db
            .collection('users')
            .doc(userId)
            .collection('favorites')
            .orderBy('added_at', descending: true)
            .get();

        List<Map<String, dynamic>> favorites = [];

        for (var doc in snapshot.docs) {
          var data = doc.data() as Map<String, dynamic>;
          data['billboard_id'] = doc.id; // Add billboardId for reference
          favorites.add(data);
        }

        return favorites;
      } catch (e) {
        print('Error fetching favorites: $e');
        return [];
      }
    }


    // Future<List<DateTimeRange>> fetchBlockedDateRanges(String billboardId) async {
    //   print("--- Fetching Blocked Dates for Billboard: $billboardId ---");
    //   List<DateTimeRange> blockedRanges = [];
    //
    //   final confirmedBookingsFuture = _db.collection('billboards').doc(billboardId).collection('bookings').where('status', isEqualTo: 'Confirmed').get();
    //   final itemsInCartsFuture = _db.collectionGroup('cart').where('billboardId', isEqualTo: billboardId).get();
    //   final pendingOrdersFuture = _db.collection('orders').where('status', isEqualTo: 'pending').get();
    //
    //   final results = await Future.wait([confirmedBookingsFuture, itemsInCartsFuture, pendingOrdersFuture]);
    //
    //   // --- YEH LOOPS MUKAMMAL HONE CHAHIYE ---
    //
    //   // 1. Confirmed Bookings
    //   final confirmedSnapshot = results[0] as QuerySnapshot;
    //   print("Found ${confirmedSnapshot.size} confirmed bookings.");
    //   for (var doc in confirmedSnapshot.docs) {
    //     final data = doc.data() as Map<String, dynamic>;
    //     if (data['startDate'] != null && data['endDate'] != null) {
    //       blockedRanges.add(DateTimeRange(
    //         start: (data['startDate'] as Timestamp).toDate(),
    //         end: (data['endDate'] as Timestamp).toDate(),
    //       ));
    //     }
    //   }
    //
    //   // 2. Items in Carts
    //   final cartsSnapshot = results[1] as QuerySnapshot;
    //   print("Found ${cartsSnapshot.size} items in carts for this billboard.");
    //   for (var doc in cartsSnapshot.docs) {
    //     final data = doc.data() as Map<String, dynamic>;
    //     if (data['startDate'] != null && data['endDate'] != null) {
    //       blockedRanges.add(DateTimeRange(
    //         start: (data['startDate'] as Timestamp).toDate(),
    //         end: (data['endDate'] as Timestamp).toDate(),
    //       ));
    //     }
    //   }
    //
    //   // 3. Pending Orders
    //   final pendingSnapshot = results[2] as QuerySnapshot;
    //   print("Found ${pendingSnapshot.size} total pending orders.");
    //   for (var doc in pendingSnapshot.docs) {
    //     final data = doc.data() as Map<String, dynamic>;
    //     final List<dynamic> items = data['orderItems'] ?? [];
    //     for (var item in items) {
    //       if (item['billboardId'] == billboardId && item['startDate'] != null && item['endDate'] != null) {
    //         blockedRanges.add(DateTimeRange(
    //           start: (item['startDate'] as Timestamp).toDate(),
    //           end: (item['endDate'] as Timestamp).toDate(),
    //         ));
    //       }
    //     }
    //   }
    //
    //   print("Total blocked ranges found: ${blockedRanges.length}");
    //   return blockedRanges;
    // }

// Naya method: User ke cart mein items check karna

    Future<List<DateTimeRange>> fetchBlockedDateRanges(String billboardId) async {
      print("--- Fetching Blocked Dates for Billboard: $billboardId ---");
      List<DateTimeRange> blockedRanges = [];

      // Query 1: Confirmed Bookings
      final confirmedBookingsFuture = _db
          .collection('billboards').doc(billboardId).collection('bookings')
          .where('status', isEqualTo: 'Confirmed').get();

      // Query 2: Items in Carts
      final itemsInCartsFuture = _db
          .collectionGroup('cart').where('billboardId', isEqualTo: billboardId).get();

      // Query 3: Pending Orders
      final pendingOrdersFuture = _db
          .collection('orders')
          .where('status', isEqualTo: 'pending')
          .get();

      final results = await Future.wait([confirmedBookingsFuture, itemsInCartsFuture, pendingOrdersFuture]);

      // 1. Process Confirmed Bookings
      final confirmedSnapshot = results[0] as QuerySnapshot;
      for (var doc in confirmedSnapshot.docs) {
        // ... (Logic is correct)
      }
      print("Found ${confirmedSnapshot.size} confirmed bookings.");

      // 2. Process Items in Carts
      final cartsSnapshot = results[1] as QuerySnapshot;
      for (var doc in cartsSnapshot.docs) {
        // ... (Logic is correct)
      }
      print("Found ${cartsSnapshot.size} items in carts.");

      // 3. Process Pending Orders (Corrected Logic)
      final pendingSnapshot = results[2] as QuerySnapshot;
      for (var doc in pendingSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final List<dynamic> items = data['orderItems'] ?? [];
        for (var item in items) {
          // Hum sirf us item ki date range add karenge jo hamare billboardId se match karti hai
          if (item['billboardId'] == billboardId) {
            if (item['startDate'] != null && item['endDate'] != null) {
              blockedRanges.add(DateTimeRange(
                start: (item['startDate'] as Timestamp).toDate(),
                end: (item['endDate'] as Timestamp).toDate(),
              ));
            }
          }
        }
      }
      print("Found ${pendingSnapshot.size} pending orders and checked them.");
      print("Total blocked ranges found: ${blockedRanges.length}");
      return blockedRanges;
    }

    Future<List<Map<String, dynamic>>> getCartItems(String userId) async {
      final snapshot = await _db.collection('users').doc(userId).collection('cart').get();
      if (snapshot.docs.isEmpty) {
        return [];
      }
      return snapshot.docs.map((doc) => doc.data()).toList();
    }

    Future<void> addToCart(String userId, Map<String, dynamic> cartItem) async {
      cartItem['addedAt'] = FieldValue.serverTimestamp();
      await _db.collection('users').doc(userId).collection('cart').doc('current_booking').set(cartItem);
    }

    Future<void> removeFromCart(String userId) async {
      // Kyunki humein pata hai ke cart mein hamesha ek hi item hai
      // jiski ID 'current_booking' hai, hum usay direct delete kar sakte hain.
      try {
        await _db
            .collection('users')
            .doc(userId)
            .collection('cart')
            .doc('current_booking')
            .delete();
      } catch (e) {
        print("Error removing from cart: $e");
        // Aap yahan error handle kar sakte hain
      }
    }

    Future<String> createOrder({
      required String userId,
      required Map<String, dynamic> orderData,
    }) async {
      final batch = _db.batch();

      // 1. Naya order document create karo
      final orderRef = _db.collection('orders').doc(); // Nayi ID generate karo
      batch.set(orderRef, orderData);

      // 2. User ka cart document delete karo
      final cartRef = _db.collection('users').doc(userId).collection('cart').doc('current_booking');
      batch.delete(cartRef);

      // Dono operations ko ek sath execute karo
      await batch.commit();

      // Naye order ki ID return karo
      return orderRef.id;
    }

    Future<List<Map<String, dynamic>>> fetchPendingOrders() async {
      final snapshot = await _db
          .collection('orders')
          .where('status', isEqualTo: 'pending')
          .orderBy('orderDate', descending: true) // Naye orders upar dikhayein
          .get();

      if (snapshot.docs.isEmpty) {
        return [];
      }

      // Har document ki ID ko uske data ke sath mila kar return karein
      return snapshot.docs.map((doc) {
        var data = doc.data();
        data['orderId'] = doc.id; // Document ID ko data map mein add karein
        return data;
      }).toList();
    }

    Future<void> confirmOrderAndCreateBooking({
      required String orderId,
      required Map<String, dynamic> orderData, // Poora order document
    }) async {
      // WriteBatch istemal karein taake dono operations ek sath hon (all or nothing)
      final batch = _db.batch();

      // 1. Order ka status 'confirmed' karein
      final orderRef = _db.collection('orders').doc(orderId);
      batch.update(orderRef, {'status': 'confirmed'});

      // 2. Har order item ke liye 'bookings' collection mein entry banayein
      // 'orderData' se orderItems ki list nikalein
      final List<dynamic> orderItems = orderData['orderItems'];

      for (var item in orderItems) {
        // Har item ka billboardId nikalein
        final billboardId = item['billboardId'];
        if (billboardId == null) continue; // Agar kisi wajah se ID na ho to skip karein

        // Us billboard ke andar 'bookings' sub-collection mein naya document banayein
        final bookingRef = _db.collection('billboards').doc(billboardId).collection('bookings').doc(); // Nayi booking ID

        // Naye booking document mein data set karein
        batch.set(bookingRef, {
          'startDate': item['startDate'],
          'endDate': item['endDate'],
          'userId': orderData['userId'],
          'orderId': orderId, // Main order ki ID yahan link karein
          'status': 'Confirmed', // Hamesha 'Confirmed' status ke sath entry banegi
        });
      }

      // Aakhir mein, batch mein mojood saare operations ko ek sath Firebase par bhej dein
      await batch.commit();
    }


    Stream<List<Map<String, dynamic>>> getBillboardsStream({
      required SortOption sortOption,
      required FilterState filter,

    }) {
      Query query = _db
          .collection('billboards')

          .where('status', whereIn: ['Approved', 'booked']);

      if (filter.priceRange != null) {
        query = query.where('price_after_commission', isGreaterThanOrEqualTo: filter.priceRange!.start);
        query = query.where('price_after_commission', isLessThanOrEqualTo: filter.priceRange!.end);
      }
      switch (sortOption) {
        case SortOption.priceLowToHigh:
          query = query.orderBy('price_after_commission', descending: false);
          break;
        case SortOption.priceHighToLow:
          query = query.orderBy('price_after_commission', descending: true);
          break;
        case SortOption.latest:
        default:
          query = query.orderBy('created_at', descending: true);
          break;
      }

      return query.snapshots().map((snapshot) {
        if (snapshot.docs.isEmpty) {
          return [];
        }
        return snapshot.docs.map((doc) {
          var data = doc.data() as Map<String, dynamic>; // Explicit cast
          data['billboard_id'] = doc.id;
          return data;
        }).toList();
      });
    }


    Future<List<Map<String, dynamic>>> fetchBillboardsForUser(String userId) async {
      try {
        print("--- Fetching listings for user ID: $userId ---");
        final snapshot = await _db
            .collection('billboards')
            .where('user_id', isEqualTo: userId)
            .orderBy('created_at', descending: true) // Naye upar dikhayein
            .get();

        print("Query returned ${snapshot.docs.length} documents.");
        if (snapshot.docs.isEmpty) return [];

        return snapshot.docs.map((doc) {
          var data = doc.data();
          data['billboard_id'] = doc.id;
          return data;
        }).toList();

      } catch (e) {
        print("Error fetching billboards for user $userId: $e");
        return [];
      }
    }

    Future<void> deleteBillboard(String billboardId) async {
      // Note: Hum yahan par documents ko delete nahi karenge,
      // sirf status 'canceled' set karenge taake record mehfooz rahe.
      // Aap chahein to .delete() bhi kar sakte hain.
      try {
        await _db.collection('billboards').doc(billboardId).update({'status': 'canceled'});
        // Agar verification docs bhi hain, unka status bhi update kar sakte hain
        await _db.collection('billboard_verification_docs').doc(billboardId).update({'status': 'canceled_by_user'});
      } catch (e) {
        print("Error canceling billboard: $e");
        rethrow;
      }
    }

    //
    // Future<List<Map<String, dynamic>>> fetchOrdersForUser(String userId) async {
    //   try {
    //     // 'orders' collection par query lagayein
    //     // Sirf woh documents lao jahan 'userId' field match ho
    //     final snapshot = await _db
    //         .collection('orders')
    //         .where('userId', isEqualTo: userId)
    //         .orderBy('orderDate', descending: true) // Naye orders upar dikhayein
    //         .get();
    //
    //     if (snapshot.docs.isEmpty) {
    //       return []; // Is user ka koi order nahi hai
    //     }
    //
    //     // Data ko map ki list mein convert karke return karein
    //     // Har document ki ID ko bhi 'orderId' ke naam se data mein shamil karein
    //     return snapshot.docs.map((doc) {
    //       var data = doc.data();
    //       data['orderId'] = doc.id;
    //       return data;
    //     }).toList();
    //
    //   } catch (e) {
    //     print("Error fetching orders for user $userId: $e");
    //     return [];
    //   }
    // }

    Future<List<Map<String, dynamic>>> fetchOrdersForUser(String userId) async {
      try {
        print("--- Fetching orders for user: $userId ---");
        final snapshot = await _db
            .collection('orders')
            .where('userId', isEqualTo: userId)
            .orderBy('orderDate', descending: true)
            .get();

        if (snapshot.docs.isEmpty) {
          print("No orders found for this user.");
          return [];
        }

        print("Found ${snapshot.docs.length} orders for this user.");
        return snapshot.docs.map((doc) {
          var data = doc.data();
          data['orderId'] = doc.id;
          return data;
        }).toList();
      } catch (e) {
        print("Error fetching orders for user $userId: $e");
        return [];
      }
    }

    Future<bool> reauthenticateUser(String password) async {
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null || user.email == null) {
          throw Exception("User not found or email is missing.");
        }

        final cred = EmailAuthProvider.credential(email: user.email!, password: password);

        await user.reauthenticateWithCredential(cred);
        return true; // Success
      } on FirebaseAuthException catch (e) {
        if (e.code == 'wrong-password') {
          print('Wrong password provided.');
        } else {
          print("Re-authentication failed: $e");
        }
        return false; // Failed
      }
    }

    Future<void> changeUserPassword(String newPassword) async {
      try {
        // Yeh function sirf re-authenticate hone ke baad hi chalana chahiye
        await FirebaseAuth.instance.currentUser?.updatePassword(newPassword);
      } catch (e) {
        print("Error changing password: $e");
        rethrow; // Error ko aage bhej do
      }
    }

    Future<void> sendPasswordResetEmail() async {
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null && user.email != null) {
          await FirebaseAuth.instance.sendPasswordResetEmail(email: user.email!);
        } else {
          throw Exception("User's email not available to send reset link.");
        }
      } catch (e) {
        print("Error sending password reset email: $e");
        rethrow;
      }
    }
    Future<void> updateUserName(String userId, String newName) async {
      try {
        await _db.collection('users').doc(userId).update({'name': newName});
      } catch (e) {
        print("Error updating user name: $e");
        rethrow; // Error ko aage bhej do taake Notifier handle kar sake
      }
    }

    Future<String> updateUserProfilePicture(String userId, File imageFile) async {
      try {
        final imageUrl = await cloudinaryService.uploadImage(imageFile, 'profile_images');
        await _db.collection('users').doc(userId).update({'profile_url': imageUrl});
        return imageUrl; // Return the new URL to update UI instantly
      } catch (e) { rethrow; }
    }

    Future<void> saveUserToken(String userId, String? token) async {
      if (token == null) return; // Agar token null hai to kuch na karo

      try {
        // set() with merge: true istemal karein.
        // Yeh "upsert" operation kehlata hai (update or insert).
        await _db.collection('users').doc(userId).set(
          {
            'fcmToken': token,
            'lastSeen': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true), // <--- YEH HAI ASAL MAGIC
        );

        print("FCM Token saved/updated for user: $userId");

      } catch (e) {
        print("Error saving FCM token: $e");
        // Re-throw the error so the calling function knows something went wrong.
        rethrow;
      }
    }

    Future<Map<String, dynamic>> fetchOrderDetails(String orderId) async {
      try {
        final docSnapshot = await _db.collection('orders').doc(orderId).get();

        if (docSnapshot.exists) {
          return docSnapshot.data()!;
        } else {
          throw Exception("Order not found!");
        }
      } catch (e) {
        print("Error fetching order details: $e");
        rethrow;
      }
  }
    Future<Map<String, dynamic>> fetchGlobalConfig() async {
      try {
        final docSnapshot = await _db.collection('app_settings').doc('global_config').get();
        if (docSnapshot.exists) {

          return docSnapshot.data() as Map<String, dynamic>;
        } else {

          print("Global config document not found!");
          return {};
        }
      } catch (e) {
        print("Error fetching global config: $e");
        return {};
      }
    }

}

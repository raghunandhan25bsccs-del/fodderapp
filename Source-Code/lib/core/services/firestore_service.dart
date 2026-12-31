import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../features/group_orders/domain/models/group_order.dart';
import '../../features/marketplace/domain/models/fodder_product.dart';
import '../../features/orders/domain/models/delivery_booking.dart';
import '../../features/profile/domain/models/user_profile.dart';
import '../../features/seller/domain/models/seller_profile.dart';

/// Cloud Firestore service managing `users`, `products`, `sellers`,
/// `bookings`, and `group_orders` collections.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore}) : _firestore = firestore;

  static FirestoreService instance = FirestoreService();

  static const String usersCollection = 'users';
  static const String productsCollection = 'products';
  static const String sellersCollection = 'sellers';
  static const String bookingsCollection = 'bookings';
  static const String groupOrdersCollection = 'group_orders';

  final FirebaseFirestore? _firestore;

  FirebaseFirestore? get _db {
    try {
      if (Firebase.apps.isEmpty) return null;
      return _firestore ?? FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  String get currentUserId {
    try {
      if (Firebase.apps.isEmpty) return 'demo-user';
      return FirebaseAuth.instance.currentUser?.uid ?? 'demo-user';
    } catch (_) {
      return 'demo-user';
    }
  }

  // Users
  Future<void> saveUserProfile(UserProfile profile, {String? uid}) async {
    final db = _db;
    if (db == null) return;
    try {
      await db
          .collection(usersCollection)
          .doc(uid ?? currentUserId)
          .set(profile.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore saveUserProfile skipped: $e');
    }
  }

  // Products
  Future<void> saveProduct(FodderProduct product) async {
    final db = _db;
    if (db == null) return;
    try {
      await db
          .collection(productsCollection)
          .doc(product.id)
          .set(product.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore saveProduct skipped: $e');
    }
  }

  Future<void> deleteProduct(String productId) async {
    final db = _db;
    if (db == null) return;
    try {
      await db.collection(productsCollection).doc(productId).delete();
    } catch (e) {
      debugPrint('Firestore deleteProduct skipped: $e');
    }
  }

  // Sellers
  Future<void> saveSellerProfile(SellerProfile seller, {String? uid}) async {
    final db = _db;
    if (db == null) return;
    try {
      await db
          .collection(sellersCollection)
          .doc(uid ?? currentUserId)
          .set(seller.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore saveSellerProfile skipped: $e');
    }
  }

  // Bookings
  Future<void> saveBooking(DeliveryBooking booking) async {
    final db = _db;
    if (db == null) return;
    try {
      await db
          .collection(bookingsCollection)
          .doc(booking.bookingId)
          .set(booking.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore saveBooking skipped: $e');
    }
  }

  Future<void> updateBookingStatus(
    String bookingId,
    OrderStatus status,
  ) async {
    final db = _db;
    if (db == null) return;
    try {
      await db
          .collection(bookingsCollection)
          .doc(bookingId)
          .update({'status': status.name});
    } catch (e) {
      debugPrint('Firestore updateBookingStatus skipped: $e');
    }
  }

  // Group Orders
  Future<void> saveGroupOrder(GroupOrder order) async {
    final db = _db;
    if (db == null) return;
    try {
      await db
          .collection(groupOrdersCollection)
          .doc(order.id)
          .set(order.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore saveGroupOrder skipped: $e');
    }
  }

  Future<void> addGroupOrderMember(
    String groupId,
    GroupOrderMember member,
  ) async {
    final db = _db;
    if (db == null) return;
    try {
      await db.collection(groupOrdersCollection).doc(groupId).update({
        'members': FieldValue.arrayUnion([member.toMap()]),
      });
    } catch (e) {
      debugPrint('Firestore addGroupOrderMember skipped: $e');
    }
  }
}

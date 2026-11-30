import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';
import '../models/trip_model.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';

class FirestoreService {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(AppConstants.usersCollection);

  CollectionReference<Map<String, dynamic>> get _trips =>
      _firestore.collection(AppConstants.tripsCollection);

  Future<void> saveUserProfile(UserModel user) async {
    FirebaseService.ensureInitialized();
    try {
      await _users.doc(user.id).set(user.toMap(), SetOptions(merge: true));
      debugPrint('[FirestoreService] Saved user profile for ${user.id}: ${user.name} (${user.email})');
    } catch (e) {
      debugPrint('[FirestoreService] Failed to save user profile: $e');
      throw Exception('Failed to save user profile: $e');
    }
  }

  Future<UserModel?> getUserProfile(String userId) async {
    if (!FirebaseService.isInitialized) return null;
    try {
      final doc = await _users.doc(userId).get();
      if (!doc.exists || doc.data() == null) {
        debugPrint('[FirestoreService] No user profile found for $userId');
        return null;
      }
      debugPrint('[FirestoreService] User profile data for $userId: ${doc.data()}');
      return UserModel.fromMap(doc.data()!, doc.id);
    } catch (e) {
      debugPrint('[FirestoreService] Failed to fetch user profile: $e');
      throw Exception('Failed to fetch user profile: $e');
    }
  }

  Stream<List<String>> getWishlistIds(String userId) {
    if (!FirebaseService.isInitialized) {
      return Stream.value(const <String>[]);
    }

    return _users.doc(userId).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return <String>[];
      final ids = (data['wishlistIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          <String>[];
      debugPrint('[FirestoreService] Wishlist IDs for $userId: $ids');
      return ids;
    });
  }

  Future<void> toggleWishlist(String userId, String destinationId) async {
    FirebaseService.ensureInitialized();
    try {
      final doc = await _users.doc(userId).get();
      final data = doc.data() ?? <String, dynamic>{};
      final currentIds = (data['wishlistIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          <String>[];

      if (currentIds.contains(destinationId)) {
        currentIds.remove(destinationId);
      } else {
        currentIds.add(destinationId);
      }

      await _users.doc(userId).set(
        {'wishlistIds': currentIds},
        SetOptions(merge: true),
      );
      debugPrint('[FirestoreService] Updated wishlist for $userId: $currentIds');
    } catch (e) {
      debugPrint('[FirestoreService] Failed to update wishlist: $e');
      throw Exception('Failed to update wishlist: $e');
    }
  }

  Stream<List<TripModel>> getMyTrips(String userId) {
    if (!FirebaseService.isInitialized) {
      return Stream.value(const <TripModel>[]);
    }

    return _trips.where('userId', isEqualTo: userId).snapshots().map((snapshot) {
      final list = snapshot.docs.map((document) {
        return TripModel.fromMap(document.data(), document.id);
      }).toList();

      list.sort((a, b) => a.startDate.compareTo(b.startDate));
      debugPrint(
        '[FirestoreService] Loaded ${list.length} trips for $userId: '
        '${list.map((t) => '${t.id}:${t.title} (${t.destination})').toList()}',
      );
      return list;
    });
  }

  Future<void> createTrip(TripModel trip) async {
    FirebaseService.ensureInitialized();
    try {
      final docRef = await _trips.add(trip.toMap());
      debugPrint('[FirestoreService] Created trip ${docRef.id}: ${trip.title} -> ${trip.destination}');
    } catch (e) {
      debugPrint('[FirestoreService] Failed to create trip: $e');
      throw Exception('Failed to create trip: $e');
    }
  }

  Future<void> updateTrip(TripModel trip) async {
    FirebaseService.ensureInitialized();
    try {
      await _trips.doc(trip.id).update({
        'title': trip.title,
        'destination': trip.destination,
        'startDate': Timestamp.fromDate(trip.startDate),
        'endDate': Timestamp.fromDate(trip.endDate),
        'travellers': trip.travellers,
        'budget': trip.budget,
        'notes': trip.notes,
        'themeStyle': trip.themeStyle,
      });
      debugPrint('[FirestoreService] Updated trip ${trip.id}: ${trip.title}');
    } catch (e) {
      debugPrint('[FirestoreService] Failed to update trip: $e');
      throw Exception('Failed to update trip: $e');
    }
  }

  Future<void> deleteTrip(String tripId) async {
    FirebaseService.ensureInitialized();
    try {
      await _trips.doc(tripId).delete();
      debugPrint('[FirestoreService] Deleted trip $tripId');
    } catch (e) {
      debugPrint('[FirestoreService] Failed to delete trip: $e');
      throw Exception('Failed to delete trip: $e');
    }
  }
}

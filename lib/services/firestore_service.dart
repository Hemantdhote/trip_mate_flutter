import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/app_constants.dart';
import '../models/trip_model.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';

class FirestoreService {
  FirebaseFirestore get firestore => FirebaseFirestore.instance;

  CollectionReference get users =>
      firestore.collection(AppConstants.usersCollection);

  CollectionReference get trips =>
      firestore.collection(AppConstants.tripsCollection);

  Future<void> saveUserProfile(UserModel user) async {
    FirebaseService.ensureInitialized();

    await users.doc(user.id).set(
          user.toMap(),
          SetOptions(merge: true),
        );
  }

  Future<UserModel?> getUserProfile(String userId) async {
    if (!FirebaseService.isInitialized) {
      return null;
    }

    DocumentSnapshot document = await users.doc(userId).get();

    if (document.exists && document.data() != null) {
      return UserModel.fromMap(
        document.data() as Map<String, dynamic>,
        document.id,
      );
    }

    return null;
  }

  Stream<List<TripModel>> getMyTrips(String userId) {
    if (!FirebaseService.isInitialized) {
      return const Stream.empty();
    }

    return trips.where('userId', isEqualTo: userId).snapshots().map((snapshot) {
      List<TripModel> tripList = [];

      for (var document in snapshot.docs) {
        TripModel trip = TripModel.fromMap(
          document.data() as Map<String, dynamic>,
          document.id,
        );
        tripList.add(trip);
      }

      tripList.sort((a, b) => a.startDate.compareTo(b.startDate));
      return tripList;
    });
  }

  Future<void> createTrip(TripModel trip) async {
    FirebaseService.ensureInitialized();
    await trips.add(trip.toMap());
  }

  Future<void> updateTrip(TripModel trip) async {
    FirebaseService.ensureInitialized();

    await trips.doc(trip.id).update({
      'title': trip.title,
      'destination': trip.destination,
      'startDate': Timestamp.fromDate(trip.startDate),
      'endDate': Timestamp.fromDate(trip.endDate),
      'travellers': trip.travellers,
      'budget': trip.budget,
      'notes': trip.notes,
    });
  }

  Future<void> deleteTrip(String tripId) async {
    FirebaseService.ensureInitialized();
    await trips.doc(tripId).delete();
  }
}

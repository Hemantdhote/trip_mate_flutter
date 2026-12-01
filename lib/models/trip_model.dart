import 'package:cloud_firestore/cloud_firestore.dart';

class TripModel {
  final String id;
  final String userId;
  final String title;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final int travellers;
  final String budget;
  final String notes;
  final String imageUrl;
  final DateTime? createdAt;

  const TripModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.travellers,
    required this.budget,
    required this.notes,
    this.imageUrl = '',
    this.createdAt,
  });

  int get totalDays {
    int days = endDate.difference(startDate).inDays + 1;
    if (days < 1) {
      return 1;
    }
    return days;
  }

  factory TripModel.fromMap(Map<String, dynamic> map, String documentId) {
    return TripModel(
      id: documentId,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      destination: map['destination'] ?? '',
      startDate: parseDate(map['startDate']) ?? DateTime.now(),
      endDate: parseDate(map['endDate']) ?? DateTime.now(),
      travellers: (map['travellers'] ?? 1).toInt(),
      budget: map['budget'] ?? '',
      notes: map['notes'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      createdAt: parseDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'destination': destination,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'travellers': travellers,
      'budget': budget,
      'notes': notes,
      'imageUrl': imageUrl,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  static DateTime? parseDate(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    } else if (value is DateTime) {
      return value;
    } else if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}

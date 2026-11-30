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
  final String themeStyle;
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
    this.themeStyle = 'ocean',
    this.createdAt,
  });

  int get totalDays {
    final days = endDate.difference(startDate).inDays + 1;
    return days < 1 ? 1 : days;
  }

  bool get isCompleted {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return endDate.isBefore(today);
  }

  factory TripModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    return TripModel(
      id: documentId,
      userId: map['userId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      destination: map['destination'] as String? ?? '',
      startDate: _parseDate(map['startDate']) ?? DateTime.now(),
      endDate: _parseDate(map['endDate']) ?? DateTime.now(),
      travellers: (map['travellers'] as num?)?.toInt() ?? 1,
      budget: map['budget'] as String? ?? '',
      notes: map['notes'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      themeStyle: map['themeStyle'] as String? ?? 'ocean',
      createdAt: _parseDate(map['createdAt']),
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
      'themeStyle': themeStyle,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  TripModel copyWith({
    String? title,
    String? destination,
    DateTime? startDate,
    DateTime? endDate,
    int? travellers,
    String? budget,
    String? notes,
    String? imageUrl,
    String? themeStyle,
  }) {
    return TripModel(
      id: id,
      userId: userId,
      title: title ?? this.title,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      travellers: travellers ?? this.travellers,
      budget: budget ?? this.budget,
      notes: notes ?? this.notes,
      imageUrl: imageUrl ?? this.imageUrl,
      themeStyle: themeStyle ?? this.themeStyle,
      createdAt: createdAt,
    );
  }

  static DateTime? _parseDate(dynamic value) {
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

class DestinationModel {
  final String id;
  final String name;
  final String country;
  final String tagline;
  final String description;
  final String category;
  final double rating;
  final int savesCount;
  final String bestTimeToVisit;
  final List<String> experiences;
  final String imageUrl;
  final bool isPopular;
  final bool isRecommended;

  const DestinationModel({
    required this.id,
    required this.name,
    required this.country,
    required this.tagline,
    required this.description,
    required this.category,
    required this.rating,
    required this.savesCount,
    required this.bestTimeToVisit,
    required this.experiences,
    required this.imageUrl,
    this.isPopular = false,
    this.isRecommended = false,
  });

  factory DestinationModel.fromMap(Map<String, dynamic> map, String documentId) {
    List<String> experienceList = [];
    if (map['experiences'] is List) {
      for (var item in map['experiences']) {
        experienceList.add(item.toString());
      }
    }

    return DestinationModel(
      id: documentId,
      name: map['name'] ?? '',
      country: map['country'] ?? '',
      tagline: map['tagline'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      rating: (map['rating'] ?? 4.5).toDouble(),
      savesCount: (map['savesCount'] ?? 0).toInt(),
      bestTimeToVisit: map['bestTimeToVisit'] ?? '',
      experiences: experienceList,
      imageUrl: map['imageUrl'] ?? '',
      isPopular: map['isPopular'] ?? false,
      isRecommended: map['isRecommended'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'country': country,
      'tagline': tagline,
      'description': description,
      'category': category,
      'rating': rating,
      'savesCount': savesCount,
      'bestTimeToVisit': bestTimeToVisit,
      'experiences': experiences,
      'imageUrl': imageUrl,
      'isPopular': isPopular,
      'isRecommended': isRecommended,
    };
  }
}

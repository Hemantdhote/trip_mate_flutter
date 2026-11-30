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
  final String themeStyle;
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
    this.themeStyle = 'ocean',
    this.isPopular = false,
    this.isRecommended = false,
  });

  factory DestinationModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    return DestinationModel(
      id: documentId,
      name: map['name'] as String? ?? '',
      country: map['country'] as String? ?? '',
      tagline: map['tagline'] as String? ?? '',
      description: map['description'] as String? ?? '',
      category: map['category'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 4.5,
      savesCount: (map['savesCount'] as num?)?.toInt() ?? 0,
      bestTimeToVisit: map['bestTimeToVisit'] as String? ?? '',
      experiences: (map['experiences'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      imageUrl: map['imageUrl'] as String? ?? '',
      themeStyle: map['themeStyle'] as String? ?? 'ocean',
      isPopular: map['isPopular'] as bool? ?? false,
      isRecommended: map['isRecommended'] as bool? ?? false,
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
      'themeStyle': themeStyle,
      'isPopular': isPopular,
      'isRecommended': isRecommended,
    };
  }
}

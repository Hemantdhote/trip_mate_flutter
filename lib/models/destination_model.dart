class DestinationModel {
  final String name;
  final String country;
  final String tagline;
  final String description;
  final String category;
  final double rating;
  final int savesCount;
  final List<String> experiences;
  final String imageUrl;

  const DestinationModel({
    required this.name,
    required this.country,
    required this.tagline,
    required this.description,
    required this.category,
    required this.rating,
    required this.savesCount,
    required this.experiences,
    required this.imageUrl,
  });
}

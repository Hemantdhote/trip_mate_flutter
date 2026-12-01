import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/destination_model.dart';

class DestinationService {
  Future<List<DestinationModel>> fetchDestinations({
    String? category,
    String? query,
  }) async {
    String searchText = 'popular travel destinations';

    if (query != null && query.isNotEmpty) {
      searchText = query;
    }

    if (category != null && category.toLowerCase() != 'all') {
      searchText = '$searchText $category';
    }

    final url = Uri.https(
      'en.wikivoyage.org',
      '/w/api.php',
      {
        'action': 'query',
        'generator': 'search',
        'gsrsearch': searchText,
        'gsrlimit': '12',
        'prop': 'pageimages|extracts|description',
        'format': 'json',
      },
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return getDestinationsFromJson(response.body, category);
    } else {
      throw Exception('Failed to load destinations');
    }
  }

  List<DestinationModel> getDestinationsFromJson(
    String responseBody, [
    String? requestedCategory,
  ]) {
    final data = jsonDecode(responseBody);

    final pages = data['query']?['pages'];

    if (pages == null) {
      return [];
    }

    List<DestinationModel> destinations = [];

    for (var page in pages.values) {
      final id = page['pageid'].toString();
      final name = page['title'] ?? '';
      final description = page['description'] ?? '';
      final extract = page['extract'] ?? '';

      String imageUrl = '';

      if (page['thumbnail'] != null) {
        imageUrl = page['thumbnail']['source'] ?? '';
      }

      String category = requestedCategory ?? 'City';

      if (category.toLowerCase() == 'all') {
        category = 'City';
      }

      if (requestedCategory == null || requestedCategory == 'all') {
        String text = '$name $description $extract'.toLowerCase();

        if (text.contains('beach') || text.contains('island')) {
          category = 'Beach';
        } else if (text.contains('mountain') || text.contains('peak')) {
          category = 'Mountain';
        } else if (text.contains('forest') || text.contains('lake')) {
          category = 'Nature';
        } else if (text.contains('trek') || text.contains('adventure')) {
          category = 'Adventure';
        }
      }

      String country = 'Worldwide';

      if (description.contains(',')) {
        country = description.split(',').last.trim();
      }

      List<String> experiences = ['Sightseeing', 'Culture', 'Local Food'];

      if (category == 'Beach') {
        experiences = ['Beaches', 'Coastline', 'Water Sports'];
      } else if (category == 'Mountain') {
        experiences = ['Hiking', 'Scenic Views', 'Trails'];
      } else if (category == 'Nature') {
        experiences = ['National Parks', 'Lakes', 'Wildlife'];
      } else if (category == 'Adventure') {
        experiences = ['Outdoor Sports', 'Trekking', 'Exploration'];
      }

      DestinationModel destination = DestinationModel(
        id: id,
        name: name,
        country: country,
        tagline: description.isNotEmpty ? description : 'Travel destination',
        description: extract.isNotEmpty ? extract : 'Explore $name with TripMate.',
        category: category,
        rating: 0.0,
        savesCount: 0,
        bestTimeToVisit: 'Not available',
        experiences: experiences,
        imageUrl: imageUrl,
        isPopular: false,
        isRecommended: false,
      );

      destinations.add(destination);
    }

    return destinations;
  }
}

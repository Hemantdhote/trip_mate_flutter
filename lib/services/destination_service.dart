import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../data/dummy_api_data.dart';
import '../models/destination_model.dart';

class _DestinationSeed {
  final String id;
  final String wikiSlug;
  final String fallbackName;
  final String country;
  final String category;
  final double rating;
  final int savesCount;
  final String bestTimeToVisit;
  final List<String> experiences;
  final String themeStyle;
  final bool isPopular;
  final bool isRecommended;

  const _DestinationSeed({
    required this.id,
    required this.wikiSlug,
    required this.fallbackName,
    required this.country,
    required this.category,
    required this.rating,
    required this.savesCount,
    required this.bestTimeToVisit,
    required this.experiences,
    required this.themeStyle,
    required this.isPopular,
    required this.isRecommended,
  });
}

class DestinationService {
  static const String _baseUrl =
      'https://en.wikivoyage.org/api/rest_v1/page/summary';
  static const Map<String, String> _headers = {
    'User-Agent': 'TripMateFlutterApp/1.0 (https://tripmate.app)',
    'Accept': 'application/json',
  };
  static const Duration _requestTimeout = Duration(seconds: 6);

  static const List<_DestinationSeed> _seeds = [
    _DestinationSeed(
      id: 'bali',
      wikiSlug: 'Bali',
      fallbackName: 'Bali, Indonesia',
      country: 'Indonesia',
      category: 'Beach',
      rating: 4.8,
      savesCount: 1240,
      bestTimeToVisit: 'April - October',
      experiences: ['Beaches', 'Temples', 'Nature'],
      themeStyle: 'ocean',
      isPopular: true,
      isRecommended: false,
    ),
    _DestinationSeed(
      id: 'swiss_alps',
      wikiSlug: 'Swiss_Alps',
      fallbackName: 'Swiss Alps',
      country: 'Switzerland',
      category: 'Mountain',
      rating: 4.9,
      savesCount: 980,
      bestTimeToVisit: 'June - September',
      experiences: ['Hiking', 'Scenic Trains', 'Lakes'],
      themeStyle: 'mountain',
      isPopular: true,
      isRecommended: true,
    ),
    _DestinationSeed(
      id: 'amalfi_coast',
      wikiSlug: 'Amalfi_Coast',
      fallbackName: 'Amalfi Coast',
      country: 'Italy',
      category: 'Beach',
      rating: 4.7,
      savesCount: 860,
      bestTimeToVisit: 'May - September',
      experiences: ['Boat Tours', 'Coastal Walks', 'Food'],
      themeStyle: 'ocean',
      isPopular: false,
      isRecommended: true,
    ),
    _DestinationSeed(
      id: 'lake_bled',
      wikiSlug: 'Bled',
      fallbackName: 'Lake Bled',
      country: 'Slovenia',
      category: 'Nature',
      rating: 4.8,
      savesCount: 740,
      bestTimeToVisit: 'May - October',
      experiences: ['Rowing', 'Castle Views', 'Trails'],
      themeStyle: 'mountain',
      isPopular: true,
      isRecommended: false,
    ),
    _DestinationSeed(
      id: 'kyoto',
      wikiSlug: 'Kyoto',
      fallbackName: 'Kyoto',
      country: 'Japan',
      category: 'City',
      rating: 4.9,
      savesCount: 1120,
      bestTimeToVisit: 'March - May',
      experiences: ['Temples', 'Tea Houses', 'Gardens'],
      themeStyle: 'mountain',
      isPopular: true,
      isRecommended: true,
    ),
    _DestinationSeed(
      id: 'queenstown',
      wikiSlug: 'Queenstown_(New_Zealand)',
      fallbackName: 'Queenstown',
      country: 'New Zealand',
      category: 'Adventure',
      rating: 4.8,
      savesCount: 690,
      bestTimeToVisit: 'December - March',
      experiences: ['Bungee', 'Kayaking', 'Trekking'],
      themeStyle: 'mountain',
      isPopular: false,
      isRecommended: true,
    ),
    _DestinationSeed(
      id: 'santorini',
      wikiSlug: 'Santorini',
      fallbackName: 'Santorini',
      country: 'Greece',
      category: 'Beach',
      rating: 4.9,
      savesCount: 1410,
      bestTimeToVisit: 'May - October',
      experiences: ['Sunsets', 'Caldera Views', 'Sailing'],
      themeStyle: 'ocean',
      isPopular: true,
      isRecommended: false,
    ),
    _DestinationSeed(
      id: 'banff',
      wikiSlug: 'Banff',
      fallbackName: 'Banff',
      country: 'Canada',
      category: 'Nature',
      rating: 4.8,
      savesCount: 910,
      bestTimeToVisit: 'June - September',
      experiences: ['Lakes', 'Wildlife', 'Mountain Trails'],
      themeStyle: 'mountain',
      isPopular: false,
      isRecommended: true,
    ),
  ];

  static List<DestinationModel>? _cachedDestinations;
  static Future<List<DestinationModel>>? _inFlightFetch;

  Future<List<DestinationModel>> fetchDestinations({
    String? category,
    String? query,
    bool forceRefresh = false,
  }) async {
    try {
      List<DestinationModel> all;
      if (!forceRefresh && _cachedDestinations != null) {
        all = _cachedDestinations!;
      } else {
        _inFlightFetch ??= _loadFromApiWithFallback().whenComplete(() {
          _inFlightFetch = null;
        });
        all = await _inFlightFetch!;
        _cachedDestinations = all;
      }

      return _applyFilters(all, category: category, query: query);
    } catch (e) {
      debugPrint('[DestinationService] Error loading destinations: $e');
      throw Exception('Failed to load destinations: $e');
    }
  }

  Future<List<DestinationModel>> _loadFromApiWithFallback() async {
    debugPrint(
      '[DestinationService] Fetching ${_seeds.length} destinations from live Wikivoyage API...',
    );

    final results = await Future.wait(
      _seeds.map(_fetchSingleDestination),
    );

    final loaded = results.whereType<DestinationModel>().toList();
    if (loaded.isEmpty) {
      debugPrint(
        '[DestinationService] Live API unavailable, falling back to DummyApiData.',
      );
      return DummyApiData.destinations
          .map((json) => DestinationModel.fromMap(json, json['id'] as String))
          .toList();
    }

    debugPrint(
      '[DestinationService] Live API returned ${loaded.length} destinations.',
    );
    return loaded;
  }

  Future<DestinationModel?> _fetchSingleDestination(_DestinationSeed seed) async {
    final uri = Uri.parse('$_baseUrl/${seed.wikiSlug}');
    try {
      final response =
          await http.get(uri, headers: _headers).timeout(_requestTimeout);

      debugPrint(
        '[DestinationService] GET $uri -> status ${response.statusCode}',
      );

      if (response.statusCode != 200) {
        return _fallbackForSeed(seed);
      }

      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;

      final rawTitle = (data['title'] as String? ?? seed.fallbackName)
          .replaceAll(' (New Zealand)', '')
          .trim();
      final tagline = (data['description'] as String? ?? '').trim();
      final extract = (data['extract'] as String? ?? '').trim();

      final thumbnail = data['thumbnail'] as Map<String, dynamic>?;
      final originalImage = data['originalimage'] as Map<String, dynamic>?;
      final imageUrl = (originalImage?['source'] as String?) ??
          (thumbnail?['source'] as String?) ??
          '';

      final model = DestinationModel(
        id: seed.id,
        name: rawTitle.isNotEmpty ? rawTitle : seed.fallbackName,
        country: seed.country,
        tagline: tagline.isNotEmpty ? _capitalize(tagline) : seed.category,
        description: extract.isNotEmpty
            ? extract
            : 'Explore ${seed.fallbackName} in ${seed.country}.',
        category: seed.category,
        rating: seed.rating,
        savesCount: seed.savesCount,
        bestTimeToVisit: seed.bestTimeToVisit,
        experiences: seed.experiences,
        imageUrl: imageUrl,
        themeStyle: seed.themeStyle,
        isPopular: seed.isPopular,
        isRecommended: seed.isRecommended,
      );

      debugPrint(
        '[DestinationService] Parsed ${model.id}: '
        '${jsonEncode({'name': model.name, 'tagline': model.tagline, 'imageUrl': model.imageUrl})}',
      );
      return model;
    } catch (e) {
      debugPrint(
        '[DestinationService] Failed GET $uri ($e) -> using local fallback for ${seed.id}',
      );
      return _fallbackForSeed(seed);
    }
  }

  DestinationModel? _fallbackForSeed(_DestinationSeed seed) {
    for (final json in DummyApiData.destinations) {
      if (json['id'] == seed.id) {
        return DestinationModel.fromMap(json, seed.id);
      }
    }
    return DestinationModel(
      id: seed.id,
      name: seed.fallbackName,
      country: seed.country,
      tagline: '${seed.category} destination',
      description: 'Discover ${seed.fallbackName} in ${seed.country}.',
      category: seed.category,
      rating: seed.rating,
      savesCount: seed.savesCount,
      bestTimeToVisit: seed.bestTimeToVisit,
      experiences: seed.experiences,
      imageUrl: '',
      themeStyle: seed.themeStyle,
      isPopular: seed.isPopular,
      isRecommended: seed.isRecommended,
    );
  }

  List<DestinationModel> _applyFilters(
    List<DestinationModel> all, {
    String? category,
    String? query,
  }) {
    final normalizedCategory = category?.trim().toLowerCase();
    final normalizedQuery = query?.trim().toLowerCase();

    return all.where((item) {
      final matchesCategory = normalizedCategory == null ||
          normalizedCategory.isEmpty ||
          normalizedCategory == 'all' ||
          item.category.toLowerCase() == normalizedCategory;

      final matchesQuery = normalizedQuery == null ||
          normalizedQuery.isEmpty ||
          item.name.toLowerCase().contains(normalizedQuery) ||
          item.country.toLowerCase().contains(normalizedQuery) ||
          item.category.toLowerCase().contains(normalizedQuery);

      return matchesCategory && matchesQuery;
    }).toList();
  }

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  Future<List<DestinationModel>> fetchPopularDestinations() async {
    final all = await fetchDestinations();
    return all.where((item) => item.isPopular).toList();
  }

  Future<List<DestinationModel>> fetchRecommendedDestinations() async {
    final all = await fetchDestinations();
    return all.where((item) => item.isRecommended).toList();
  }

  Future<DestinationModel?> fetchDestinationById(String id) async {
    final all = await fetchDestinations();
    for (final item in all) {
      if (item.id == id) return item;
    }
    return null;
  }
}

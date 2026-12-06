import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

/// An error with a message that is safe to show to the user.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

/// All communication with TheMealDB happens in this class.
/// Screens never call http directly; they call these methods instead.
class MealApi {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  /// How long we wait for the server before giving up.
  static const Duration timeout = Duration(seconds: 15);

  /// The HTTP client used by every MealApi. Tests replace it with a fake.
  static http.Client sharedClient = http.Client();

  final http.Client _client;

  MealApi({http.Client? client}) : _client = client ?? sharedClient;

  // ---------------------------------------------------------------------
  // Public methods (one per endpoint)
  // ---------------------------------------------------------------------

  /// GET /categories.php  -> all categories (Home screen).
  Future<List<Category>> fetchCategories() async {
    final Map<String, dynamic> data = await _get('categories.php');
    final List? list = data['categories'];
    if (list == null) return [];
    return list.map((json) => Category.fromJson(json)).toList();
  }

  /// GET /filter.php?c=Seafood  -> meals in one category (Meal list screen).
  /// Note: these meals only have id, name and picture.
  Future<List<Meal>> fetchMealsByCategory(String category) {
    return _getMeals('filter.php?c=${Uri.encodeQueryComponent(category)}');
  }

  /// GET /filter.php?a=Italian  -> meals from one country (optional feature).
  Future<List<Meal>> fetchMealsByArea(String area) {
    return _getMeals('filter.php?a=${Uri.encodeQueryComponent(area)}');
  }

  /// GET /search.php?s=chicken  -> meals whose name matches (Search screen).
  Future<List<Meal>> searchMeals(String query) {
    return _getMeals('search.php?s=${Uri.encodeQueryComponent(query)}');
  }

  /// GET /lookup.php?i=52772  -> the full recipe of one meal (Detail screen).
  Future<Meal> fetchMealDetail(String id) async {
    final List<Meal> meals =
        await _getMeals('lookup.php?i=${Uri.encodeQueryComponent(id)}');
    if (meals.isEmpty) {
      throw ApiException('This recipe could not be found.');
    }
    return meals.first;
  }

  /// GET /random.php  -> one random full meal (optional feature).
  Future<Meal> fetchRandomMeal() async {
    final List<Meal> meals = await _getMeals('random.php');
    if (meals.isEmpty) {
      throw ApiException('Could not find a random recipe. Try again.');
    }
    return meals.first;
  }

  /// GET /list.php?a=list  -> names of all areas/countries (optional feature).
  Future<List<String>> fetchAreas() async {
    final Map<String, dynamic> data = await _get('list.php?a=list');
    final List? list = data['meals'];
    if (list == null) return [];
    return list
        .map((json) => (json['strArea'] ?? '').toString())
        .where((area) => area.isNotEmpty && area != 'Unknown')
        .toList();
  }

  // ---------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------

  /// Requests an endpoint that returns {"meals": [...]} and converts the
  /// list into Meal objects. TheMealDB returns {"meals": null} when
  /// nothing is found, so we return an empty list in that case.
  Future<List<Meal>> _getMeals(String path) async {
    final Map<String, dynamic> data = await _get(path);
    final List? list = data['meals'];
    if (list == null) return [];
    return list.map((json) => Meal.fromJson(json)).toList();
  }

  /// Sends a GET request and decodes the JSON body.
  /// Every kind of failure is turned into an [ApiException] with a
  /// friendly message, so screens only need to catch one error type.
  Future<Map<String, dynamic>> _get(String path) async {
    final Uri url = Uri.parse('$baseUrl/$path');
    try {
      final http.Response response = await _client.get(url).timeout(timeout);

      if (response.statusCode != 200) {
        throw ApiException(
            'The server had a problem (code ${response.statusCode}). '
            'Please try again.');
      }

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw ApiException('The server sent data we could not read.');
      }
      return decoded;
    } on ApiException {
      rethrow; // already has a friendly message
    } on TimeoutException {
      throw ApiException(
          'The connection is too slow. Check your internet and try again.');
    } on http.ClientException {
      // Thrown when there is no internet or the server cannot be reached.
      throw ApiException(
          'No internet connection. Check your network and try again.');
    } on FormatException {
      throw ApiException('The server sent data we could not read.');
    } catch (e) {
      throw ApiException('Something went wrong. Please try again.');
    }
  }
}

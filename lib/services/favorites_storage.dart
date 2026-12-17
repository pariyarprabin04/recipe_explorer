import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

class FavoritesStorage extends ChangeNotifier {
  FavoritesStorage._();

  static final FavoritesStorage instance = FavoritesStorage._();
  static const String _favoritesKey = 'favoriteMeals';

  final Map<String, Meal> _meals = {};

  List<Meal> get meals => List<Meal>.unmodifiable(_meals.values);

  bool contains(String mealId) => _meals.containsKey(mealId);

  Future<void> load() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final List<String> storedMeals =
        preferences.getStringList(_favoritesKey) ?? const [];
    final Map<String, Meal> loadedMeals = {};
    int validMealCount = 0;

    for (final String storedMeal in storedMeals) {
      try {
        final dynamic decoded = jsonDecode(storedMeal);
        if (decoded is! Map<String, dynamic>) {
          continue;
        }
        final Meal meal = Meal.fromJson(decoded);
        if (meal.id.isEmpty) {
          continue;
        }
        loadedMeals[meal.id] = meal;
        validMealCount++;
      } on FormatException {
        continue;
      }
    }

    if (validMealCount != storedMeals.length) {
      await preferences.setStringList(
        _favoritesKey,
        loadedMeals.values
            .map((Meal value) => jsonEncode(value.toJson()))
            .toList(),
      );
    }

    _meals
      ..clear()
      ..addAll(loadedMeals);
    notifyListeners();
  }

  Future<void> toggle(Meal meal) async {
    if (meal.id.isEmpty) {
      throw ArgumentError.value(meal.id, 'meal.id', 'Must not be empty.');
    }

    final Map<String, Meal> updatedMeals = Map<String, Meal>.of(_meals);
    if (updatedMeals.containsKey(meal.id)) {
      updatedMeals.remove(meal.id);
    } else {
      updatedMeals[meal.id] = meal;
    }

    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
      _favoritesKey,
      updatedMeals.values
          .map((Meal value) => jsonEncode(value.toJson()))
          .toList(),
    );

    _meals
      ..clear()
      ..addAll(updatedMeals);
    notifyListeners();
  }
}

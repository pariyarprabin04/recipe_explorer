import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../theme/app_theme.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';
import 'meal_detail_screen.dart';

/// Feature 2: the list of meals in one category.
/// It is also reused for the "filter by country" bonus feature:
/// pass [category] OR [area].
class MealListScreen extends StatefulWidget {
  final String title;
  final String? category;
  final String? area;

  const MealListScreen({
    super.key,
    required this.title,
    this.category,
    this.area,
  });

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  final MealApi _api = MealApi();

  List<Meal> _meals = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Choose the right endpoint: by category or by area.
      final List<Meal> meals = widget.category != null
          ? await _api.fetchMealsByCategory(widget.category!)
          : await _api.fetchMealsByArea(widget.area ?? '');
      if (!mounted) return;
      setState(() {
        _meals = meals;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    }
  }

  void _openMeal(Meal meal) {
    // filter.php only gives id, name and picture. The detail screen
    // uses the id to load the full recipe with lookup.php.
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MealDetailScreen(meal: meal)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String label = widget.category != null ? 'CATEGORY' : 'CUISINE';

    return Scaffold(
      appBar: AppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Big title, e.g. "CATEGORY / Seafood / 24 recipes"
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.page,
              0,
              AppSizes.page,
              16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelSmall),
                const SizedBox(height: 4),
                Text(widget.title, style: theme.textTheme.displaySmall),
                const SizedBox(height: 6),
                Text(
                  _isLoading
                      ? 'Loading recipes...'
                      : '${_meals.length} recipes',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: AppSizes.page),
        child: MealListSkeleton(),
      );
    }

    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _loadMeals);
    }

    if (_meals.isEmpty) {
      return const EmptyView(
        icon: Icons.no_meals_rounded,
        title: 'No recipes here yet',
        message: 'Try another category.',
      );
    }

    // Pull-to-refresh (bonus feature).
    return RefreshIndicator(
      onRefresh: _loadMeals,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.page,
          0,
          AppSizes.page,
          AppSizes.page,
        ),
        itemCount: _meals.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final Meal meal = _meals[index];
          return FadeSlideIn(
            index: index,
            child: MealCard(
              meal: meal,
              subtitle: widget.category ?? widget.area,
              onTap: () => _openMeal(meal),
            ),
          );
        },
      ),
    );
  }
}

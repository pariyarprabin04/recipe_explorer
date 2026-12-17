import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

class MealDetailScreen extends StatefulWidget {
  final Meal meal;

  const MealDetailScreen({super.key, required this.meal});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi _api = MealApi();
  late Meal _meal = widget.meal;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMeal();
  }

  Future<void> _loadMeal() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final Meal meal = await _api.fetchMealDetail(widget.meal.id);
      if (!mounted) return;
      setState(() {
        _meal = meal;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    await FavoritesStorage.instance.toggle(_meal);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe'),
        actions: [
          AnimatedBuilder(
            animation: FavoritesStorage.instance,
            builder: (BuildContext context, Widget? child) {
              final bool isFavorite = FavoritesStorage.instance.contains(
                _meal.id,
              );
              return IconButton(
                tooltip: isFavorite ? 'Remove favorite' : 'Add favorite',
                onPressed: _toggleFavorite,
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFavorite ? theme.colorScheme.primary : null,
                ),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? ErrorView(message: _errorMessage!, onRetry: _loadMeal)
          : _buildRecipe(theme),
    );
  }

  Widget _buildRecipe(ThemeData theme) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _meal.thumbnail.isEmpty
              ? const SizedBox(
                  height: 240,
                  child: Center(
                    child: Icon(Icons.restaurant_rounded, size: 64),
                  ),
                )
              : Image.network(
                  _meal.thumbnail,
                  height: 260,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const SizedBox(
                    height: 240,
                    child: Center(
                      child: Icon(Icons.restaurant_rounded, size: 64),
                    ),
                  ),
                ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(AppSizes.page),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(_meal.name, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                [_meal.category, _meal.area]
                    .whereType<String>()
                    .where((String value) => value.isNotEmpty)
                    .join(' · '),
                style: theme.textTheme.bodyMedium,
              ),
              if (_meal.ingredients.isNotEmpty) ...[
                const SizedBox(height: 28),
                Text('Ingredients', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                for (final Ingredient ingredient in _meal.ingredients)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.circle,
                          size: 8,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            [ingredient.measure, ingredient.name]
                                .where((String value) => value.isNotEmpty)
                                .join(' '),
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              if (_meal.steps.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text('Instructions', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                for (int index = 0; index < _meal.steps.length; index++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: theme.colorScheme.primary.withValues(
                            alpha: 0.12,
                          ),
                          child: Text(
                            '${index + 1}',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _meal.steps[index],
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

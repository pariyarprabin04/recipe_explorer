import 'dart:async';

import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../theme/app_theme.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';
import 'meal_detail_screen.dart';

/// Feature 4: search meals by name.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final MealApi _api = MealApi();
  final TextEditingController _controller = TextEditingController();

  /// Waits a moment after the user stops typing before searching,
  /// so we do not send a request for every single letter.
  Timer? _debounce;

  List<Meal> _results = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _lastQuery = ''; // the text we last searched for

  /// Quick suggestions shown before the user types anything.
  static const List<String> _suggestions = [
    'Chicken',
    'Pasta',
    'Curry',
    'Cake',
    'Soup',
    'Salmon',
  ];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Called every time the text changes.
  void _onTextChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _search(text);
    });
    setState(() {}); // updates the clear (x) button
  }

  Future<void> _search(String text) async {
    _debounce?.cancel();
    final String query = text.trim();

    // Empty search: go back to the start state, do not call the API.
    if (query.isEmpty) {
      setState(() {
        _lastQuery = '';
        _results = [];
        _errorMessage = null;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _lastQuery = query;
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final List<Meal> meals = await _api.searchMeals(query);
      // If the user typed something new while we waited, ignore this
      // old answer.
      if (!mounted || query != _lastQuery) return;
      setState(() {
        _results = meals;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || query != _lastQuery) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    }
  }

  void _useSuggestion(String text) {
    _controller.text = text;
    _search(text);
  }

  void _clear() {
    _controller.clear();
    _search('');
  }

  void _openMeal(Meal meal) {
    FocusScope.of(context).unfocus(); // hide the keyboard
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MealDetailScreen(meal: meal)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.page,
                24,
                AppSizes.page,
                16,
              ),
              child: Text('Search', style: theme.textTheme.displaySmall),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.page),
              child: TextField(
                controller: _controller,
                onChanged: _onTextChanged,
                onSubmitted: _search,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search recipes, e.g. "chicken"',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _controller.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: _clear,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    final ThemeData theme = Theme.of(context);

    // 1. Nothing typed yet: show suggestions.
    if (_lastQuery.isEmpty) {
      return EmptyView(
        icon: Icons.manage_search_rounded,
        title: 'Find your next favorite dish',
        message: 'Type the name of a meal, or try one of these:',
        action: Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final String text in _suggestions)
              ActionChip(
                label: Text(text),
                onPressed: () => _useSuggestion(text),
              ),
          ],
        ),
      );
    }

    // 2. Waiting for the API.
    if (_isLoading) {
      return const SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: AppSizes.page),
        child: MealListSkeleton(count: 5),
      );
    }

    // 3. The request failed.
    if (_errorMessage != null) {
      return ErrorView(
        message: _errorMessage!,
        onRetry: () => _search(_lastQuery),
      );
    }

    // 4. The API answered {"meals": null}, so nothing was found.
    if (_results.isEmpty) {
      return EmptyView(
        icon: Icons.search_off_rounded,
        title: 'No recipes found',
        message:
            'We could not find anything for "$_lastQuery".\n'
            'Check the spelling or try another word.',
      );
    }

    // 5. Show the results.
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.page,
        0,
        AppSizes.page,
        AppSizes.page,
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: _results.length + 1,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Text(
            '${_results.length} results for "$_lastQuery"',
            style: theme.textTheme.bodyMedium,
          );
        }
        final Meal meal = _results[index - 1];
        return FadeSlideIn(
          index: index,
          child: MealCard(meal: meal, onTap: () => _openMeal(meal)),
        );
      },
    );
  }
}

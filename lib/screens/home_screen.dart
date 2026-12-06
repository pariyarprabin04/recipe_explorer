import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/meal_api.dart';
import '../theme/app_theme.dart';
import '../widgets/category_card.dart';
import '../widgets/state_views.dart';
import 'about_screen.dart';
import 'meal_list_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MealApi _api = MealApi();
  List<Category> _categories = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final categories = await _api.fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _loadCategories,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.page,
                    24,
                    AppSizes.page,
                    16,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'What do you want',
                              style: theme.textTheme.bodyMedium,
                            ),
                            Text(
                              'to cook today?',
                              style: theme.textTheme.displaySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'About',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AboutScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.person_outline_rounded),
                      ),
                      IconButton(
                        tooltip: widget.isDarkMode
                            ? 'Use light mode'
                            : 'Use dark mode',
                        onPressed: widget.onToggleTheme,
                        icon: Icon(
                          widget.isDarkMode
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_errorMessage != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorView(
                    message: _errorMessage!,
                    onRetry: _loadCategories,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.page,
                    0,
                    AppSizes.page,
                    AppSizes.page,
                  ),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final category = _categories[index];
                      return FadeSlideIn(
                        index: index,
                        child: CategoryCard(
                          category: category,
                          tint: AppColors.tints[index % AppColors.tints.length],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MealListScreen(
                                  title: category.name,
                                  category: category.name,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }, childCount: _categories.length),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal_detail.dart';
import '../services/meal_api_service.dart';
import '../widgets/ingredient_list.dart';
import '../widgets/network_photo.dart';
import '../widgets/status_message.dart';

class MealDetailScreen extends StatefulWidget {
  /// The meal to show, or null for a random one.
  final String? mealId;

  const MealDetailScreen({super.key, required String this.mealId});

  const MealDetailScreen.random({super.key}) : mealId = null;

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApiService _api = const MealApiService();

  MealDetail? _meal;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMeal();
  }

  Future<void> _loadMeal() async {
    setState(() => _error = null);

    try {
      final id = widget.mealId;
      final meal = id == null
          ? await _api.fetchRandomMeal()
          : await _api.fetchMealById(id);
      if (!mounted) return;
      setState(() => _meal = meal);
    } on MealApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  Future<void> _openYoutube(String url) async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } on FormatException {
      opened = false;
    } on PlatformException {
      opened = false;
    }

    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the video.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mealId == null ? 'Random recipe' : 'Recipe'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_error != null) {
      return StatusMessage(
        icon: Icons.cloud_off,
        message: _error!,
        onRetry: _loadMeal,
      );
    }

    final meal = _meal;
    if (meal == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final textTheme = Theme.of(context).textTheme;
    final sectionStyle = textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.bold,
    );

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 300, child: NetworkPhoto(url: meal.thumbnail)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.name,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    if (meal.category.isNotEmpty)
                      Chip(
                        avatar: const Icon(Icons.restaurant_menu),
                        label: Text(meal.category),
                      ),
                    if (meal.area.isNotEmpty)
                      Chip(
                        avatar: const Icon(Icons.public),
                        label: Text(meal.area),
                      ),
                  ],
                ),
                if (meal.youtubeUrl case final url?) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openYoutube(url),
                      icon: const Icon(Icons.play_circle),
                      label: const Text('Watch on YouTube'),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Text('Ingredients', style: sectionStyle),
                const SizedBox(height: 8),
                IngredientList(ingredients: meal.ingredients),
                const SizedBox(height: 24),
                Text('Instructions', style: sectionStyle),
                const SizedBox(height: 8),
                Text(
                  meal.instructions,
                  style: textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

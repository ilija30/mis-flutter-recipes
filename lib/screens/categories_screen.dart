import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../services/meal_api_service.dart';
import '../widgets/category_card.dart';
import '../widgets/search_field.dart';
import '../widgets/status_message.dart';
import 'meal_detail_screen.dart';
import 'meals_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final MealApiService _api = const MealApiService();

  List<MealCategory> _categories = [];
  String _query = '';
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final categories = await _api.fetchCategories();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } on MealApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    }
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe categories'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'Random recipe',
            onPressed: () => _open(const MealDetailScreen.random()),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return StatusMessage(
        icon: Icons.cloud_off,
        message: _error!,
        onRetry: _loadCategories,
      );
    }

    return Column(
      children: [
        SearchField(
          hintText: 'Search categories',
          onChanged: (value) => setState(() => _query = value.trim()),
        ),
        Expanded(child: _buildList()),
      ],
    );
  }

  Widget _buildList() {
    final query = _query.toLowerCase();
    final categories = _categories
        .where((category) => category.name.toLowerCase().contains(query))
        .toList();

    if (categories.isEmpty) {
      return const StatusMessage(
        icon: Icons.search_off,
        message: 'No categories found.',
      );
    }

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        12,
        4,
        12,
        12 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: categories.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final category = categories[index];
        return CategoryCard(
          key: ValueKey(category.id),
          category: category,
          onTap: () => _open(MealsScreen(category: category.name)),
        );
      },
    );
  }
}

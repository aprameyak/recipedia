import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/recipe.dart';

class RecipeService {
  RecipeService([SupabaseClient? client])
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static Future<Recipe> saveRecipe(Recipe recipe) async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) throw StateError('Sign in to post a recipe');
    final inserted = await client
        .from('recipes')
        .insert(recipe.copyWith(authorId: user.id).toRow())
        .select()
        .single();
    return Recipe.fromRow(inserted);
  }

  PostgrestFilterBuilder<PostgrestList> get _published => _client
      .from('recipes')
      .select('*,profiles(display_name,profile_image_url)')
      .eq('is_published', true);

  Future<Recipe?> getRecipeById(String id) async {
    final row = await _published.eq('id', id).maybeSingle();
    return row == null ? null : Recipe.fromRow(row);
  }

  Future<List<Recipe>> getRecentRecipes() async {
    final rows = await _published
        .order('created_at', ascending: false)
        .limit(13);
    return rows.map(Recipe.fromRow).toList();
  }

  Future<List<RecipeCategory>> getAllCategories() async {
    final counts = <String, int>{};
    for (int offset = 0; ; offset += 100) {
      final rows = await _client
          .from('recipes')
          .select('categories')
          .eq('is_published', true)
          .order('id')
          .range(offset, offset + 99);
      for (final row in rows) {
        for (final name in List<String>.from(row['categories']).toSet()) {
          counts[name] = (counts[name] ?? 0) + 1;
        }
      }
      if (rows.length < 100) break;
    }
    return (counts.keys.toList()..sort())
        .map(
          (name) => RecipeCategory(
            id: name,
            name: name,
            icon: '🍴',
            image: '',
            description: '',
            recipeCount: counts[name]!,
          ),
        )
        .toList();
  }

  Future<List<Recipe>> searchRecipes(
    String query, {
    String category = '',
    String difficulty = '',
    String time = '',
  }) async {
    final term = query.trim().toLowerCase();
    final matches = <Recipe>[];
    for (int offset = 0; ; offset += 100) {
      var request = _published;
      if (category.isNotEmpty)
        request = request.contains('categories', [category]);
      if (difficulty.isNotEmpty) request = request.eq('difficulty', difficulty);
      final rows = await request
          .order('created_at', ascending: false)
          .order('id')
          .range(offset, offset + 99);
      for (final recipe in rows.map(Recipe.fromRow)) {
        final minutes = recipe.totalTime;
        final fits = switch (time) {
          'Under 15 min' => minutes > 0 && minutes < 15,
          '15-30 min' => minutes >= 15 && minutes <= 30,
          '30-60 min' => minutes > 30 && minutes <= 60,
          'Over 60 min' => minutes > 60,
          _ => true,
        };
        if (fits &&
            [
              recipe.title,
              recipe.description,
              ...recipe.ingredients,
              ...recipe.tags,
            ].any((field) => field.toLowerCase().contains(term)))
          matches.add(recipe);
      }
      if (rows.length < 100) return matches;
    }
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:recipedia/pages/search_new.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipedia/services/recipe_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  final row = {
    'id': 'one',
    'title': 'Bread',
    'description': 'Crispy crust',
    'ingredients': ['Whole wheat flour'],
    'tags': ['vegan'],
    'categories': ['Baking'],
    'prep_time': 10,
    'profiles': {'display_name': 'Alex'},
  };
  late RecipeService recipes;
  late Map<String, String> params;
  setUp(() {
    final client = SupabaseClient(
      'https://example.test',
      'test',
      httpClient: MockClient((request) async {
        expect(request.url.path, '/rest/v1/recipes');
        params = request.url.queryParameters;
        expect(params['is_published'], 'eq.true');
        return http.Response(
          jsonEncode(params['id'] == 'eq.missing' ? [] : [row]),
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    addTearDown(client.dispose);
    recipes = RecipeService(client);
  });

  test('feed loads the most recent recipes and their authors', () async {
    final result = await recipes.getRecentRecipes();
    expect(result.single.authorName, 'Alex');
    expect(params['order'], startsWith('created_at.desc'));
    expect(
      params['select'],
      contains('profiles(display_name,profile_image_url)'),
    );
  });
  test('detail checks the recipe id and handles a missing post', () async {
    expect((await recipes.getRecipeById('one'))?.title, 'Bread');
    expect(params['id'], 'eq.one');
    expect(await recipes.getRecipeById('missing'), isNull);
  });
  test('search matches title, description, ingredients and tags', () async {
    for (final term in ['bread', 'CRUST', 'wheat', 'vegan']) {
      expect((await recipes.searchRecipes(term)).single.id, 'one');
    }
    expect(await recipes.searchRecipes('cheese'), isEmpty);
  });
  test('categories and filters use published recipes', () async {
    expect((await recipes.getAllCategories()).single.name, 'Baking');
    expect(
      await recipes.searchRecipes(
        '',
        category: 'Baking',
        difficulty: 'Easy',
        time: 'Over 60 min',
      ),
      isEmpty,
    );
    expect(params['categories'], contains('Baking'));
    expect(params['difficulty'], 'eq.Easy');
    expect(await recipes.searchRecipes('', time: 'Under 15 min'), hasLength(1));
  });

  testWidgets(
    'filtering without text shows results and clearing restores suggestions',
    (tester) async {
      await tester.pumpWidget(MaterialApp(home: SearchPage(service: recipes)));
      await tester.pumpAndSettle();
      final chip = find.widgetWithText(FilterChip, 'Easy');
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(find.text('Search Results (1)'), findsOneWidget);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(find.text('Popular Searches'), findsOneWidget);
    },
  );
}

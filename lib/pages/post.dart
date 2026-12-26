import 'package:flutter/material.dart';
import 'package:recipedia/widgets/main_scaffold_with_bottom_navbar.dart';
import 'package:recipedia/auth/auth.dart';
import 'package:recipedia/models/recipe.dart';
import 'package:recipedia/services/recipe_service.dart';

String? validateTitle(String? value) =>
    (value ?? '').trim().isEmpty ? 'Enter a recipe name' : null;

String? validateImageUrl(String? value, {bool required = false}) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return required ? 'Enter an image URL' : null;
  final uri = Uri.tryParse(text);
  final valid = uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
  return valid ? null : 'Enter a full http or https URL';
}

class PostPage extends StatefulWidget {
  const PostPage({super.key});

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  final _formKey = GlobalKey<FormState>();
  final _recipeController = TextEditingController();
  final _initImageController = TextEditingController();
  final _captionController = TextEditingController();
  final userID = Auth().userID;

  final List<TextEditingController> _followUpControllers = [
    TextEditingController(),
  ];

  void _addFollowUpField() {
    setState(() {
      _followUpControllers.add(TextEditingController());
    });
  }

  void _removeFollowUpField(int index) {
    setState(() {
      _followUpControllers.removeAt(index);
    });
  }

  Future<void> _submitForm() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (userID == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sign in to post a recipe')),
      );
      return;
    }

    final images = [
      _initImageController.text.trim(),
      ..._followUpControllers.map((c) => c.text.trim()).where((s) => s.isNotEmpty),
    ];
    final caption = _captionController.text.trim();
    final now = DateTime.now();
    final recipe = Recipe(
      id: '',
      title: _recipeController.text.trim(),
      description: caption,
      authorId: userID!,
      authorName: '',
      authorAvatar: '',
      images: images,
      ingredients: const [],
      instructions: caption.isEmpty ? const [] : caption.split('\n'),
      prepTime: 0,
      cookTime: 0,
      servings: 1,
      difficulty: 'Medium',
      categories: const [],
      tags: const [],
      createdAt: now,
      updatedAt: now,
    );

    try {
      await RecipeService.saveRecipe(recipe);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Post submitted!')),
      );
      _recipeController.clear();
      _initImageController.clear();
      _captionController.clear();
      for (final c in _followUpControllers) {
        c.clear();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save the recipe: $e')),
      );
    }
  }

  @override
  void dispose() {
    _recipeController.dispose();
    _initImageController.dispose();
    _captionController.dispose();
    for (final c in _followUpControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      body: Center(
        child: Scaffold(
          appBar: AppBar(title: const Text('Create Post')),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  TextFormField(
                    controller: _recipeController,
                    decoration: const InputDecoration(labelText: 'Recipe Name'),
                    validator: validateTitle,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _initImageController,
                    decoration: const InputDecoration(
                      labelText: 'Main Image URL',
                    ),
                    validator: (value) =>
                        validateImageUrl(value, required: true),
                  ),
                  const SizedBox(height: 12),
                  const Text("Other Images"),
                  ..._followUpControllers.asMap().entries.map((entry) {
                    final index = entry.key;
                    final controller = entry.value;
                    return Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: controller,
                            decoration: InputDecoration(
                              labelText: 'Image URL ${index + 1}',
                            ),
                            validator: validateImageUrl,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.remove_circle),
                          onPressed: _followUpControllers.length > 1
                              ? () => _removeFollowUpField(index)
                              : null,
                        ),
                      ],
                    );
                  }),
                  TextButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text("Add Another Image"),
                    onPressed: _addFollowUpField,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _captionController,
                    decoration: const InputDecoration(labelText: 'Recipe'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _submitForm,
                    child: const Text("Submit Post"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      currentIndex: 2,
    );
  }
}

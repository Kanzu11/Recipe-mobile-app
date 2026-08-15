import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_app/models/category.dart';
import 'package:recipe_app/models/recipe.dart';

void main() {
  group('Recipe Model Tests', () {
    test('fromJson parses TheMealDB JSON correctly', () {
      final json = {
        'idMeal': '52772',
        'strMeal': 'Teriyaki Chicken Casserole',
        'strCategory': 'Chicken',
        'strArea': 'Japanese',
        'strInstructions': 'Preheat oven to 350 F.\r\nCombine ingredients.',
        'strMealThumb': 'https://www.themealdb.com/images/media/meals/wvpsxx1468256321.jpg',
        'strTags': 'Meat,Casserole',
        'strYoutube': 'https://www.youtube.com/watch?v=4aZr5hZXP_s',
        'strIngredient1': 'Soy Sauce',
        'strMeasure1': '3/4 cup',
        'strIngredient2': 'Water',
        'strMeasure2': '1/2 cup',
        'strIngredient3': '',
        'strMeasure3': '',
      };

      final recipe = Recipe.fromJson(json);

      expect(recipe.id, '52772');
      expect(recipe.name, 'Teriyaki Chicken Casserole');
      expect(recipe.category, 'Chicken');
      expect(recipe.area, 'Japanese');
      expect(recipe.tags, ['Meat', 'Casserole']);
      expect(recipe.ingredients.length, 2);
      expect(recipe.ingredients[0].name, 'Soy Sauce');
      expect(recipe.ingredients[0].measure, '3/4 cup');
      expect(recipe.instructionSteps.length, 2);
    });

    test('toMap and fromMap preserves data for Hive persistence', () {
      const original = Recipe(
        id: '123',
        name: 'Delicious Pasta',
        category: 'Pasta',
        area: 'Italian',
        instructions: 'Boil water.\nAdd pasta.\nServe with sauce.',
        thumbnail: 'https://example.com/pasta.jpg',
        tags: ['Easy', 'Dinner'],
        ingredients: [
          Ingredient(name: 'Pasta', measure: '200g'),
          Ingredient(name: 'Tomato Sauce', measure: '1 jar'),
        ],
      );

      final map = original.toMap();
      final restored = Recipe.fromMap(map);

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.category, original.category);
      expect(restored.area, original.area);
      expect(restored.instructions, original.instructions);
      expect(restored.thumbnail, original.thumbnail);
      expect(restored.tags, original.tags);
      expect(restored.ingredients.length, 2);
      expect(restored.ingredients[0].name, 'Pasta');
      expect(restored.ingredients[0].measure, '200g');
    });

    test('RecipeCategory fromJson parses category JSON correctly', () {
      final json = {
        'idCategory': '1',
        'strCategory': 'Beef',
        'strCategoryThumb': 'https://www.themealdb.com/images/category/beef.png',
        'strCategoryDescription': 'Savory beef dishes.',
      };

      final category = RecipeCategory.fromJson(json);
      expect(category.id, '1');
      expect(category.name, 'Beef');
      expect(category.thumbnail, 'https://www.themealdb.com/images/category/beef.png');
    });
  });
}

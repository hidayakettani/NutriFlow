import '../../../../core/services/catalog.dart';
import '../../../../shared/models/cuisine_type.dart';
import '../../../../shared/models/meal_category.dart';
import '../../domain/entities/recipe.dart';

// Approximate additional ingredient profiles per 100 g.
const _extras = {
  'Vainilla': [288.0, 0.1, 13.0, 0.1],
  'Mango': [60.0, .8, 15.0, .4],
  'Café preparado': [2.0, .1, 0.0, 0.0],
  'Matcha': [320.0, 25.0, 40.0, 5.0],
  'Ananá': [50.0, .5, 13.0, .1],
  'Coco rallado': [660.0, 7.0, 24.0, 65.0],
  'Kiwi': [61.0, 1.1, 15.0, .5],
  'Durazno': [39.0, .9, 9.5, .3],
  'Cerezas': [63.0, 1.1, 16.0, .2],
};

Recipe _shake(
  int id,
  String name,
  Map<String, int> grams,
  String prep,
  String blend,
  String finish,
) {
  final ingredients = grams.entries.map((entry) {
    final f =
        exactFood(entry.key) ??
        FoodLabel(
          entry.key,
          _extras[entry.key]!,
          group:
              const {
                'Mango',
                'Ananá',
                'Kiwi',
                'Durazno',
                'Cerezas',
              }.contains(entry.key)
              ? IngredientGroup.frutasYVerduras
              : IngredientGroup.almacen,
        );
    return RecipeIngredient(
      name: f.name,
      quantity: entry.value.toDouble(),
      unit: 'g',
      group: f.group,
      food: f,
    );
  }).toList();
  return Recipe(
    id: 'batido_$id',
    title: 'Batido de $name',
    description: finish,
    imageAsset: 'assets/images/recipes/batido_$id.jpg',
    category: MealCategory.merienda,
    cuisine: CuisineType.batidos,
    prepMinutes: 5,
    defaultServings: 1,
    automatic: true,
    nutritionPerServing: estimate(ingredients, 1)!,
    ingredients: ingredients,
    steps: [prep, blend, finish],
  );
}

final smoothies = [
  _shake(
    1,
    'banana y maní',
    {'Banana': 100, 'Mantequilla de maní': 15, 'Leche desnatada': 180},
    'Pelá la banana y cortala en rodajas.',
    'Licuá con la leche fría y la mantequilla de maní durante 40 segundos.',
    'Servilo bien frío y espumoso.',
  ),
  _shake(
    2,
    'frutilla y vainilla',
    {
      'Frutillas': 140,
      'Yogur griego natural 0%': 150,
      'Vainilla': 2,
      'Leche desnatada': 80,
    },
    'Lavá las frutillas y sacales el cabito.',
    'Licuá con la leche, el yogur y la vainilla hasta integrar.',
    'Reservá una frutilla para decorar el vaso.',
  ),
  _shake(
    3,
    'chocolate y avena',
    {'Cacao sin azúcar': 8, 'Avena': 25, 'Leche entera': 200, 'Banana': 60},
    'Triturá la avena hasta obtener una harina fina.',
    'Sumá la banana pelada, la leche y el cacao. Licuá un minuto.',
    'Dejalo reposar dos minutos para que espese.',
  ),
  _shake(
    4,
    'mango y yogur',
    {'Mango': 150, 'Yogur griego natural 0%': 170, 'Agua': 60},
    'Cortá la pulpa de mango en cubos.',
    'Procesá con el agua fría y agregá el yogur de a poco.',
    'Serví con unos cubitos del mango por encima.',
  ),
  _shake(
    5,
    'café con leche',
    {
      'Café preparado': 60,
      'Leche desnatada': 120,
      'Yogur griego natural 0%': 170,
      'Banana': 60,
    },
    'Usá café ya frío y banana en rodajas.',
    'Batí el café con la leche, la banana y el yogur durante 30 segundos.',
    'Tomalo recién hecho para disfrutar la espuma.',
  ),
  _shake(
    6,
    'matcha y banana',
    {'Matcha': 2, 'Banana': 100, 'Leche entera': 180},
    'Tamizá el matcha y disolvelo en un chorrito de leche.',
    'Agregá la banana pelada y el resto de la leche. Licuá hasta que quede liso.',
    'Serví en un vaso frío para resaltar el sabor del té.',
  ),
  _shake(
    7,
    'arándanos',
    {'Arándanos': 100, 'Yogur griego natural 0%': 150, 'Leche desnatada': 100},
    'Lavá los arándanos y escurrilos.',
    'Triturá con la leche y agregá el yogur. Batí medio minuto.',
    'Terminá con algunos arándanos enteros.',
  ),
  _shake(
    8,
    'naranja y zanahoria',
    {'Naranja': 160, 'Zanahoria': 65, 'Agua': 100},
    'Pelá la naranja, quitá las semillas y rallá la zanahoria lavada.',
    'Licuá la zanahoria con el agua y después sumá los gajos.',
    'Servilo sin colar para conservar la pulpa.',
  ),
  _shake(
    9,
    'ananá y coco',
    {'Ananá': 150, 'Coco rallado': 10, 'Leche entera': 150},
    'Cortá el ananá sin cáscara ni centro duro.',
    'Licuá la fruta con la leche y el coco durante un minuto.',
    'Espolvoreá un poco del coco reservado y tomalo enseguida.',
  ),
  _shake(
    10,
    'kiwi y espinaca',
    {'Kiwi': 100, 'Espinaca': 30, 'Banana': 60, 'Agua': 130},
    'Lavá bien la espinaca y pelá las frutas.',
    'Procesá las hojas con el agua y después agregá el kiwi y la banana.',
    'Serví enseguida para mantener el color verde.',
  ),
  _shake(
    11,
    'durazno',
    {'Durazno': 160, 'Leche desnatada': 90, 'Yogur griego natural 0%': 130},
    'Lavá el durazno, sacá el carozo y cortalo en trozos.',
    'Licuá la fruta con el yogur y verté la leche de a poco.',
    'Decorá con una rodajita de durazno.',
  ),
  _shake(
    12,
    'cerezas y cacao',
    {
      'Cerezas': 130,
      'Cacao sin azúcar': 6,
      'Leche entera': 160,
      'Yogur griego natural 0%': 80,
    },
    'Lavá las cerezas y retirales todos los carozos.',
    'Mezclá el cacao con la leche y licuá con las cerezas y el yogur.',
    'Servilo frío con una cereza reservada.',
  ),
];

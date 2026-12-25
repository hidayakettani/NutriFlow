// USDA FoodData Central, SR Legacy. Each comment identifies the FDC record.
// Edible portion per 100 g. Carbohydrate by difference includes fiber.
import '../../features/recipes/domain/entities/recipe.dart';

const catalog = [
  FoodLabel('Pechuga de pollo cruda', [
    120,
    22.5,
    0,
    2.62,
  ], group: IngredientGroup.proteinas), // 171077
  FoodLabel('Pechuga de pollo asada', [
    165,
    31.02,
    0,
    3.57,
  ], group: IngredientGroup.proteinas), // 171477
  FoodLabel('Salmón salvaje crudo', [
    142,
    19.84,
    0,
    6.34,
  ], group: IngredientGroup.proteinas), // 173686
  FoodLabel('Salmón de cultivo crudo', [
    208,
    20.42,
    0,
    13.42,
  ], group: IngredientGroup.proteinas), // 175167
  FoodLabel('Atún al natural escurrido', [
    86,
    19.44,
    0,
    0.96,
  ], group: IngredientGroup.proteinas), // 173709
  FoodLabel('Gambas en conserva', [
    100,
    20.42,
    0,
    1.36,
  ], group: IngredientGroup.proteinas), // 171972
  FoodLabel('Tofu blando', [
    61,
    7.17,
    1.18,
    3.69,
  ], group: IngredientGroup.proteinas), // 172449
  FoodLabel('Soja cocida', [
    172,
    18.21,
    8.36,
    8.97,
  ], group: IngredientGroup.proteinas), // 174299
  FoodLabel('Garbanzos cocidos', [
    164,
    8.86,
    27.42,
    2.59,
  ], group: IngredientGroup.proteinas), // 173757
  FoodLabel('Lentejas cocidas', [
    116,
    9.02,
    20.13,
    0.38,
  ], group: IngredientGroup.proteinas), // 172421
  FoodLabel('Porotos rojos cocidos', [
    127,
    8.67,
    22.8,
    0.5,
  ], group: IngredientGroup.proteinas), // 175194
  FoodLabel('Porotos negros cocidos', [
    132,
    8.86,
    23.71,
    0.54,
  ], group: IngredientGroup.proteinas), // 173735
  FoodLabel('Mantequilla de maní', [
    598,
    22.21,
    22.31,
    51.36,
  ], group: IngredientGroup.proteinas), // 174266
  FoodLabel('Tempeh', [
    192,
    20.29,
    7.64,
    10.8,
  ], group: IngredientGroup.proteinas), // 174272
  FoodLabel('Tofu firme', [
    144,
    17.27,
    2.78,
    8.72,
  ], group: IngredientGroup.proteinas), // 172475
  FoodLabel('Edamame preparado', [
    121,
    11.91,
    8.91,
    5.2,
  ], group: IngredientGroup.proteinas), // 168411
  FoodLabel('Carne picada vacuna cruda 10% grasa', [
    176,
    20,
    0,
    10,
  ], group: IngredientGroup.proteinas), // 174030
  FoodLabel('Gambas crudas', [
    71,
    13.61,
    0.91,
    1.01,
  ], group: IngredientGroup.proteinas), // 174210
  FoodLabel('Palta', [
    160,
    2,
    8.53,
    14.66,
  ], group: IngredientGroup.frutasYVerduras), // 171705
  FoodLabel('Banana', [
    89,
    1.09,
    22.84,
    0.33,
  ], group: IngredientGroup.frutasYVerduras), // 173944
  FoodLabel('Arándanos', [
    57,
    0.74,
    14.49,
    0.33,
  ], group: IngredientGroup.frutasYVerduras), // 171711
  FoodLabel('Frutillas', [
    32,
    0.67,
    7.68,
    0.3,
  ], group: IngredientGroup.frutasYVerduras), // 167762
  FoodLabel('Manzana', [
    52,
    0.26,
    13.81,
    0.17,
  ], group: IngredientGroup.frutasYVerduras), // 171688
  FoodLabel('Naranja', [
    47,
    0.94,
    11.75,
    0.12,
  ], group: IngredientGroup.frutasYVerduras), // 169097
  FoodLabel('Jugo de limón', [
    22,
    0.35,
    6.9,
    0.24,
  ], group: IngredientGroup.frutasYVerduras), // 167747
  FoodLabel('Tomate', [
    18,
    0.88,
    3.89,
    0.2,
  ], group: IngredientGroup.frutasYVerduras), // 170457
  FoodLabel('Cebolla', [
    40,
    1.1,
    9.34,
    0.1,
  ], group: IngredientGroup.frutasYVerduras), // 170000
  FoodLabel('Ajo', [
    149,
    6.36,
    33.06,
    0.5,
  ], group: IngredientGroup.frutasYVerduras), // 169230
  FoodLabel('Brócoli', [
    34,
    2.82,
    6.64,
    0.37,
  ], group: IngredientGroup.frutasYVerduras), // 170379
  FoodLabel('Zanahoria', [
    41,
    0.93,
    9.58,
    0.24,
  ], group: IngredientGroup.frutasYVerduras), // 170393
  FoodLabel('Espinaca', [
    23,
    2.86,
    3.63,
    0.39,
  ], group: IngredientGroup.frutasYVerduras), // 168462
  FoodLabel('Pepino', [
    15,
    0.65,
    3.63,
    0.11,
  ], group: IngredientGroup.frutasYVerduras), // 168409
  FoodLabel('Papa', [
    77,
    2.05,
    17.49,
    0.09,
  ], group: IngredientGroup.frutasYVerduras), // 170026
  FoodLabel('Morrón rojo', [
    26,
    0.99,
    6.03,
    0.3,
  ], group: IngredientGroup.frutasYVerduras), // 170108
  FoodLabel('Champiñones', [
    22,
    3.09,
    3.26,
    0.34,
  ], group: IngredientGroup.frutasYVerduras), // 169251
  FoodLabel('Jengibre', [
    80,
    1.82,
    17.77,
    0.75,
  ], group: IngredientGroup.frutasYVerduras), // 169231
  FoodLabel('Zucchini', [
    17,
    1.21,
    3.11,
    0.32,
  ], group: IngredientGroup.frutasYVerduras), // 169291
  FoodLabel('Lechuga iceberg', [
    14,
    0.9,
    2.97,
    0.14,
  ], group: IngredientGroup.frutasYVerduras), // 169248
  FoodLabel('Repollo', [
    25,
    1.28,
    5.8,
    0.1,
  ], group: IngredientGroup.frutasYVerduras), // 169975
  FoodLabel('Batata', [
    86,
    1.57,
    20.12,
    0.05,
  ], group: IngredientGroup.frutasYVerduras), // 168482
  FoodLabel('Choclo cocido', [
    96,
    3.41,
    20.98,
    1.5,
  ], group: IngredientGroup.frutasYVerduras), // 169999
  FoodLabel('Cebolla de verdeo', [
    32,
    1.83,
    7.34,
    0.19,
  ], group: IngredientGroup.frutasYVerduras), // 170005
  FoodLabel('Perejil', [
    36,
    2.97,
    6.33,
    0.79,
  ], group: IngredientGroup.frutasYVerduras), // 170416
  FoodLabel('Cilantro', [
    23,
    2.13,
    3.67,
    0.52,
  ], group: IngredientGroup.frutasYVerduras), // 169997
  FoodLabel('Kale', [
    35,
    2.92,
    4.42,
    1.49,
  ], group: IngredientGroup.frutasYVerduras), // 168421
  FoodLabel('Zapallito', [
    16,
    1.21,
    3.35,
    0.18,
  ], group: IngredientGroup.frutasYVerduras), // 170487
  FoodLabel('Huevo crudo', [
    143,
    12.56,
    0.72,
    9.51,
  ], group: IngredientGroup.lacteos), // 171287
  FoodLabel('Clara de huevo', [
    52,
    10.9,
    0.73,
    0.17,
  ], group: IngredientGroup.lacteos), // 172183
  FoodLabel('Huevo duro', [
    155,
    12.58,
    1.12,
    10.61,
  ], group: IngredientGroup.lacteos), // 173424
  FoodLabel('Yogur griego natural 0%', [
    59,
    10.19,
    3.6,
    0.39,
  ], group: IngredientGroup.lacteos), // 170894
  FoodLabel('Leche entera', [
    61,
    3.15,
    4.8,
    3.25,
  ], group: IngredientGroup.lacteos), // 171265
  FoodLabel('Leche desnatada', [
    34,
    3.37,
    4.96,
    0.08,
  ], group: IngredientGroup.lacteos), // 171269
  FoodLabel('Queso feta', [
    265,
    14.21,
    3.88,
    21.49,
  ], group: IngredientGroup.lacteos), // 173420
  FoodLabel('Mozzarella', [
    299,
    22.17,
    2.4,
    22.14,
  ], group: IngredientGroup.lacteos), // 170845
  FoodLabel('Cheddar', [
    403,
    22.87,
    3.37,
    33.31,
  ], group: IngredientGroup.lacteos), // 173414
  FoodLabel('Queso cottage', [
    98,
    11.12,
    3.38,
    4.3,
  ], group: IngredientGroup.lacteos), // 172179
  FoodLabel('Parmesano', [
    392,
    35.75,
    3.22,
    25,
  ], group: IngredientGroup.lacteos), // 170848
  FoodLabel('Manteca con sal', [
    717,
    0.85,
    0.06,
    81.11,
  ], group: IngredientGroup.lacteos), // 173410
  FoodLabel('Aceite de oliva', [
    884,
    0,
    0,
    100,
  ], group: IngredientGroup.almacen), // 171413
  FoodLabel('Aceite de cártamo', [
    884,
    0,
    0,
    100,
  ], group: IngredientGroup.almacen), // 171026
  FoodLabel('Aceite de canola', [
    884,
    0,
    0,
    100,
  ], group: IngredientGroup.almacen), // 172336
  FoodLabel('Arroz blanco crudo', [
    365,
    7.13,
    79.95,
    0.66,
  ], group: IngredientGroup.almacen), // 168877
  FoodLabel('Arroz blanco cocido', [
    130,
    2.69,
    28.17,
    0.28,
  ], group: IngredientGroup.almacen), // 168878
  FoodLabel('Arroz integral crudo', [
    367,
    7.54,
    76.25,
    3.2,
  ], group: IngredientGroup.almacen), // 169703
  FoodLabel('Arroz integral cocido', [
    123,
    2.74,
    25.58,
    0.97,
  ], group: IngredientGroup.almacen), // 169704
  FoodLabel('Quinoa cruda', [
    368,
    14.12,
    64.16,
    6.07,
  ], group: IngredientGroup.almacen), // 168874
  FoodLabel('Quinoa cocida', [
    120,
    4.4,
    21.3,
    1.92,
  ], group: IngredientGroup.almacen), // 168917
  FoodLabel('Avena', [
    389,
    16.89,
    66.27,
    6.9,
  ], group: IngredientGroup.almacen), // 169705
  FoodLabel('Arroz integral medio crudo', [
    362,
    7.5,
    76.17,
    2.68,
  ], group: IngredientGroup.almacen), // 169706
  FoodLabel('Cebada cruda', [
    352,
    9.91,
    77.72,
    1.16,
  ], group: IngredientGroup.almacen), // 170284
  FoodLabel('Cebada cocida', [
    123,
    2.26,
    28.22,
    0.44,
  ], group: IngredientGroup.almacen), // 170285
  FoodLabel('Pan integral', [
    252,
    12.45,
    42.71,
    3.5,
  ], group: IngredientGroup.almacen), // 172688
  FoodLabel('Pan blanco', [
    266,
    8.85,
    49.42,
    3.33,
  ], group: IngredientGroup.almacen), // 174924
  FoodLabel('Pasta enriquecida cocida', [
    158,
    5.8,
    30.86,
    0.93,
  ], group: IngredientGroup.almacen), // 169737
  FoodLabel('Pasta enriquecida seca', [
    371,
    13.04,
    74.67,
    1.51,
  ], group: IngredientGroup.almacen), // 169736
  FoodLabel('Pasta seca', [
    371,
    13.04,
    74.67,
    1.51,
  ], group: IngredientGroup.almacen), // 168927
  FoodLabel('Pasta cocida', [
    158,
    5.8,
    30.86,
    0.93,
  ], group: IngredientGroup.almacen), // 168928
  FoodLabel('Harina de trigo', [
    364,
    10.33,
    76.31,
    0.98,
  ], group: IngredientGroup.almacen), // 168894
  FoodLabel('Almendras', [
    579,
    21.15,
    21.55,
    49.93,
  ], group: IngredientGroup.almacen), // 170567
  FoodLabel('Nueces', [
    654,
    15.23,
    13.71,
    65.21,
  ], group: IngredientGroup.almacen), // 170187
  FoodLabel('Semillas de sésamo', [
    573,
    17.73,
    23.45,
    49.67,
  ], group: IngredientGroup.almacen), // 170150
  FoodLabel('Semillas de chía', [
    486,
    16.54,
    42.12,
    30.74,
  ], group: IngredientGroup.almacen), // 170554
  FoodLabel('Semillas de calabaza', [
    559,
    30.23,
    10.71,
    49.05,
  ], group: IngredientGroup.almacen), // 170556
  FoodLabel('Miel', [
    304,
    0.3,
    82.4,
    0,
  ], group: IngredientGroup.almacen), // 169640
  FoodLabel('Azúcar', [
    387,
    0,
    99.98,
    0,
  ], group: IngredientGroup.almacen), // 169655
  FoodLabel('Salsa de soja', [
    53,
    8.14,
    4.93,
    0.57,
  ], group: IngredientGroup.almacen), // 174277
  FoodLabel('Miso', [
    198,
    12.79,
    25.37,
    6.01,
  ], group: IngredientGroup.almacen), // 172442
  FoodLabel('Harina de soja', [
    327,
    51.46,
    33.92,
    1.22,
  ], group: IngredientGroup.almacen), // 174275
  FoodLabel('Sal', [0, 0, 0, 0], group: IngredientGroup.almacen), // 173468
  FoodLabel('Pimienta negra', [
    251,
    10.39,
    63.95,
    3.26,
  ], group: IngredientGroup.almacen), // 170931
  FoodLabel('Canela', [
    247,
    3.99,
    80.59,
    1.24,
  ], group: IngredientGroup.almacen), // 171320
  FoodLabel('Clavo molido', [
    274,
    5.97,
    65.53,
    13,
  ], group: IngredientGroup.almacen), // 171321
  FoodLabel('Pimentón', [
    282,
    14.14,
    53.99,
    12.89,
  ], group: IngredientGroup.almacen), // 171329
  FoodLabel('Cúrcuma', [
    312,
    9.68,
    67.14,
    3.25,
  ], group: IngredientGroup.almacen), // 172231
  FoodLabel('Chocolate negro 70–85%', [
    598,
    7.79,
    45.9,
    42.63,
  ], group: IngredientGroup.almacen), // 170273
  FoodLabel('Cacao sin azúcar', [
    228,
    19.6,
    57.9,
    13.7,
  ], group: IngredientGroup.almacen), // 169593
  FoodLabel('Agua', [0, 0, 0, 0], group: IngredientGroup.almacen), // 173647
  FoodLabel('Amaranto crudo', [
    371,
    13.56,
    65.25,
    7.02,
  ], group: IngredientGroup.almacen), // 170682
  FoodLabel('Amaranto cocido', [
    102,
    3.8,
    18.69,
    1.58,
  ], group: IngredientGroup.almacen), // 170683
  FoodLabel('Arroz salvaje crudo', [
    357,
    14.73,
    74.9,
    1.08,
  ], group: IngredientGroup.almacen), // 169726
  FoodLabel('Arroz salvaje cocido', [
    101,
    3.99,
    21.34,
    0.34,
  ], group: IngredientGroup.almacen), // 168897
  FoodLabel('Aceite de sésamo', [
    884,
    0,
    0,
    100,
  ], group: IngredientGroup.almacen), // 171016
  FoodLabel('Aceite de girasol', [
    884,
    0,
    0,
    100,
  ], group: IngredientGroup.almacen), // 171025
];
String normalizeFood(String s) {
  var t = s.trim().toLowerCase();
  for (final e in const {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'aguacate': 'palta',
    'patata': 'papa',
    'platano': 'banana',
    'fresa': 'frutilla',
    'pimiento': 'morron',
    'calabacin': 'zucchini',
    'cacahuete': 'mani',
    'huevos': 'huevo',
  }.entries) {
    t = t.replaceAll(e.key, e.value);
  }
  return t;
}

FoodLabel? exactFood(String s) {
  final q = normalizeFood(s);
  for (final f in catalog) {
    if (normalizeFood(f.name) == (q == 'huevo' ? 'huevo crudo' : q)) return f;
  }
  return null;
}

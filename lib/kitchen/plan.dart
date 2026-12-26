import '../app/app_state.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/number_formatter.dart';
import '../features/recipes/domain/entities/recipe.dart';
import '../features/recipes/data/recipe_codec.dart';

class Dish {
  Dish(this.recipe, this.boxes);
  final Recipe recipe;
  final Map<String, int> boxes;
  int get count => boxes.values.fold(0, (a, b) => a + b);
  List<RecipeIngredient> get ingredients => [
    for (final i in recipe.ingredients)
      i.scaled(count / recipe.defaultServings),
  ];
  Map<String, dynamic> save() => {
    'recipe': encodeRecipe(recipe)..remove('photo'),
    'boxes': boxes,
  };
  factory Dish.read(Map data) => Dish(
    decodeRecipe(Map<String, dynamic>.from(data['recipe'])),
    Map<String, int>.from(data['boxes']),
  );
  String get label =>
      boxes.entries.map((e) => '${e.key} × ${e.value}').join(' · ');
}

List<Dish> weekDishes(NutriFlowState state, int period) {
  final dishes = <String, Dish>{};
  for (final e in state.weekEntries) {
    final day = DateTime.parse(e.dateKey);
    if (period == 1 && day.weekday > 3 || period == 2 && day.weekday <= 3) {
      continue;
    }
    final recipe = state.recipeById(e.recipeId);
    if (recipe == null) continue;
    final dish = dishes.putIfAbsent(recipe.id, () => Dish(recipe, {}));
    final key =
        '${DateFormatter.weekdayShort(day)} ${day.day}/${day.month} · ${e.category.label}';
    dish.boxes[key] = (dish.boxes[key] ?? 0) + e.servings;
  }
  return dishes.values.toList();
}

String amount(num value, String unit) =>
    '${NumberFormatter.formatQuantity(value.toDouble())} $unit';
String ingredient(RecipeIngredient i) =>
    '${amount(i.quantity, i.unit)} · ${i.name}';

class Supply {
  Supply(this.name, this.unit);
  final String name, unit;
  final parts = <String, double>{};
  final cuts = <String, String>{};
  String? get sharedCut {
    if (parts.length < 2 || cuts.length != parts.length) return null;
    final types = cuts.values.toSet();
    return types.length == 1 ? types.single : null;
  }

  String get total =>
      '${amount(parts.values.fold<double>(0, (a, b) => a + b), unit)} · $name';
  String get split => parts.entries
      .map((e) => '${amount(e.value, unit)} para ${e.key}')
      .join('\n');
}

List<Supply> shopping(List<Dish> dishes) {
  final items = <String, Supply>{};
  final titles = <String, int>{};
  for (final d in dishes) {
    titles[d.recipe.title] = (titles[d.recipe.title] ?? 0) + 1;
  }
  for (final d in dishes) {
    final label = titles[d.recipe.title] == 1
        ? d.recipe.title
        : '${d.recipe.title} (${d.label})';
    for (final i in d.ingredients) {
      final s = PantryStock(i.name, i.quantity, i.unit);
      final item = items.putIfAbsent(
        s.key,
        () => Supply(i.name, s.key.split('|').last),
      );
      item.parts[label] = (item.parts[label] ?? 0) + s.baseAmount;
      // Only group an actual cut if the ingredient is named alongside an
      // explicit cutting direction in every recipe. Otherwise just measure.
      if (i.group == IngredientGroup.frutasYVerduras) {
        final name = NumberFormatter.normalizeForSearch(i.name);
        final found = <String>{};
        for (final step in d.recipe.steps) {
          final line = NumberFormatter.normalizeForSearch(step);
          if (!line.contains(name)) continue;
          for (final (pattern, cut) in [
            (r'\bpicad[oa]s?\b|\bpica\b', 'picado'),
            (r'\ben cubos\b', 'en cubos'),
            (r'\ben rodajas\b', 'en rodajas'),
            (r'\brallad[oa]s?\b|\bralla\b', 'rallado'),
          ]) {
            if (RegExp(pattern).hasMatch(line)) found.add(cut);
          }
        }
        if (found.length == 1) item.cuts[label] = found.single;
      }
    }
  }
  return items.values.toList()
    ..sort((a, b) => b.parts.length.compareTo(a.parts.length));
}

class Task {
  Task(this.dish, this.index, this.text);
  final Dish dish;
  final int index;
  final String text;
  // Only prefill a timer for a single explicit duration. Ranges, sequential
  // timings and vague instructions are deliberately left for the cook.
  int? get minutes {
    final normalized = NumberFormatter.normalizeForSearch(text);
    if (RegExp(r'\d+\s*(?:a|–|-|o)\s*\d+|\bmedio minuto\b')
        .hasMatch(normalized)) {
      return null;
    }
    final matches = RegExp(r'\b(\d{1,3})\s*(minutos?|min|horas?|h)\b')
        .allMatches(normalized)
        .toList();
    if (matches.length != 1) return null;
    final m = matches.single;
    final n = int.parse(m[1]!) * (m[2]!.startsWith('h') ? 60 : 1);
    return n >= 1 && n <= 720 ? n : null;
  }

  String get normalized => NumberFormatter.normalizeForSearch(text);

  // Only genuinely passive instructions get a parallel-work recommendation.
  // Never advise leaving a pan, grill or boiling pot unattended.
  bool get wait =>
      RegExp(r'hornea|horno|repos|enfri|heladera|marin|hidrat')
          .hasMatch(normalized) &&
      !RegExp(
        r'sarten|fuego|herv|fre[ií]|grill|revolv|remov|bati|gira|vigila|mezcla|corta|pica|agrega|actual',
      ).hasMatch(normalized);

  String? get equipment {
    if (RegExp(r'horne|horno').hasMatch(normalized)) return 'Horno';
    if (RegExp(r'sarten|saltea|dora|sella|frie').hasMatch(normalized)) {
      return 'Sartén';
    }
    if (RegExp(r'olla|herv|cuece').hasMatch(normalized)) return 'Olla';
    if (RegExp(r'licua|batidor|procesa').hasMatch(normalized)) {
      return 'Licuadora';
    }
    return null;
  }
}

List<Task> tasks(Dish d) {
  final lines = <String>[];
  for (final raw in d.recipe.steps) {
    for (final step in raw.split(
      RegExp(
        r'(?<=[.!?])\s+|\s+(?:y después|y luego|después de eso|y(?=\s+(?:agregá|sumá|serví|calentá|cociná|horneá|mezclá|dorá|reservá|rellená|forrá|pasala|picá|salteá|asalo|gratiná|condimentá|repartí|dejá|escurrí|armá|cortá|tostá)(?=\s)))\s+',
        caseSensitive: false,
      ),
    )) {
      if (step.trim().isEmpty) continue;
      final side = RegExp(r'(\d+ minutos?) por lado').firstMatch(step);
      if (side != null) {
        lines.add(step.replaceFirst('por lado', 'del primer lado'));
        lines.add(
          'Dalo vuelta. Repetí la cocción del otro lado durante ${side[1]}.',
        );
      } else {
        lines.add(step);
      }
    }
  }
  return [for (final e in lines.indexed) Task(d, e.$1, e.$2)];
}

/// Prefer a passive timed step early, then the longest remaining recipe.
/// Caller must only provide the first unfinished step of each recipe.
Task? recommended(Iterable<Task> ready) {
  final list = ready.toList()
    ..sort((a, b) {
      final passive = (b.wait && b.minutes != null ? 1 : 0).compareTo(
        a.wait && a.minutes != null ? 1 : 0,
      );
      if (passive != 0) return passive;
      return b.dish.recipe.prepMinutes.compareTo(a.dish.recipe.prepMinutes);
    });
  return list.firstOrNull;
}

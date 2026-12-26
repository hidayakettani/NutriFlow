part of 'app_state.dart';

/// Store image payloads separately so checking a shopping item never rewrites photos.
class LocalLibrary {
  LocalLibrary(this.db, {this.cloud});
  final Cloud? cloud;
  String get _prefix => cloud == null ? '' : '${cloud!.url}/${cloud!.owner}/';
  late final _sync = stringMapStoreFactory.store('${_prefix}sync').record('v1');
  final Database db;
  late final _profile = stringMapStoreFactory
      .store('${_prefix}profile')
      .record('v1');
  late final _recipes = stringMapStoreFactory.store('${_prefix}recipes');
  late final _protein = stringMapStoreFactory
      .store('${_prefix}protein')
      .record('v1');
  ProteinPowder? _saved;
  int _revision = 0;

  Future<NutriFlowState> load({DateTime? today}) async {
    final s = NutriFlowState(initialDate: today, library: this);
    await db.transaction((tx) => _read(tx, s));
    return s;
  }

  Future<void> _read(Transaction tx, NutriFlowState s) async {
    final m = await _profile.get(tx);
    if (m == null) return;
    for (final record in await _recipes.find(tx)) {
      s._recipeRepo.upsert(decodeRecipe(record.value));
    }
    final favorites = Set<String>.from(m['favorites'] as List);
    for (final r in s.allRecipes) {
      if (r.isFavorite != favorites.contains(r.id)) {
        s._recipeRepo.toggleFavorite(r.id);
      }
    }
    if (m['goal'] case final String name) {
      s._goal = PersonalGoal.values.byName(name);
    }
    final powder = await _protein.get(tx);
    if (powder != null) {
      s._powder = _saved = ProteinPowder(
        powder['brand'] as String,
        (powder['grams'] as num).toDouble(),
        (powder['values'] as List)
            .cast<num>()
            .map((v) => v.toDouble())
            .toList(),
        photo: powder['photo'] == null
            ? null
            : base64Decode(powder['photo'] as String),
      );
    }
    for (final record in (m['reviews'] as List? ?? const [])) {
      s._reviews.add(Map<String, dynamic>.from(record));
    }
    for (final record in (m['plans'] as List? ?? const [])) {
      s._plans.add(Map<String, dynamic>.from(record));
    }
    s._packed.addAll((m['packed'] as List? ?? const []).cast<String>());
    s._profileName = m['name'] as String;
    s._themeMode = ThemeMode.values.byName(m['theme'] as String);
    final goals = List<int>.from(m['targets'] as List);
    s._targets = NutritionTargets(
      calories: goals[0],
      proteinGrams: goals[1],
      carbsGrams: goals[2],
      fatGrams: goals[3],
    );
    s._customMealCounter = m['mealCounter'] as int;
    s._customItemCounter = m['itemCounter'] as int;
    for (final e in s._plannerRepo.getAllEntries()) {
      s._plannerRepo.removeEntry(e.id);
    }
    for (final e in m['meals'] as List) {
      s._plannerRepo.addEntry(
        MealEntry(
          id: e['id'],
          dateKey: e['date'],
          category: MealCategory.values.byName(e['category']),
          recipeId: e['recipe'],
          servings: e['count'],
        ),
      );
    }
    for (final entry in (m['stock'] as List? ?? const [])) {
      final item = PantryStock(
        entry['name'],
        (entry['amount'] as num).toDouble(),
        entry['unit'],
      );
      s._stock[item.key] = item;
    }
    for (final i in m['items'] as List) {
      s._shoppingRepo.addCustomItem(
        ShoppingItem(
          id: i['id'],
          name: i['name'],
          product: i['product'] == null
              ? null
              : FoodLabel.restore(i['name'], i['product']),
          quantityLabel: i['label'],
          group: IngredientGroup.values.byName(i['group']),
          isCustom: true,
        ),
      );
    }
    for (final id in (m['checks'] as List).cast<String>()) {
      s._shoppingRepo.toggleChecked(id);
    }
    _revision = m['revision'] as int;
  }

  Future<void> write(NutriFlowState s) async {
    final dirty = Set<String>.of(s._dirtyRecipes);
    final changes = {for (final id in dirty) id: s.recipeById(id)};
    final powder = s.powder;
    final profile = <String, Object?>{
      'revision': _revision + 1,
      'reviews': [...s._reviews],
      'plans': [...s._plans],
      'packed': s._packed.toList(),
      'name': s.profileName,
      'goal': s.goal?.name,
      'theme': s.themeMode.name,
      'targets': [
        s.targets.calories,
        s.targets.proteinGrams,
        s.targets.carbsGrams,
        s.targets.fatGrams,
      ],
      'favorites': s.favoriteRecipes.map((r) => r.id).toList(),
      'mealCounter': s._customMealCounter,
      'itemCounter': s._customItemCounter,
      'meals': [
        for (final e in s._plannerRepo.getAllEntries())
          {
            'id': e.id,
            'date': e.dateKey,
            'category': e.category.name,
            'recipe': e.recipeId,
            'count': e.servings,
          },
      ],
      'stock': s.stock.map((item) => item.encode()).toList(),
      'items': [
        for (final i in s._shoppingRepo.getCustomItems())
          {
            'id': i.id,
            'name': i.name,
            if (i.product != null) 'product': i.product!.encode(),
            'label': i.quantityLabel,
            'group': i.group.name,
          },
      ],
      'checks': s._shoppingRepo.getCheckedIds().toList(),
    };
    await db.transaction((tx) async {
      final existing = await _profile.get(tx);
      if ((existing?['revision'] ?? 0) != _revision) throw const StaleLibrary();
      for (final change in changes.entries) {
        final record = _recipes.record(change.key);
        if (change.value == null) {
          await record.delete(tx);
        } else {
          await record.put(tx, encodeRecipe(change.value!));
        }
      }
      if (!identical(powder, _saved)) {
        if (powder == null) {
          await _protein.delete(tx);
        } else {
          await _protein.put(tx, {
            'brand': powder.brand,
            'grams': powder.grams,
            'values': powder.perScoop,
            if (powder.photo != null) 'photo': base64Encode(powder.photo!),
          });
        }
      }
      await _profile.put(tx, profile);
    });
    _saved = powder;
    _revision++;
    for (final e in changes.entries) {
      if (identical(s.recipeById(e.key), e.value)) {
        s._dirtyRecipes.remove(e.key);
      }
    }
  }
}

class StaleLibrary implements Exception {
  const StaleLibrary();
}

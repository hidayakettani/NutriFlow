part of 'app_state.dart';

extension LibrarySync on LocalLibrary {
  Future<Map<String, dynamic>?> snapshot() async => db.transaction((tx) async {
    final profile = await _profile.get(tx);
    if (profile == null) return null;
    if (profile['revision'] != _revision) throw const StaleLibrary();
    return <String, dynamic>{
      'version': 1,
      'profile': profile,
      'recipes': [for (final r in await _recipes.find(tx)) r.value],
      'protein': await _protein.get(tx),
    };
  });

  // Pull into the account store atomically. Never replace the device-only library.
  Future<NutriFlowState> _install(
    Map<String, dynamic> data,
    int remote,
    int expected,
  ) async {
    final next = LocalLibrary(db, cloud: cloud);
    final state = NutriFlowState(library: next);
    await db.transaction((tx) async {
      if (((await _profile.get(tx))?['revision'] ?? 0) != expected) {
        throw const StaleLibrary();
      }
      await _recipes.delete(tx);
      for (final raw in data['recipes'] as List) {
        final record = Map<String, dynamic>.from(raw);
        final recipe = decodeRecipe(record);
        if (!recipe.personal) throw const FormatException();
        await _recipes.record(recipe.id).put(tx, record);
      }
      if (data['protein'] == null) {
        await _protein.delete(tx);
      } else {
        await _protein.put(tx, Map<String, dynamic>.from(data['protein']));
      }
      final profile = Map<String, dynamic>.from(data['profile']);
      profile['revision'] = expected + 1;
      await _profile.put(tx, profile);
      await _sync.put(tx, {'remote': remote, 'local': expected + 1});
      await next._read(tx, state);
    });
    return state;
  }

  Future<NutriFlowState?> synchronize({LocalLibrary? seed}) async {
    final api = cloud;
    if (api == null || api.owner.isEmpty) {
      throw StateError('Missing signed-in account');
    }
    final meta = await _sync.get(db);
    final known = (meta?['remote'] ?? 0) as int;
    final saved = (meta?['local'] ?? 0) as int;
    final initial = _revision;
    final (remote, data) = await api.pull(known);
    if (remote != known) {
      if (saved != initial || data == null) throw Cloud.conflict;
      return _install(data, remote, initial);
    }
    if (initial == saved && remote != 0) return null;
    final payload =
        await snapshot() ?? (seed == null ? null : await seed.snapshot());
    if (payload == null) return null;
    final rev = await api.push(known, payload);
    if (initial == 0) return _install(payload, rev, initial);
    await db.transaction((tx) async {
      final latest = await _sync.get(tx);
      if ((latest?['remote'] ?? 0) != known) throw const StaleLibrary();
      await _sync.put(tx, {'remote': rev, 'local': initial});
    });
    return null;
  }
}

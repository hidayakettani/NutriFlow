import 'package:material_ui/material_ui.dart';

import '../../core/services/catalog.dart';
import '../../core/services/store_catalog.dart';
import '../../core/services/open_food_facts_contract.dart';
import '../../features/recipes/domain/entities/recipe.dart';

Future<FoodLabel?> pickFood(
  BuildContext context, {
  String query = '',
  bool shopping = false,
}) => showModalBottomSheet<FoodLabel>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _Picker(query, shopping),
);

class _Picker extends StatefulWidget {
  const _Picker(this.query, this.shopping);
  final String query;
  final bool shopping;
  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  late String q = widget.query;
  String? store, message;
  bool working = false;
  List<FoodLabel>? online;
  Future<void> lookup() async {
    if (working || q.trim().length < 2) return;
    setState(() {
      working = true;
      message = null;
      online = null;
    });
    try {
      final hits = await OpenFoodFactsService.search(q, store);
      if (!mounted) return;
      online = hits;
      if (hits.isEmpty) {
        message = 'Sin resultados. Probá otra marca o quitá el filtro.';
      }
    } catch (e) {
      message = e is FormatException && e.message == 'wait'
          ? 'Esperá unos segundos entre búsquedas.'
          : 'No se pudo consultar el catálogo online. Probá de nuevo o usá los básicos.';
    } finally {
      if (mounted) setState(() => working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final local = (storeCatalog[store] ?? catalog)
        .where(
          (f) =>
              normalizeFood(f.name).contains(normalizeFood(q)) ||
              (f.code.isNotEmpty && f.code.contains(q.trim())),
        )
        .toList();
    final list = online ?? local;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: .95,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              sliver: SliverList.list(
                children: [
                  Text(
                    widget.shopping
                        ? 'Buscar para la lista'
                        : 'Elegí un ingrediente',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    initialValue: q,
                    enabled: !working,
                    maxLength: 80,
                    decoration: const InputDecoration(
                      labelText: 'Nombre o código de barras',
                      hintText: 'Ej. avena',
                      counterText: '',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => setState(() {
                      q = v;
                      online = null;
                      message = null;
                    }),
                    onFieldSubmitted: (_) => lookup(),
                  ),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final s in OpenFoodFactsService.stores)
                        FilterChip(
                          label: Text(s),
                          selected: store == s,
                          onSelected: working
                              ? null
                              : (v) => setState(() {
                                  store = v ? s : null;
                                  online = null;
                                  message = null;
                                }),
                        ),
                    ],
                  ),
                  FilledButton.tonalIcon(
                    onPressed: q.trim().length < 2 || working ? null : lookup,
                    icon: const Icon(Icons.storefront_outlined),
                    label: Text(
                      RegExp(r'^\d{8,14}$').hasMatch(q.trim())
                          ? 'Buscar código en todo el mundo'
                          : 'Buscar productos en España',
                    ),
                  ),
                  Text(
                    'Open Food Facts · Datos ODbL y fotos CC BY-SA. Tiendas informadas por la comunidad, sin garantía de stock. El código busca a nivel mundial. Verificá la etiqueta y la unidad.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (working) const LinearProgressIndicator(),
                  if (message != null) Text(message!),
                  const Divider(),
                  if (online == null)
                    Text(
                      store == null
                          ? 'Básicos sin conexión · USDA (${local.length})'
                          : 'Selección de $store · ${local.length}',
                      style: Theme.of(context).textTheme.titleMedium,
                    )
                  else
                    TextButton(
                      onPressed: () => setState(() {
                        online = null;
                        message = null;
                      }),
                      child: Text(
                        store == null
                            ? 'Volver a los básicos'
                            : 'Volver a $store',
                      ),
                    ),
                  if (list.isEmpty && online == null)
                    const Text(
                      'No está en la selección. Tocá Buscar productos en España para consultar más resultados.',
                    ),
                ],
              ),
            ),
            SliverList.builder(
              itemCount: list.length,
              itemBuilder: (context, i) {
                final f = list[i];
                final enabled = f.complete || widget.shopping;
                return ListTile(
                  enabled: enabled,
                  onTap: enabled ? () => Navigator.pop(context, f) : null,
                  leading: f.image.isEmpty
                      ? const Icon(Icons.restaurant_outlined)
                      : Image.network(
                          f.image,
                          width: 48,
                          height: 60,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.image_not_supported_outlined),
                        ),
                  title: Text(f.name),
                  subtitle: Text(
                    [
                      if (f.complete)
                        '${f.values[0]} kcal · ${f.values[1]} g proteína · ${f.values[2]} g carb. · ${f.values[3]} g grasas / 100 ${f.unit}'
                      else
                        'Información nutricional incompleta',
                      if (f.stores.isNotEmpty) 'Tiendas: ${f.stores}',
                      if (f.code.isNotEmpty) f.code,
                    ].join('\n'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

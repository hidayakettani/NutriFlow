# Nutrition, products and weekly menus

## Reproduce an estimate

In Recetas → Crear receta, use Buscar alimento o producto. Select 150 g of Pechuga de pollo cruda, 100 g of Arroz blanco crudo and 10 g of Aceite de oliva. Set Porciones to 2. Expect 317 kcal and 20 g of protein per portion. Switching to cooked rice should change the totals.

The offline catalog contains 103 [USDA FoodData Central SR Legacy records](https://fdc.nal.usda.gov/download-datasets/). Each entry in lib/core/services/catalog.dart cites its FDC ID. Values are per 100 g of edible food, in the order energy (1008), protein (1003), carbohydrate by difference (1005, includes fiber), fat (1004). Packaged foods may use different carbohydrate definitions. Round each nutrient only after summing and dividing. A whole egg counts as approximately 50 g. Weigh other ingredients or use manual mode for unsupported measures. Demo recipes still contain illustrative values.

## Packaged products

Search by name in Spain through [Search-a-licious](https://search.openfoodfacts.org/) or enter a barcode for worldwide lookup. Only submitted queries go to Open Food Facts. Displaying images also contacts its image host. Selected product metadata is stored locally. Photos require a connection. Confirm the basis on the label, especially liquids. The app infers ml from a volume declaration or package size. Community store tags do not establish current availability, prices or stock.

Data from [Open Food Facts contributors](https://world.openfoodfacts.org/data) under [ODbL](https://opendatacommons.org/licenses/odbl/1-0/). Product photographs by Open Food Facts contributors under [CC BY-SA](https://creativecommons.org/licenses/by-sa/3.0/). Look up the source at https://world.openfoodfacts.org/product/ followed by the barcode.

## Plan a week

Armar mi semana previews a combination for each day, one portion per slot. The ranking considers calorie and protein targets, favorites, cuisine preferences and scheduled repeats within 60 days around the selected week. It discourages repeats without promising exact targets or a unique menu. Applying the preview replaces the selected week. Cancel to leave it untouched. Cocinar en tandas groups scheduled portions and shows scaled ingredient amounts alongside the original instructions.

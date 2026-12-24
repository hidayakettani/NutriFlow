/// Centralized Argentine Spanish user-facing strings and ingredient synonyms.
///
/// Keeping all UI copy here prepares the project for future localization
/// without coupling copy directly to layout widgets.
abstract final class AppStrings {
  // Brand & common
  static const String appName = 'NutriFlow';
  static const String demoBadge = 'Datos de demostración';
  static const String previewBadge = 'Vista previa';
  static const String previewDisclaimer =
      'Esta sección muestra datos de ejemplo locales. Los cambios viven solo en esta sesión y no se sincronizan todavía.';
  static const String cancel = 'Cancelar';
  static const String save = 'Guardá';
  static const String saveVerb = 'Guardar';
  static const String close = 'Cerrar';
  static const String reset = 'Restablecer';
  static const String apply = 'Aplicar';
  static const String today = 'Hoy';
  static const String clearFilters = 'Limpiar filtros';
  static const String all = 'Todas';
  static const String back = 'Volver';
  static const String servings = 'Porciones';
  static const String servingSingular = 'porción';
  static const String servingPlural = 'porciones';
  static const String minutesShort = 'min';
  static const String kcalUnit = 'kcal';
  static const String proteinLabel = 'Proteína';
  static const String carbsLabel = 'Carbohidratos';
  static const String fatLabel = 'Grasas';
  static const String proteinShort = 'de proteína';
  static const String sessionOnlyNotice =
      'Cambio aplicado en la sesión actual (demo local, sin guardado permanente).';

  // Primary navigation destinations
  static const String navWeek = 'Mi semana';
  static const String navWeekShort = 'Semana';
  static const String navRecipes = 'Recetas';
  static const String navShopping = 'Compras';
  static const String navPantry = 'Despensa';

  // Secondary destinations (user menu)
  static const String navNutrition = 'Nutrición';
  static const String navBatchCooking = 'Cocinar en tandas';
  static const String navHistory = 'Historial';
  static const String navFavorites = 'Favoritos';
  static const String navSettings = 'Configuración';

  // Theme & user menu
  static const String lightMode = 'Modo claro';
  static const String darkMode = 'Modo oscuro';
  static const String switchTheme = 'Cambiar tema';
  static const String localProfileLabel = 'Perfil demo local';

  // Dashboard / Weekly planner
  static String greeting(String name) => '¡Hola, $name!';
  static String dayMenuTitle(String weekdayLower) => 'Menú del $weekdayLower';
  static const String previousWeek = 'Semana anterior';
  static const String nextWeek = 'Semana siguiente';
  static const String backToToday = 'Volver a hoy';
  static const String dayTotal = 'Total del día';
  static const String editTarget = 'Editar objetivo';
  static const String editTargetsTitle = 'Editar objetivos diarios';
  static const String editTargetsSubtitle =
      'Estos valores son solo referencias personales de ejemplo. NutriFlow no prescribe metas nutricionales.';
  static const String emptyDayTitle = 'Todavía no agregaste comidas para este día';
  static const String emptyDaySubtitle =
      'Elegí recetas del catálogo para armar tu menú o volvé al día de hoy.';
  static const String exploreRecipes = 'Explorar recetas';
  static const String addMealAction = 'Sumar al menú';
  static const String mealAddedSnackbar = 'Receta sumada a tu menú (solo sesión demo).';

  // Quick actions
  static const String actionAddRecipe = 'Agregar receta';
  static const String actionBuildWeek = 'Armar mi semana';
  static const String actionCreateShoppingList = 'Crear lista de compras';
  static const String actionBatchCook = 'Preparar en tandas';
  static const String addRecipePreviewTitle = 'Agregar receta propia';
  static const String addRecipePreviewBody =
      'Próximamente vas a poder crear tus propias recetas, cargar ingredientes en gramos y obtener el cálculo nutricional automático. Esta vista es una vista previa del flujo.';

  // Recipes & filters
  static const String recipesTitle = 'Recetas';
  static const String recipesSubtitle =
      'Elegí entre 16 ideas caseras de cocina argentina, asiática, española y mediterránea.';
  static const String searchHint =
      'Buscá por receta o ingrediente (ej. palta, aguacate, frutillas, pollo)...';
  static const String filterCuisine = 'Cocina';
  static const String filterHighProtein = 'Alta en proteína';
  static const String filterFavoritesOnly = 'Solo favoritos';
  static const String filterMaxCalories = 'Calorías máx.';
  static const String filterMinProtein = 'Proteína mín.';
  static const String filterMaxTime = 'Tiempo máx.';
  static const String filterIngredient = 'Ingrediente';
  static const String filterIngredientHint = 'Ej: palta, salmón, arroz...';
  static const String moreFilters = 'Más filtros';
  static const String noRecipesFound = 'No encontramos recetas con esos filtros.';
  static const String noRecipesFoundSubtitle =
      'Probá limpiar algún filtro o buscá con otro ingrediente.';
  static const String ingredientsTitle = 'Ingredientes';
  static const String instructionsTitle = 'Preparación';
  static const String nutritionPerServingTitle = 'Información nutricional ilustrativa';
  static const String nutritionDemoFootnote =
      'Valores aproximados de demostración por porción. Se ajustan proporcionalmente al cambiar la cantidad de porciones.';
  static const String cuisineLabel = 'Cocina';
  static const String prepTimeLabel = 'Tiempo';
  static const String favoriteAddTooltip = 'Agregar a favoritos';
  static const String favoriteRemoveTooltip = 'Quitar de favoritos';
  static const String addToDayLabel = 'Sumar al menú de';
  static const String openDetailHint = 'Ver receta';

  // Shopping list
  static const String shoppingTitle = 'Lista de compras';
  static const String shoppingEmptyDay = 'No hay ingredientes para el menú seleccionado.';
  static const String alreadyAtHomeTitle = 'Ya tenés en casa';
  static const String addProduct = 'Agregar producto';
  static const String addProductTitle = 'Agregar producto a la lista';
  static const String productNameLabel = 'Producto';
  static const String productQuantityLabel = 'Cantidad';
  static const String productCategoryLabel = 'Categoría';
  static const String shoppingHint =
      'Marcá lo que ya compraste. Se calcula en tiempo real a partir de tu menú demo.';
  static const String shoppingWeekScope = 'Menú del día';
  static const String shoppingFullWeekScope = 'Toda la semana';
  static const String shoppingCheckedSummary = 'listos';

  // Pantry
  static const String pantryTitle = 'Despensa';
  static const String pantrySubtitle =
      'Controlá los ingredientes que ya tenés en casa antes de salir a comprar.';
  static const String pantryFutureCardTitle = 'Próximamente: escaneo e imágenes reales';
  static const String pantryFutureCardBody =
      'La arquitectura ya contempla la futura integración con Open Food Facts para incorporar códigos de barra y fotografías verificadas de productos. No se consulta ninguna API externa en esta fase.';

  // Nutrition preview
  static const String nutritionTitle = 'Nutrición';
  static const String nutritionSubtitle =
      'Seguimiento visual de tus totales diarios y semanales con datos de demostración.';
  static const String weeklyOverviewTitle = 'Resumen semanal (demo)';

  // Batch cooking preview
  static const String batchCookingTitle = 'Cocinar en tandas';
  static const String batchCookingSubtitle =
      'Organizá tu preparación del domingo para ahorrar tiempo entre semana.';

  // History preview
  static const String historyTitle = 'Historial';
  static const String historySubtitle =
      'Revisá los menús que cocinaste y tus recetas más repetidas.';

  // Favorites
  static const String favoritesTitle = 'Favoritos';
  static const String favoritesSubtitle =
      'Guardá las recetas que más te gustan para tenerlas siempre a mano.';
  static const String favoritesEmptyTitle = 'Todavía no tenés recetas favoritas';
  static const String favoritesEmptySubtitle =
      'Tocá el corazón en cualquier receta para sumarla acá.';

  // Settings
  static const String settingsTitle = 'Configuración';
  static const String settingsSubtitle =
      'Personalizá tu experiencia local de NutriFlow.';
  static const String profileNameLabel = 'Nombre para el saludo';
  static const String profileNameHelper =
      'Solo se usa localmente en esta sesión demo.';
  static const String appearanceSection = 'Apariencia';
  static const String targetsSection = 'Objetivos diarios de ejemplo';
  static const String aboutSection = 'Acerca de NutriFlow';
  static const String aboutBody =
      'Prototipo visual e interactivo con datos de demostración. Sin autenticación, sin nube ni persistencia permanente en esta etapa.';

  /// Spanish ingredient synonym groups (Argentine & neutral variants).
  /// Searching for any token matches recipes containing any synonym in the group.
  static const List<List<String>> ingredientSynonyms = [
    ['palta', 'aguacate'],
    ['frutilla', 'frutillas', 'fresa', 'fresas'],
    ['ananá', 'anana', 'piña', 'pina'],
    ['zapallito', 'calabacín', 'calabacin', 'zucchini'],
    ['papa', 'papas', 'patata', 'patatas'],
    ['batata', 'boniato', 'camote'],
    ['choclo', 'maíz', 'maiz'],
    ['arveja', 'arvejas', 'guisante', 'guisantes'],
    ['durazno', 'melocotón', 'melocoton'],
    ['damasco', 'albaricoque'],
    ['poroto', 'porotos', 'frijol', 'frijoles', 'alubia', 'alubias'],
    ['maní', 'mani', 'cacahuate', 'cacahuete'],
    ['cebolla de verdeo', 'verdeo', 'cebollín', 'cebollin', 'ciboulette'],
    ['ají', 'aji', 'pimiento', 'morrón', 'morron'],
  ];

  /// Day names in Argentine Spanish (index 0 = Monday .. 6 = Sunday).
  static const List<String> weekdaysFull = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  /// Short day labels matching the mockup (Lun, Mar, Mié...).
  static const List<String> weekdaysShort = [
    'Lun',
    'Mar',
    'Mié',
    'Jue',
    'Vie',
    'Sáb',
    'Dom',
  ];

  /// Lowercase month names in Spanish (index 0 = enero .. 11 = diciembre).
  static const List<String> monthsFull = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];
}

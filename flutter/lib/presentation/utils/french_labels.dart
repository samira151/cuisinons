/// Helpers d'affichage français pour les noms retournés en anglais par TheMealDB.
class FrenchLabels {
  const FrenchLabels._();

  static const Map<String, String> _categories = {
    'Beef': 'Bœuf',
    'Breakfast': 'Petit-déjeuner',
    'Chicken': 'Poulet',
    'Dessert': 'Dessert',
    'Goat': 'Chèvre',
    'Lamb': 'Agneau',
    'Miscellaneous': 'Divers',
    'Pasta': 'Pâtes',
    'Pork': 'Porc',
    'Seafood': 'Fruits de mer',
    'Side': 'Accompagnement',
    'Starter': 'Entrée',
    'Vegan': 'Végan',
    'Vegetarian': 'Végétarien',
  };

  static const Map<String, String> _areas = {
    'American': 'Américaine',
    'British': 'Britannique',
    'Canadian': 'Canadienne',
    'Chinese': 'Chinoise',
    'Croatian': 'Croate',
    'Dutch': 'Néerlandaise',
    'Egyptian': 'Égyptienne',
    'Filipino': 'Philippine',
    'French': 'Française',
    'Greek': 'Grecque',
    'Indian': 'Indienne',
    'Irish': 'Irlandaise',
    'Italian': 'Italienne',
    'Jamaican': 'Jamaïcaine',
    'Japanese': 'Japonaise',
    'Kenyan': 'Kényane',
    'Malaysian': 'Malaisienne',
    'Mexican': 'Mexicaine',
    'Moroccan': 'Marocaine',
    'Polish': 'Polonaise',
    'Portuguese': 'Portugaise',
    'Russian': 'Russe',
    'Spanish': 'Espagnole',
    'Thai': 'Thaïlandaise',
    'Tunisian': 'Tunisienne',
    'Turkish': 'Turque',
    'Ukrainian': 'Ukrainienne',
    'Vietnamese': 'Vietnamienne',
  };

  static String categorySubtitle(String apiName) => _categories[apiName] ?? '';

  static String translateArea(String area) => _areas[area] ?? area;

  static String translateCategory(String category) =>
      _categories[category] ?? category;

  static String formatDuration(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 86400);
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:$mm:$ss';
    }
    return '$mm:$ss';
  }

  static String formatDurationSemantics(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 86400);
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final parts = <String>[];
    if (hours > 0) {
      parts.add('$hours heure${hours > 1 ? 's' : ''}');
    }
    if (minutes > 0) {
      parts.add('$minutes minute${minutes > 1 ? 's' : ''}');
    }
    if (seconds > 0 || parts.isEmpty) {
      parts.add('$seconds seconde${seconds > 1 ? 's' : ''}');
    }
    return parts.join(' et ');
  }
}

class ApiEndpoints {
  static const String baseUrl = 'https://www.fonctionpublique.gouv.ci';
  static const String apiBase = '$baseUrl/api'; // À exposer côté serveur PHP/Symfony
  static const String actualitesUrl = '$apiBase/actualites.php';
  static const String concoursUrl = '$apiBase/concours.php';
  static const String communiquesUrl = '$apiBase/communiques.php';
  static const String documentationUrl = '$apiBase/documentation.php';
  static const String flashInfoUrl = '$apiBase/flash_info.php';
  static const String annuaireUrl = '$apiBase/annuaire.php';

  static String resolveMediaUrl(String? pathOrFile, {String folder = '_actualite'}) {
    if (pathOrFile == null || pathOrFile.trim().isEmpty) return '';
    final trimmed = pathOrFile.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return '$baseUrl/assets/rubriques/$folder/$trimmed';
  }
}
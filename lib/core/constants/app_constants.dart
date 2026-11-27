class AppConstants {
  AppConstants._();

  // Identité de l'application et de l'institution
  static const String appName = 'Fonction Publique CI';
  static const String institutionShortName = 'MFP';
  static const String institutionFullName =
      'Ministère d’État, Ministère de la Fonction Publique et de la Modernisation de l’Administration'; //[cite: 1]
  static const String countryName = 'République de Côte d’Ivoire';

  // Coordonnées de repli issues de la table `annuaire` de mfp_site_bd
  static const String defaultEmail = 'info@fonctionpublique.gouv.ci'; //[cite: 1]
  static const String defaultSupportEmail = 'info@fonctionpublique.gouv.ci'; //[cite: 1]
  static const String defaultStandardPhone = '(+225) 0747506307'; //[cite: 1]
  static const String defaultCallCenterPhone = '(+225) 0747506307'; //[cite: 1]
  static const String defaultFax = '(+225) 0747506307'; //[cite: 1]

  // Dossiers médias et assets locaux
  static const String assetsImagesPath = 'assets/images';
  static const String logoAsset = '$assetsImagesPath/logo_mfp.png';
  static const String placeholderActuAsset = '$assetsImagesPath/placeholder_actu.png';

  static const String actualiteMediaFolder = '_actualite';
  static const String documentationMediaFolder = '_documentation';
  static const String communiqueMediaFolder = '_communique';
  static const String banniereMediaFolder = '_banniere';

  // Valeurs de statut / filtres de la base `mfp_site_bd`
  static const String statusActive = '1';
  static const String statusInactive = '0';
  static const String urgentFlagActive = '1';

  // Paramètres réseau et affichage
  static const Duration apiTimeout = Duration(seconds: 8);
  static const double defaultBorderRadius = 16.0;
  static const double defaultPadding = 16.0;
  static const String dateFormatDisplay = 'dd/MM/yyyy à HH:mm';
}
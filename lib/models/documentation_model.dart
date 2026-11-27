import '../core/constants/app_constants.dart';

class DocumentationModel {
  final int id;
  final int? idCategorieId;
  final String categorieLibelle;
  final int? userInsId;
  final int? userUpdId;
  final String etat;
  final String? typeLien;
  final String? imageWide;
  final String? titre;
  final String document;
  final String? resume;
  final String? contenu;
  final DateTime? dateIns;
  final DateTime? dateUpd;

  const DocumentationModel({
    required this.id,
    this.idCategorieId,
    required this.categorieLibelle,
    this.userInsId,
    this.userUpdId,
    required this.etat,
    this.typeLien,
    this.imageWide,
    this.titre,
    required this.document,
    this.resume,
    this.contenu,
    this.dateIns,
    this.dateUpd,
  });

  bool get isActif => etat == AppConstants.statusActive;

  /// Titre affiché dans l'interface (priorité à titre, puis document, puis libellé par défaut)
  String get displayTitle {
    final cleanTitre = titre?.trim();
    if (cleanTitre != null && cleanTitre.isNotEmpty) return cleanTitre;

    final cleanDoc = document.trim();
    if (cleanDoc.isNotEmpty) return cleanDoc;

    return 'Document officiel';
  }

  /// Indique si le champ `document` contient déjà une URL complète
  bool get isExternalUrl {
    final lower = document.trim().toLowerCase();
    return lower.startsWith('http://') || lower.startsWith('https://');
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString().trim());
  }

  static String? _parseNullableString(dynamic value) {
    if (value == null) return null;
    final str = value.toString().trim();
    return str.isEmpty ? null : str;
  }

  static DateTime? _parseDate(dynamic value) {
    final str = _parseNullableString(value);
    if (str == null) return null;
    return DateTime.tryParse(str.replaceFirst(' ', 'T'));
  }

  factory DocumentationModel.fromJson(Map<String, dynamic> json) {
    return DocumentationModel(
      id: _parseInt(json['id']) ?? 0,
      idCategorieId: _parseInt(json['id_categorie_id']),
      categorieLibelle: _parseNullableString(json['lib_categorie']) ??
          _parseNullableString(json['categorie']) ??
          'Documentation générale',
      userInsId: _parseInt(json['user_ins_id']),
      userUpdId: _parseInt(json['user_upd_id']),
      etat: _parseNullableString(json['etat']) ?? AppConstants.statusActive,
      typeLien: _parseNullableString(json['type_lien']),
      imageWide: _parseNullableString(json['image_wide']),
      titre: _parseNullableString(json['titre']),
      document: _parseNullableString(json['document']) ?? '',
      resume: _parseNullableString(json['resume']),
      contenu: _parseNullableString(json['contenu']),
      dateIns: _parseDate(json['date_ins']),
      dateUpd: _parseDate(json['date_upd']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_categorie_id': idCategorieId,
      'lib_categorie': categorieLibelle,
      'user_ins_id': userInsId,
      'user_upd_id': userUpdId,
      'etat': etat,
      'type_lien': typeLien,
      'image_wide': imageWide,
      'titre': titre,
      'document': document,
      'resume': resume,
      'contenu': contenu,
      'date_ins': dateIns?.toIso8601String(),
      'date_upd': dateUpd?.toIso8601String(),
    };
  }
}
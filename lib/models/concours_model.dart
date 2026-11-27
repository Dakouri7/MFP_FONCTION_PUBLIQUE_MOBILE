import '../core/constants/app_constants.dart';

class ConcoursModel {
  final int id;
  final int? userInsId;
  final int? userUpdId;
  final String libConcours;
  final String description;
  final String lien;
  final String titre;
  final String url;
  final String? image;
  final String statut;
  final DateTime? dateIns;
  final DateTime? dateUpd;

  const ConcoursModel({
    required this.id,
    this.userInsId,
    this.userUpdId,
    required this.libConcours,
    required this.description,
    required this.lien,
    required this.titre,
    required this.url,
    this.image,
    required this.statut,
    this.dateIns,
    this.dateUpd,
  });

  bool get isActif => statut == AppConstants.statusActive;

  /// Titre principal affiché dans l'interface (priorité à titre, puis libConcours)
  String get displayTitle {
    final cleanTitre = titre.trim();
    if (cleanTitre.isNotEmpty) return cleanTitre;
    return libConcours.trim().isNotEmpty
        ? libConcours.trim()
        : 'Concours administratif';
  }

  /// Lien externe ou document PDF à ouvrir (priorité à url, puis lien)
  String get targetUrl {
    final cleanUrl = url.trim();
    if (cleanUrl.isNotEmpty) return cleanUrl;
    return lien.trim();
  }

  bool get hasValidTarget => targetUrl.isNotEmpty;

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

  factory ConcoursModel.fromJson(Map<String, dynamic> json) {
    return ConcoursModel(
      id: _parseInt(json['id']) ?? 0,
      userInsId: _parseInt(json['user_ins_id']),
      userUpdId: _parseInt(json['user_upd_id']),
      libConcours: _parseNullableString(json['libconcours']) ?? '',
      description: _parseNullableString(json['description']) ?? '',
      lien: _parseNullableString(json['lien']) ?? '',
      titre: _parseNullableString(json['titre']) ?? '',
      url: _parseNullableString(json['url']) ?? '',
      image: _parseNullableString(json['image']),
      statut:
          _parseNullableString(json['statut']) ?? AppConstants.statusInactive,
      dateIns: _parseDate(json['dateins'] ?? json['date_ins']),
      dateUpd: _parseDate(json['dateupd'] ?? json['date_upd']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_ins_id': userInsId,
      'user_upd_id': userUpdId,
      'libconcours': libConcours,
      'description': description,
      'lien': lien,
      'titre': titre,
      'url': url,
      'image': image,
      'statut': statut,
      'dateins': dateIns?.toIso8601String(),
      'dateupd': dateUpd?.toIso8601String(),
    };
  }
}
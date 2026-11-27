import '../core/constants/app_constants.dart';

class CommuniqueModel {
  final int id;
  final int? userInsId;
  final int? userUpdId;
  final int etat;
  final String typeLien;
  final String? lien;
  final String? typeImage;
  final String? url;
  final int? partage;
  final String? image;
  final String titre;
  final String resume;
  final String contenu;
  final DateTime? dateIns;
  final DateTime? dateUpd;

  const CommuniqueModel({
    required this.id,
    this.userInsId,
    this.userUpdId,
    required this.etat,
    required this.typeLien,
    this.lien,
    this.typeImage,
    this.url,
    this.partage,
    this.image,
    required this.titre,
    required this.resume,
    required this.contenu,
    this.dateIns,
    this.dateUpd,
  });

  bool get isActif => etat == 1 || etat.toString() == AppConstants.statusActive;
  bool get isPartageActif => partage == 1;

  /// Retourne l'URL ou le lien externe disponible (priorité à url, puis lien)
  String? get externalLink {
    if (url != null && url!.trim().isNotEmpty) return url!.trim();
    if (lien != null && lien!.trim().isNotEmpty) return lien!.trim();
    return null;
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

  factory CommuniqueModel.fromJson(Map<String, dynamic> json) {
    return CommuniqueModel(
      id: _parseInt(json['id']) ?? 0,
      userInsId: _parseInt(json['user_ins_id']),
      userUpdId: _parseInt(json['user_upd_id']),
      etat: _parseInt(json['etat']) ?? 0,
      typeLien: _parseNullableString(json['typelien']) ?? '',
      lien: _parseNullableString(json['lien']),
      typeImage: _parseNullableString(json['type_image']),
      url: _parseNullableString(json['url']),
      partage: _parseInt(json['partage']),
      image: _parseNullableString(json['image']),
      titre: _parseNullableString(json['titre']) ?? 'Communiqué officiel',
      resume: _parseNullableString(json['resume']) ?? '',
      contenu: _parseNullableString(json['contenu']) ??
          _parseNullableString(json['resume']) ??
          '',
      dateIns: _parseDate(json['dateins'] ?? json['date_ins']),
      dateUpd: _parseDate(json['dateupd'] ?? json['date_upd']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_ins_id': userInsId,
      'user_upd_id': userUpdId,
      'etat': etat,
      'typelien': typeLien,
      'lien': lien,
      'type_image': typeImage,
      'url': url,
      'partage': partage,
      'image': image,
      'titre': titre,
      'resume': resume,
      'contenu': contenu,
      'dateins': dateIns?.toIso8601String(),
      'dateupd': dateUpd?.toIso8601String(),
    };
  }
}
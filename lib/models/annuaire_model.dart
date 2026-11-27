import '../core/constants/app_constants.dart';

class AnnuaireModel {
  final int id;
  final int? userInsId;
  final int? userUpdId;
  final String etat;
  final String? typeLien;
  final String? imageWide;
  final String? titre;
  final String? resume;
  final String? contenu;
  final DateTime? dateIns;
  final DateTime? dateUpd;
  final String email;
  final String support;
  final String standard;
  final String callCenter;
  final String fax;

  const AnnuaireModel({
    required this.id,
    this.userInsId,
    this.userUpdId,
    required this.etat,
    this.typeLien,
    this.imageWide,
    this.titre,
    this.resume,
    this.contenu,
    this.dateIns,
    this.dateUpd,
    required this.email,
    required this.support,
    required this.standard,
    required this.callCenter,
    required this.fax,
  });

  bool get isActif => etat == AppConstants.statusActive;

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

  factory AnnuaireModel.fromJson(Map<String, dynamic> json) {
    return AnnuaireModel(
      id: _parseInt(json['id']) ?? 1,
      userInsId: _parseInt(json['user_ins_id']),
      userUpdId: _parseInt(json['user_upd_id']),
      etat: _parseNullableString(json['etat']) ?? AppConstants.statusActive,
      typeLien: _parseNullableString(json['type_lien']),
      imageWide: _parseNullableString(json['image_wide']),
      titre: _parseNullableString(json['titre']),
      resume: _parseNullableString(json['resume']),
      contenu: _parseNullableString(json['contenu']),
      dateIns: _parseDate(json['date_ins']),
      dateUpd: _parseDate(json['date_upd']),
      email: _parseNullableString(json['e_mail']) ?? AppConstants.defaultEmail,
      support: _parseNullableString(json['support']) ??
          AppConstants.defaultSupportEmail,
      standard: _parseNullableString(json['standard']) ??
          AppConstants.defaultStandardPhone,
      callCenter: _parseNullableString(json['call_center']) ??
          AppConstants.defaultCallCenterPhone,
      fax: _parseNullableString(json['fax']) ?? AppConstants.defaultFax,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_ins_id': userInsId,
      'user_upd_id': userUpdId,
      'etat': etat,
      'type_lien': typeLien,
      'image_wide': imageWide,
      'titre': titre,
      'resume': resume,
      'contenu': contenu,
      'date_ins': dateIns?.toIso8601String(),
      'date_upd': dateUpd?.toIso8601String(),
      'e_mail': email,
      'support': support,
      'standard': standard,
      'call_center': callCenter,
      'fax': fax,
    };
  }
}
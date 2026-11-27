import '../core/constants/app_constants.dart';

class FlashInfoModel {
  final int id;
  final bool statut;
  final DateTime? dateIns;
  final DateTime? dateModif;
  final String libelle;

  const FlashInfoModel({
    required this.id,
    required this.statut,
    this.dateIns,
    this.dateModif,
    required this.libelle,
  });

  bool get isActif => statut && libelle.trim().isNotEmpty;

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString().trim());
  }

  static bool _parseStatut(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value == 1;
    final normalized = value.toString().trim().toLowerCase();
    return normalized == AppConstants.statusActive ||
        normalized == 'true' ||
        normalized == '1';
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

  factory FlashInfoModel.fromJson(Map<String, dynamic> json) {
    return FlashInfoModel(
      id: _parseInt(json['id']) ?? 0,
      statut: _parseStatut(json['statut']),
      dateIns: _parseDate(json['date_ins']),
      dateModif: _parseDate(json['date_modif']),
      libelle: _parseNullableString(json['libelle']) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'statut': statut ? 1 : 0,
      'date_ins': dateIns?.toIso8601String(),
      'date_modif': dateModif?.toIso8601String(),
      'libelle': libelle,
    };
  }
}
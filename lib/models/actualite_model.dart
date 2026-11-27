class ActualiteModel {
  final int id;
  final int? idCom;
  final DateTime? dateFinInscr;
  final String etat;
  final String urgent;
  final String? typeLien;
  final String? lien;
  final String? lienInscrire;
  final String? lienSeConnecter;
  final String? typeImage;
  final String? imageSmall;
  final String? imageWide;
  final String titre;
  final String resume;
  final String contenu;
  final DateTime? dateIns;
  final String? userIns;
  final DateTime? dateUpd;
  final String? userUpd;

  const ActualiteModel({
    required this.id,
    this.idCom,
    this.dateFinInscr,
    required this.etat,
    required this.urgent,
    this.typeLien,
    this.lien,
    this.lienInscrire,
    this.lienSeConnecter,
    this.typeImage,
    this.imageSmall,
    this.imageWide,
    required this.titre,
    required this.resume,
    required this.contenu,
    this.dateIns,
    this.userIns,
    this.dateUpd,
    this.userUpd,
  });

  bool get isActif => etat == '1';
  bool get isUrgent => urgent == '1';

  /// Retourne l'image principale disponible (priorité à image_wide, puis image_small)
  String? get mainImage {
    final wide = imageWide?.trim();
    if (wide != null && wide.isNotEmpty) return wide;

    final small = imageSmall?.trim();
    if (small != null && small.isNotEmpty) return small;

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

  factory ActualiteModel.fromJson(Map<String, dynamic> json) {
    return ActualiteModel(
      id: _parseInt(json['id']) ?? 0,
      idCom: _parseInt(json['id_com']),
      dateFinInscr: _parseDate(json['date_fin_inscr']),
      etat: _parseNullableString(json['etat']) ?? '0',
      urgent: _parseNullableString(json['urgent']) ?? '0',
      typeLien: _parseNullableString(json['type_lien']),
      lien: _parseNullableString(json['lien']),
      lienInscrire: _parseNullableString(json['lien_inscrire']),
      lienSeConnecter: _parseNullableString(json['lien_se_connecter']),
      typeImage: _parseNullableString(json['type_image']),
      imageSmall: _parseNullableString(json['image_small']),
      imageWide: _parseNullableString(json['image_wide']),
      titre: _parseNullableString(json['titre']) ?? 'Actualité sans titre',
      resume: _parseNullableString(json['resume']) ?? '',
      contenu: _parseNullableString(json['contenu']) ??
          _parseNullableString(json['resume']) ??
          '',
      dateIns: _parseDate(json['date_ins']),
      userIns: _parseNullableString(json['user_ins']),
      dateUpd: _parseDate(json['date_upd']),
      userUpd: _parseNullableString(json['user_upd']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_com': idCom,
      'date_fin_inscr': dateFinInscr?.toIso8601String(),
      'etat': etat,
      'urgent': urgent,
      'type_lien': typeLien,
      'lien': lien,
      'lien_inscrire': lienInscrire,
      'lien_se_connecter': lienSeConnecter,
      'type_image': typeImage,
      'image_small': imageSmall,
      'image_wide': imageWide,
      'titre': titre,
      'resume': resume,
      'contenu': contenu,
      'date_ins': dateIns?.toIso8601String(),
      'user_ins': userIns,
      'date_upd': dateUpd?.toIso8601String(),
      'user_upd': userUpd,
    };
  }
}
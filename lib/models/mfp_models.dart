class ActualiteModel {
  final int id;
  final String titre;
  final String resume;
  final String contenu;
  final bool urgent;
  final String? imageWide;
  final String? imageSmall;
  final String? lien;
  final String? dateFinInscr;
  final String? dateIns;

  ActualiteModel({
    required this.id,
    required this.titre,
    required this.resume,
    required this.contenu,
    required this.urgent,
    this.imageWide,
    this.imageSmall,
    this.lien,
    this.dateFinInscr,
    this.dateIns,
  });

  factory ActualiteModel.fromJson(Map<String, dynamic> json) {
    return ActualiteModel(
      id: int.tryParse('${json['id']}') ?? 0,
      titre: '${json['titre'] ?? ''}',
      resume: '${json['resume'] ?? ''}',
      contenu: '${json['contenu'] ?? json['resume'] ?? ''}',
      urgent: '${json['urgent']}' == '1',
      imageWide: json['image_wide']?.toString(),
      imageSmall: json['image_small']?.toString(),
      lien: json['lien']?.toString(),
      dateFinInscr: json['date_fin_inscr']?.toString(),
      dateIns: json['date_ins']?.toString(),
    );
  }
}


class ConcoursModel {
  final int id;
  final String libConcours;
  final String description;
  final String url;
  final bool actif;
  final DateTime? dateIns;

  ConcoursModel({
    required this.id,
    required this.libConcours,
    required this.description,
    required this.url,
    required this.actif,
    this.dateIns,
  });

  // Compatibilité avec ConcoursScreen
  bool get isActif => actif;

  String get targetUrl => url;

  String get displayTitle {
    if (libConcours.trim().isNotEmpty) {
      return libConcours.trim();
    }
    return description.trim();
  }

  bool get hasValidTarget {
    final uri = Uri.tryParse(url.trim());

    return uri != null &&
        uri.hasScheme &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  factory ConcoursModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['dateins'] ?? json['date_ins'];

    return ConcoursModel(
      id: int.tryParse('${json['id']}') ?? 0,
      libConcours: '${json['libconcours'] ?? ''}',
      description: '${json['description'] ?? ''}',
      url: '${json['url'] ?? json['lien'] ?? ''}',
      actif: '${json['statut']}' == '1',
      dateIns: rawDate == null
          ? null
          : DateTime.tryParse(rawDate.toString()),
    );
  }
}


class CommuniqueModel {
  final int id;
  final String titre;
  final String resume;
  final String contenu;
  final String? url;
  final String? image;
  final String? dateIns;

  CommuniqueModel({
    required this.id,
    required this.titre,
    required this.resume,
    required this.contenu,
    this.url,
    this.image,
    this.dateIns,
  });

  factory CommuniqueModel.fromJson(Map<String, dynamic> json) {
    return CommuniqueModel(
      id: int.tryParse('${json['id']}') ?? 0,
      titre: '${json['titre'] ?? ''}',
      resume: '${json['resume'] ?? ''}',
      contenu: '${json['contenu'] ?? json['resume'] ?? ''}',
      url: json['url']?.toString(),
      image: json['image']?.toString(),
      dateIns: (json['dateins'] ?? json['date_ins'])?.toString(),
    );
  }
}


class DocumentationModel {
  final int id;
  final String categorie;
  final String titre;
  final String document;
  final String? resume;
  final DateTime? dateIns;

  DocumentationModel({
    required this.id,
    required this.categorie,
    required this.titre,
    required this.document,
    this.resume,
    this.dateIns,
  });

  String get categorieLibelle => categorie;

  String get displayTitle => titre;

  bool get isExternalUrl {
    final uri = Uri.tryParse(document.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https');
  }

  factory DocumentationModel.fromJson(
      Map<String, dynamic> json) {
    final rawDate = json['date_ins'] ?? json['dateins'];

    return DocumentationModel(
      id: int.tryParse('${json['id']}') ?? 0,
      categorie:
          '${json['lib_categorie'] ?? 'Documentation générale'}',
      titre:
          '${json['titre'] ?? json['document'] ?? 'Document officiel'}',
      document: '${json['document'] ?? ''}',
      resume: json['resume']?.toString(),
      dateIns: rawDate == null
          ? null
          : DateTime.tryParse(rawDate.toString()),
    );
  }
}

class AnnuaireModel {
  final String email;
  final String support;
  final String standard;
  final String callCenter;
  final String fax;

  AnnuaireModel({
    required this.email,
    required this.support,
    required this.standard,
    required this.callCenter,
    required this.fax,
  });

  factory AnnuaireModel.fromJson(Map<String, dynamic> json) {
    return AnnuaireModel(
      email: '${json['e_mail'] ?? 'info@fonctionpublique.gouv.ci'}',
      support: '${json['support'] ?? 'info@fonctionpublique.gouv.ci'}',
      standard: '${json['standard'] ?? '(+225) 0747506307'}',
      callCenter: '${json['call_center'] ?? '(+225) 0747506307'}',
      fax: '${json['fax'] ?? '(+225) 0747506307'}',
    );
  }
}
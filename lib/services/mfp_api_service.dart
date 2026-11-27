import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_endpoints.dart';
import '../models/mfp_models.dart';

class MfpApiService {
  Future<List<String>> fetchFlashInfos() async {
    try {
      final res = await http.get(Uri.parse(ApiEndpoints.flashInfoUrl)).timeout(
            const Duration(seconds: 6),
          );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data
            .where((e) => '${e['statut']}' == '1' && '${e['libelle']}'.trim().isNotEmpty)
            .map((e) => '${e['libelle']}'.trim())
            .toList();
      }
    } catch (_) {}
    return [
      'Bienvenue sur l’espace mobile du Ministère d’État, Ministère de la Fonction Publique et de la Modernisation de l’Administration.',
    ];
  }

  Future<List<ActualiteModel>> fetchActualites() async {
    try {
      final res = await http.get(Uri.parse(ApiEndpoints.actualitesUrl)).timeout(
            const Duration(seconds: 6),
          );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data
            .where((e) => '${e['etat']}' == '1')
            .map((e) => ActualiteModel.fromJson(e))
            .toList();
      }
    } catch (_) {}
    // Données initiales issues de la table `actualite` de mfp_site_bd
    return [
      ActualiteModel(
        id: 1,
        titre: 'Fraude au concours Administratifs au titre de l\'année 2023',
        resume: 'Fraude au concours Administratifs au titre de l\'année 2023',
        contenu: 'Fraude au concours Administratifs au titre de l\'année 2023',
        urgent: true,
        imageSmall: 'IMG37.jpg',
        imageWide: 'phot12.jpg',
        dateFinInscr: '2024-05-22 15:53:11',
        dateIns: '2024-05-22 15:53:11',
      ),
    ];
  }

  Future<List<ConcoursModel>> fetchConcours() async {
    try {
      final res = await http.get(Uri.parse(ApiEndpoints.concoursUrl)).timeout(
            const Duration(seconds: 6),
          );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => ConcoursModel.fromJson(e)).toList();
      }
    } catch (_) {}
    // Données issues de la table `inf_concours_passe` de mfp_site_bd
    return [
      ConcoursModel(
        id: 4,
        libConcours: 'CLIQUER ICI POUR VOIR LES DIFFERENTS CONCOURS ADMINISTRATIFS 2024',
        description: 'CLIQUER ICI POUR VOIR LES DIFFERENTS CONCOURS ADMINISTRATIFS 2024',
        url: 'https://gdec-sonec.org/concours-2024/details-concours/MFP',
        actif: true,
      ),
      ConcoursModel(
        id: 5,
        libConcours: 'Processus d\'organisation des concours administratifs, au titre de l\'année 2024.',
        description:
            'Les personnes désireuses de postuler en qualité d\'acteur dans le processus d\'organisation des concours administratifs, au titre de l\'année 2024, sont invitées à s\'inscrire ici.',
        url: 'https://gdec-sonec.org/enrolement-acteurs-2024',
        actif: true,
      ),
    ];
  }

  Future<List<CommuniqueModel>> fetchCommuniques() async {
    try {
      final res = await http.get(Uri.parse(ApiEndpoints.communiquesUrl)).timeout(
            const Duration(seconds: 6),
          );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data
            .where((e) => '${e['etat']}' == '1')
            .map((e) => CommuniqueModel.fromJson(e))
            .toList();
      }
    } catch (_) {}
    return [
      CommuniqueModel(
        id: 1,
        titre: 'Communiqué officiel de la Fonction Publique',
        resume: 'Consultez les notes et communiqués publiés par le ministère.',
        contenu: 'Retrouvez l’ensemble des informations officielles sur le portail www.fonctionpublique.gouv.ci.',
        image: 'cb497d951cba.jpg',
        dateIns: '2023-11-27 18:42:42',
      ),
    ];
  }

  Future<List<DocumentationModel>> fetchDocumentation() async {
    try {
      final res = await http.get(Uri.parse(ApiEndpoints.documentationUrl)).timeout(
            const Duration(seconds: 6),
          );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => DocumentationModel.fromJson(e)).toList();
      }
    } catch (_) {}
    return [
      DocumentationModel(
        id: 1,
        categorie: 'MINISTERE DE FP',
        titre: 'Statut général de la fonction publique',
        document: 'Statut général de la fonction publique',
        resume: 'Texte de référence encadrant les agents de l’État.',
      ),
    ];
  }

  Future<AnnuaireModel> fetchAnnuaire() async {
    try {
      final res = await http.get(Uri.parse(ApiEndpoints.annuaireUrl)).timeout(
            const Duration(seconds: 6),
          );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        if (data.isNotEmpty) return AnnuaireModel.fromJson(data.first);
      }
    } catch (_) {}
    return AnnuaireModel(
      email: 'info@fonctionpublique.gouv.ci',
      support: 'info@fonctionpublique.gouv.ci',
      standard: '(+225) 0747506307',
      callCenter: '(+225) 0747506307',
      fax: '(+225) 0747506307',
    );
  }
}
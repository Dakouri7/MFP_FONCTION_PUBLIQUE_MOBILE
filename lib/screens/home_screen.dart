
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants/api_endpoints.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../models/mfp_models.dart';
import '../services/mfp_api_service.dart';
import '../widgets/quick_action_grid.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const HomeScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MfpApiService _apiService = MfpApiService();

  late Future<Map<String, dynamic>> _homeFuture;

  @override
  void initState() {
    super.initState();
    _homeFuture = _loadHomeData();
  }

  // Chargement des données
  Future<Map<String, dynamic>> _loadHomeData() async {
    final results = await Future.wait<Object>([
      _apiService.fetchFlashInfos(),
      _apiService.fetchActualites(),
      _apiService.fetchCommuniques(),
    ]);

    return {
      'flash': results[0] as List<String>,
      'actus': results[1] as List<ActualiteModel>,
      'communiques': results[2] as List<CommuniqueModel>,
    };
  }

  // Actualisation des données
  Future<void> _refresh() async {
    if (!mounted) return;

    final future = _loadHomeData();

    setState(() {
      _homeFuture = future;
    });

    try {
      await future;
    } catch (_) {
      if (mounted) {
        _showMessage(
          'Impossible d’actualiser les informations.',
        );
      }
    }
  }

  // Affichage d'un message
  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // Ouverture sécurisée des liens
  Future<void> _openExternalUrl(String? value) async {
    if (value == null || value.trim().isEmpty) {
      _showMessage('Aucun lien disponible.');
      return;
    }

    final uri = Uri.tryParse(value.trim());

    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty) {
      _showMessage('Ce lien est invalide.');
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        _showMessage('Impossible d’ouvrir ce lien.');
      }
    } catch (_) {
      _showMessage(
        'Une erreur est survenue lors de l’ouverture.',
      );
    }
  }

  // Ouverture du portail officiel
  Future<void> _openPortal() async {
    await _openExternalUrl(ApiEndpoints.baseUrl);
  }

  // Affichage des détails d'une actualité
  void _showActualiteDetails(ActualiteModel actu) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          builder: (context, scrollController) {
            final date = actu.dateIns ?? '';
            final lien = actu.lien ?? '';

            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                Text(
                  actu.titre,
                  style: Theme.of(context).textTheme.titleLarge,
                ),

                const SizedBox(height: 12),

                Text(
                  actu.contenu.isNotEmpty
                      ? actu.contenu
                      : actu.resume,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppTheme.textDark,
                    height: 1.5,
                  ),
                ),

                if (date.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Publié le $date',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],

                if (lien.trim().isNotEmpty) ...[
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                      ),
                      onPressed: () {
                        _openExternalUrl(lien);
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: const Text(
                        'Consulter la ressource liée',
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        );
      },
    );
  }

  // Construction du bandeau Flash Infos
  Widget _buildFlashInfoBanner(List<String> flashInfos) {
    if (flashInfos.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.accentOrange.withOpacity(0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.accentOrange.withOpacity(0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.campaign_outlined,
                color: AppTheme.accentOrange,
              ),
              const SizedBox(width: 8),
              const Text(
                'FLASH INFOS',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentOrange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...flashInfos.map(
            (info) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '• ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      info,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Construction d'une carte d'actualité
  Widget _buildActualiteCard(ActualiteModel actu) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          _showActualiteDetails(actu);
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (actu.urgent)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'URGENT',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              Text(
                actu.titre,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),

              const SizedBox(height: 7),

              Text(
                actu.resume,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: AppTheme.textMuted,
                ),
              ),

              const SizedBox(height: 10),

              const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Lire la suite',
                    style: TextStyle(
                      color: AppTheme.primaryGreen,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 5),
                  Icon(
                    Icons.arrow_forward,
                    size: 15,
                    color: AppTheme.primaryGreen,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Accès rapides
    final quickActions = [
      QuickActionItem(
        label: 'Concours',
        subtitle: 'Avis & inscriptions',
        icon: Icons.campaign_outlined,
        color: AppTheme.primaryGreen,
        onTap: () => widget.onNavigateTab?.call(1),
      ),
      QuickActionItem(
        label: 'Documentation',
        subtitle: 'Statuts & textes',
        icon: Icons.description_outlined,
        color: AppTheme.accentOrange,
        onTap: () => widget.onNavigateTab?.call(2),
      ),
      QuickActionItem(
        label: 'Annuaire',
        subtitle: 'Standard & support',
        icon: Icons.contact_phone_outlined,
        color: const Color(0xFF0284C7),
        onTap: () => widget.onNavigateTab?.call(3),
      ),
      QuickActionItem(
        label: 'Portail Web',
        subtitle: 'fonctionpublique.gouv.ci',
        icon: Icons.language,
        color: const Color(0xFF15803D),
        onTap: _openPortal,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppConstants.appName,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              AppConstants.countryName,
              style: TextStyle(
                fontSize: 11,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Portail officiel',
            icon: const Icon(Icons.language),
            onPressed: _openPortal,
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<Map<String, dynamic>>(
          future: _homeFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                    ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 100),
                  const Icon(
                    Icons.wifi_off_rounded,
                    size: 48,
                    color: AppTheme.textMuted,
                  ),
                  const SizedBox(height: 12),
                  const Center(
                    child: Text(
                      'Impossible de charger les informations.',
                      style: TextStyle(
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: FilledButton.icon(
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Réessayer'),
                    ),
                  ),
                ],
              );
            }

            final data =
                snapshot.data ?? <String, dynamic>{};

            final flashInfos =
                data['flash'] as List<String>? ?? <String>[];

            final actualites =
                data['actus'] as List<ActualiteModel>? ??
                    <ActualiteModel>[];

            final communiques =
                data['communiques'] as List<CommuniqueModel>? ??
                    <CommuniqueModel>[];

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(
                AppConstants.defaultPadding,
              ),
              children: [
                // EN-TÊTE DE BIENVENUE
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppTheme.primaryGreen,
                        Color(0xFF005C36),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(
                      AppConstants.defaultBorderRadius,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accentOrange,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'MINISTÈRE DE LA FONCTION PUBLIQUE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        'Bienvenue sur l’espace usagers',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      const Text(
                        'Suivez les actualités, concours, communiqués et textes officiels en un clin d’œil.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                // FLASH INFOS
                if (flashInfos.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _buildFlashInfoBanner(flashInfos),
                ],

                // ACCÈS RAPIDES
                const SizedBox(height: 20),

                Text(
                  'Accès rapides',
                  style: Theme.of(context).textTheme.titleLarge,
                ),

                const SizedBox(height: 10),

                QuickActionGrid(
                  items: quickActions,
                ),

                // ACTUALITÉS
                const SizedBox(height: 22),

                Text(
                  'Actualités',
                  style: Theme.of(context).textTheme.titleLarge,
                ),

                const SizedBox(height: 10),

                if (actualites.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Aucune actualité publiée pour le moment.',
                      ),
                    ),
                  )
                else
                  ...actualites.map(
                    (actu) => _buildActualiteCard(actu),
                  ),

                // COMMUNIQUÉS
                if (communiques.isNotEmpty) ...[
                  const SizedBox(height: 10),

                  Text(
                    'Communiqués officiels',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),

                  const SizedBox(height: 10),

                  ...communiques.map(
                    (com) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              AppTheme.primaryGreen.withOpacity(0.12),
                          child: const Icon(
                            Icons.article_outlined,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                        title: Text(
                          com.titre,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          com.resume,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

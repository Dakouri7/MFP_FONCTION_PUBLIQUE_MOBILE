
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../models/mfp_models.dart';
import '../services/mfp_api_service.dart';

enum _ConcoursFilter { all, active, archived }

class ConcoursScreen extends StatefulWidget {
  const ConcoursScreen({super.key});

  @override
  State<ConcoursScreen> createState() => _ConcoursScreenState();
}

class _ConcoursScreenState extends State<ConcoursScreen> {
  final MfpApiService _apiService = MfpApiService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<ConcoursModel>> _concoursFuture;

  _ConcoursFilter _selectedFilter = _ConcoursFilter.all;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();

    _concoursFuture = _apiService.fetchConcours();

    _searchController.addListener(() {
      if (!mounted) return;

      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Actualiser les concours
  Future<void> _refresh() async {
    if (!mounted) return;

    final future = _apiService.fetchConcours();

    setState(() {
      _concoursFuture = future;
    });

    try {
      await future;
    } catch (_) {
      if (mounted) {
        _showMessage('Impossible d’actualiser les concours.');
      }
    }
  }

  // Ouvrir un lien
  Future<void> _openTarget(String url) async {
    final uri = Uri.tryParse(url.trim());

    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      _showMessage('Lien indisponible pour cet élément.');
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        _showMessage('Impossible d’ouvrir le lien.');
      }
    } catch (_) {
      _showMessage(
        'Une erreur est survenue lors de l’ouverture du lien.',
      );
    }
  }

  // Afficher un message
  void _showMessage(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // Appliquer les filtres et la recherche
  List<ConcoursModel> _applyFilters(List<ConcoursModel> items) {
    return items.where((item) {
      final matchesFilter = switch (_selectedFilter) {
        _ConcoursFilter.all => true,
        _ConcoursFilter.active => item.isActif,
        _ConcoursFilter.archived => !item.isActif,
      };

      if (!matchesFilter) return false;

      if (_searchQuery.isEmpty) return true;

      final haystack =
          '${item.displayTitle} ${item.libConcours} ${item.description}'
              .toLowerCase();

      return haystack.contains(_searchQuery);
    }).toList();
  }

  // Formater une date
  String _formatDate(DateTime? date) {
    if (date == null) return '';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    return '$day/$month/$year';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Concours & Communiqués'),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
        ],
      ),

      body: Column(
        children: [
          // Zone de recherche et filtres
          Container(
            color: AppTheme.cardWhite,
            padding: const EdgeInsets.fromLTRB(
              AppConstants.defaultPadding,
              12,
              AppConstants.defaultPadding,
              12,
            ),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText:
                        'Rechercher un concours ou communiqué...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppTheme.surfaceBg,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChipItem(
                        label: 'Tous',
                        selected:
                            _selectedFilter == _ConcoursFilter.all,
                        onTap: () {
                          setState(() {
                            _selectedFilter = _ConcoursFilter.all;
                          });
                        },
                      ),

                      const SizedBox(width: 8),

                      _FilterChipItem(
                        label: 'En cours / Actifs',
                        selected:
                            _selectedFilter == _ConcoursFilter.active,
                        onTap: () {
                          setState(() {
                            _selectedFilter = _ConcoursFilter.active;
                          });
                        },
                      ),

                      const SizedBox(width: 8),

                      _FilterChipItem(
                        label: 'Informations / Archives',
                        selected:
                            _selectedFilter == _ConcoursFilter.archived,
                        onTap: () {
                          setState(() {
                            _selectedFilter =
                                _ConcoursFilter.archived;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Liste des concours
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: FutureBuilder<List<ConcoursModel>>(
                future: _concoursFuture,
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
                      physics:
                          const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 80),
                        const Icon(
                          Icons.wifi_off_rounded,
                          size: 48,
                          color: AppTheme.textMuted,
                        ),
                        const SizedBox(height: 12),
                        const Center(
                          child: Text(
                            'Impossible de charger les concours.',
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

                  final filtered = _applyFilters(
                    snapshot.data ?? <ConcoursModel>[],
                  );

                  if (filtered.isEmpty) {
                    return ListView(
                      physics:
                          const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 80),
                        Icon(
                          Icons.search_off,
                          size: 48,
                          color: AppTheme.textMuted,
                        ),
                        SizedBox(height: 12),
                        Center(
                          child: Text(
                            'Aucun concours ou communiqué trouvé.',
                            style: TextStyle(
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(
                      AppConstants.defaultPadding,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final item = filtered[index];

                      final isPdf =
                          item.targetUrl.toLowerCase().endsWith('.pdf');

                      final dateLabel = _formatDate(item.dateIns);

                      return Card(
                        margin:
                            const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: item.isActif
                                          ? AppTheme.primaryGreen
                                              .withValues(alpha: 0.12)
                                          : AppTheme.accentOrange
                                              .withValues(alpha: 0.14),
                                      borderRadius:
                                          BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      item.isActif
                                          ? 'ACTIF'
                                          : 'COMMUNIQUÉ / INFO',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: item.isActif
                                            ? AppTheme.primaryGreen
                                            : AppTheme.accentOrange,
                                      ),
                                    ),
                                  ),

                                  const Spacer(),

                                  if (dateLabel.isNotEmpty)
                                    Text(
                                      dateLabel,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              Text(
                                item.displayTitle,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium,
                              ),

                              if (item.description.isNotEmpty &&
                                  item.description !=
                                      item.displayTitle) ...[
                                const SizedBox(height: 6),
                                Text(
                                  item.description,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium,
                                ),
                              ],

                              if (item.hasValidTarget) ...[
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: isPdf
                                          ? AppTheme.accentOrange
                                          : AppTheme.primaryGreen,
                                      padding:
                                          const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      shape:
                                          RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () {
                                      _openTarget(item.targetUrl);
                                    },
                                    icon: Icon(
                                      isPdf
                                          ? Icons.picture_as_pdf_outlined
                                          : Icons.open_in_new,
                                      size: 18,
                                    ),
                                    label: Text(
                                      isPdf
                                          ? 'Consulter le communiqué PDF'
                                          : 'Accéder au portail / Inscription',
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Filtre réutilisable
class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor:
          AppTheme.primaryGreen.withValues(alpha: 0.16),
      labelStyle: TextStyle(
        color: selected
            ? AppTheme.primaryGreen
            : AppTheme.textMuted,
        fontWeight:
            selected ? FontWeight.w600 : FontWeight.w500,
      ),
      side: BorderSide(
        color: selected
            ? AppTheme.primaryGreen
            : Colors.black12,
      ),
    );
  }
}

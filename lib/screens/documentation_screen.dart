import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/constants/api_endpoints.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../models/mfp_models.dart';
import '../services/mfp_api_service.dart';

class DocumentationScreen extends StatefulWidget {
  const DocumentationScreen({super.key});

  @override
  State<DocumentationScreen> createState() => _DocumentationScreenState();
}

class _DocumentationScreenState extends State<DocumentationScreen> {
  final MfpApiService _apiService = MfpApiService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<DocumentationModel>> _docsFuture;
  String _selectedCategory = 'Toutes';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _docsFuture = _apiService.fetchDocumentation();
    _searchController.addListener(() {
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

  Future<void> _refresh() async {
    setState(() {
      _docsFuture = _apiService.fetchDocumentation();
    });
    await _docsFuture;
  }

  List<String> _extractCategories(List<DocumentationModel> docs) {
    final set = <String>{'Toutes'};
    for (final doc in docs) {
      final cat = doc.categorieLibelle.trim();
      if (cat.isNotEmpty) {
        set.add(cat);
      }
    }
    return set.toList();
  }

  List<DocumentationModel> _applyFilters(List<DocumentationModel> docs) {
    return docs.where((doc) {
      final matchesCategory =
          _selectedCategory == 'Toutes' || doc.categorieLibelle == _selectedCategory;
      if (!matchesCategory) return false;

      if (_searchQuery.isEmpty) return true;
      final haystack =
          '${doc.displayTitle} ${doc.categorieLibelle} ${doc.document} ${doc.resume ?? ''}'
              .toLowerCase();
      return haystack.contains(_searchQuery);
    }).toList();
  }

  Future<void> _openDocument(DocumentationModel doc) async {
    final raw = doc.document.trim();
    if (raw.isEmpty) {
      _showMessage('Aucun fichier ou lien associé à ce document.');
      return;
    }

    final resolved = doc.isExternalUrl
        ? raw
        : ApiEndpoints.resolveMediaUrl(
            raw,
            folder: AppConstants.documentationMediaFolder,
          );

    final uri = Uri.tryParse(resolved);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      _showMessage('Document : ${doc.displayTitle}');
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = dt.year.toString();
    return '$d/$m/$y';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Documentation Officielle'),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<DocumentationModel>>(
          future: _docsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final allDocs = snapshot.data ?? const [];
            final categories = _extractCategories(allDocs);
            final activeCategory =
                categories.contains(_selectedCategory) ? _selectedCategory : 'Toutes';
            final filteredDocs = _applyFilters(allDocs);

            return Column(
              children: [
                // Recherche et catégories (`categorie_document`)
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
                          hintText: 'Rechercher un texte, statut ou ministère...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () => _searchController.clear(),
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
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: categories.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final cat = categories[index];
                            final selected = cat == activeCategory;
                            return ChoiceChip(
                              label: Text(cat),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = cat),
                              selectedColor:
                                  AppTheme.primaryGreen.withValues(alpha: 0.16),
                              labelStyle: TextStyle(
                                fontSize: 12,
                                color: selected
                                    ? AppTheme.primaryGreen
                                    : AppTheme.textMuted,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                              side: BorderSide(
                                color: selected
                                    ? AppTheme.primaryGreen
                                    : Colors.black12,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Résultats
                Expanded(
                  child: filteredDocs.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 80),
                            Icon(
                              Icons.folder_open_outlined,
                              size: 48,
                              color: AppTheme.textMuted,
                            ),
                            SizedBox(height: 12),
                            Center(
                              child: Text(
                                'Aucun document trouvé pour ce filtre.',
                                style: TextStyle(color: AppTheme.textMuted),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding:
                              const EdgeInsets.all(AppConstants.defaultPadding),
                          itemCount: filteredDocs.length,
                          itemBuilder: (context, index) {
                            final doc = filteredDocs[index];
                            final dateLabel = _formatDate(doc.dateIns);

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(
                                  AppConstants.defaultBorderRadius,
                                ),
                                onTap: () => _openDocument(doc),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 46,
                                        height: 46,
                                        decoration: BoxDecoration(
                                          color: AppTheme.accentOrange
                                              .withValues(alpha: 0.14),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Icon(
                                          Icons.description_outlined,
                                          color: AppTheme.accentOrange,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppTheme.primaryGreen
                                                    .withValues(alpha: 0.12),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                doc.categorieLibelle,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppTheme.primaryGreen,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              doc.displayTitle,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium,
                                            ),
                                            if (doc.resume != null &&
                                                doc.resume!.isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                doc.resume!,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium,
                                              ),
                                            ],
                                            if (dateLabel.isNotEmpty) ...[
                                              const SizedBox(height: 8),
                                              Text(
                                                'Publié le $dateLabel',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppTheme.textMuted,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.chevron_right,
                                        color: AppTheme.textMuted,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
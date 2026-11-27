
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants/api_endpoints.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../models/annuaire_model.dart';
import '../services/mfp_api_service.dart';

class AnnuaireScreen extends StatefulWidget {
  const AnnuaireScreen({super.key});

  @override
  State<AnnuaireScreen> createState() => _AnnuaireScreenState();
}

class _AnnuaireScreenState extends State<AnnuaireScreen> {
  final MfpApiService _apiService = MfpApiService();

  // Future assoupli pour accepter le type de retour du service.
  late Future<dynamic> _annuaireFuture;

  @override
  void initState() {
    super.initState();
    _annuaireFuture = _apiService.fetchAnnuaire();
  }

  // Actualisation des données
  Future<void> _refresh() async {
    final future = _apiService.fetchAnnuaire();

    if (!mounted) return;

    setState(() {
      _annuaireFuture = future;
    });

    try {
      await future;
    } catch (_) {
      // L'erreur sera affichée par le FutureBuilder.
    }
  }

  // Appeler un numéro
  Future<void> _launchPhone(String rawPhone) async {
    final cleaned = rawPhone.replaceAll(RegExp(r'[^0-9+]'), '');

    if (cleaned.isEmpty) {
      _showMessage('Aucun numéro de téléphone disponible.');
      return;
    }

    final uri = Uri(scheme: 'tel', path: cleaned);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        _showMessage('Impossible d’ouvrir l’application téléphone.');
      }
    } catch (_) {
      _showMessage('Erreur lors de l’ouverture du téléphone.');
    }
  }

  // Envoyer un courriel
  Future<void> _launchEmail(String email) async {
    final trimmed = email.trim();

    if (trimmed.isEmpty) {
      _showMessage('Aucune adresse e-mail disponible.');
      return;
    }

    final uri = Uri(scheme: 'mailto', path: trimmed);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        _showMessage('Impossible d’ouvrir l’application de messagerie.');
      }
    } catch (_) {
      _showMessage('Erreur lors de l’ouverture du courriel.');
    }
  }

  // Ouvrir le portail officiel
  Future<void> _launchPortal() async {
    final uri = Uri.parse(ApiEndpoints.baseUrl);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        _showMessage('Impossible d’ouvrir le portail officiel.');
      }
    } catch (_) {
      _showMessage('Erreur lors de l’ouverture du portail.');
    }
  }

  // Copier une information
  Future<void> _copyToClipboard(String label, String value) async {
    final text = value.trim();

    if (text.isEmpty) {
      _showMessage('Aucune information à copier.');
      return;
    }

    await Clipboard.setData(ClipboardData(text: text));

    if (!mounted) return;

    _showMessage('$label copié : $text');
  }

  // Afficher un message
  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  // Données par défaut
  AnnuaireModel _defaultAnnuaire() {
    return const AnnuaireModel(
      id: 1,
      etat: AppConstants.statusActive,
      email: AppConstants.defaultEmail,
      support: AppConstants.defaultSupportEmail,
      standard: AppConstants.defaultStandardPhone,
      callCenter: AppConstants.defaultCallCenterPhone,
      fax: AppConstants.defaultFax,
    );
  }

  // Affichage en cas d'erreur réseau
  Widget _buildErrorView() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      children: [
        const SizedBox(height: 100),
        Icon(
          Icons.wifi_off_rounded,
          size: 56,
          color: AppTheme.textMuted.withValues(alpha: 0.7),
        ),
        const SizedBox(height: 16),
        const Text(
          'Impossible de charger l’annuaire',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Vérifiez votre connexion Internet, puis réessayez.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.textMuted,
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: FilledButton.icon(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Annuaire & Contacts'),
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
        child: FutureBuilder<dynamic>(
          future: _annuaireFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(
                    height: 300,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                ],
              );
            }

            if (snapshot.hasError && !snapshot.hasData) {
              return _buildErrorView();
            }

            // Vérification du type de données reçu.
            final AnnuaireModel annuaire =
                snapshot.data is AnnuaireModel
                    ? snapshot.data as AnnuaireModel
                    : _defaultAnnuaire();

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(
                AppConstants.defaultPadding,
              ),
              children: [
                // Carte institutionnelle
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
                      const Text(
                        AppConstants.countryName,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        annuaire.titre ??
                            AppConstants.institutionFullName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        ),
                      ),
                      if (annuaire.resume != null &&
                          annuaire.resume!.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          annuaire.resume!,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(
                            color: Colors.white54,
                          ),
                        ),
                        onPressed: _launchPortal,
                        icon: const Icon(
                          Icons.language,
                          size: 18,
                        ),
                        label: const Text(
                          'www.fonctionpublique.gouv.ci',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                Text(
                  'Canaux officiels de contact',
                  style: Theme.of(context).textTheme.titleLarge,
                ),

                const SizedBox(height: 10),

                Card(
                  child: Column(
                    children: [
                      _ContactTile(
                        icon: Icons.support_agent,
                        iconColor: AppTheme.accentOrange,
                        label: 'Centre d’appel / Assistance',
                        value: annuaire.callCenter,
                        onTap: () =>
                            _launchPhone(annuaire.callCenter),
                        onCopy: () => _copyToClipboard(
                          'Centre d’appel',
                          annuaire.callCenter,
                        ),
                      ),

                      const Divider(height: 1, indent: 56),

                      _ContactTile(
                        icon: Icons.phone_in_talk,
                        iconColor: AppTheme.primaryGreen,
                        label: 'Standard',
                        value: annuaire.standard,
                        onTap: () =>
                            _launchPhone(annuaire.standard),
                        onCopy: () => _copyToClipboard(
                          'Standard',
                          annuaire.standard,
                        ),
                      ),

                      const Divider(height: 1, indent: 56),

                      _ContactTile(
                        icon: Icons.email_outlined,
                        iconColor: AppTheme.primaryGreen,
                        label: 'Courriel officiel',
                        value: annuaire.email,
                        onTap: () =>
                            _launchEmail(annuaire.email),
                        onCopy: () => _copyToClipboard(
                          'Courriel officiel',
                          annuaire.email,
                        ),
                      ),

                      const Divider(height: 1, indent: 56),

                      _ContactTile(
                        icon: Icons.headset_mic_outlined,
                        iconColor: AppTheme.primaryGreen,
                        label: 'Support usagers',
                        value: annuaire.support,
                        onTap: () =>
                            _launchEmail(annuaire.support),
                        onCopy: () => _copyToClipboard(
                          'Support usagers',
                          annuaire.support,
                        ),
                      ),

                      const Divider(height: 1, indent: 56),

                      _ContactTile(
                        icon: Icons.print_outlined,
                        iconColor: AppTheme.textMuted,
                        label: 'Fax',
                        value: annuaire.fax,
                        onCopy: () => _copyToClipboard(
                          'Fax',
                          annuaire.fax,
                        ),
                      ),
                    ],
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

// Tuile de contact réutilisable
class _ContactTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final VoidCallback onCopy;

  const _ContactTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.onTap,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: iconColor.withValues(alpha: 0.12),
        child: Icon(
          icon,
          color: iconColor,
        ),
      ),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          color: AppTheme.textMuted,
        ),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppTheme.textDark,
        ),
      ),
      trailing: IconButton(
        tooltip: 'Copier',
        icon: const Icon(
          Icons.copy_outlined,
          size: 20,
        ),
        onPressed: onCopy,
      ),
      onTap: onTap,
    );
  }
}

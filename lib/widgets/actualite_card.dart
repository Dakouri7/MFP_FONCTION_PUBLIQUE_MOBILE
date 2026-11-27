import 'package:flutter/material.dart';
import '../core/constants/api_endpoints.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../models/actualite_model.dart';

class ActualiteCard extends StatelessWidget {
  final ActualiteModel actualite;
  final VoidCallback? onTap;

  const ActualiteCard({
    super.key,
    required this.actualite,
    this.onTap,
  });

  String _formatDate(DateTime? dt) {
    if (dt == null) return '';
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final year = dt.year.toString();
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month/$year à $hour:$minute';
  }

  String? _resolveImageUrl() {
    final mediaName = actualite.mainImage;
    if (mediaName == null || mediaName.isEmpty) return null;
    return ApiEndpoints.resolveMediaUrl(
      mediaName,
      folder: AppConstants.actualiteMediaFolder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _resolveImageUrl();
    final publishedAt = _formatDate(actualite.dateIns);
    final deadlineAt = _formatDate(actualite.dateFinInscr);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageUrl != null)
              SizedBox(
                height: 170,
                width: double.infinity,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _FallbackBanner(
                    isUrgent: actualite.isUrgent,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (actualite.isUrgent)
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.accentOrange.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.priority_high,
                                size: 14,
                                color: AppTheme.accentOrange,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'URGENT / À LA UNE',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.accentOrange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGreen.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'ACTUALITÉ MFP',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    actualite.titre,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (actualite.resume.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      actualite.resume,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                  if (publishedAt.isNotEmpty || deadlineAt.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        if (publishedAt.isNotEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 13,
                                color: AppTheme.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                publishedAt,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        if (deadlineAt.isNotEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.event_busy_outlined,
                                size: 13,
                                color: AppTheme.accentOrange,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Fin : $deadlineAt',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.accentOrange,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FallbackBanner extends StatelessWidget {
  final bool isUrgent;

  const _FallbackBanner({required this.isUrgent});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.primaryGreen.withValues(alpha: 0.08),
      alignment: Alignment.center,
      child: Icon(
        isUrgent ? Icons.campaign_outlined : Icons.newspaper_outlined,
        size: 40,
        color: isUrgent ? AppTheme.accentOrange : AppTheme.primaryGreen,
      ),
    );
  }
}
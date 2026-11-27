import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../models/flash_info_model.dart';

class FlashInfoBanner extends StatefulWidget {
  final List<FlashInfoModel> flashInfos;
  final VoidCallback? onTap;

  const FlashInfoBanner({
    super.key,
    required this.flashInfos,
    this.onTap,
  });

  @override
  State<FlashInfoBanner> createState() => _FlashInfoBannerState();
}

class _FlashInfoBannerState extends State<FlashInfoBanner> {
  int _currentIndex = 0;

  List<FlashInfoModel> get _activeItems =>
      widget.flashInfos.where((item) => item.isActif).toList();

  @override
  void didUpdateWidget(covariant FlashInfoBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    final activeCount = _activeItems.length;
    if (activeCount == 0) {
      _currentIndex = 0;
    } else if (_currentIndex >= activeCount) {
      _currentIndex = 0;
    }
  }

  void _nextItem() {
    final activeCount = _activeItems.length;
    if (activeCount <= 1) return;
    setState(() {
      _currentIndex = (_currentIndex + 1) % activeCount;
    });
  }

  void _previousItem() {
    final activeCount = _activeItems.length;
    if (activeCount <= 1) return;
    setState(() {
      _currentIndex = (_currentIndex - 1 + activeCount) % activeCount;
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = _activeItems;
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final current = items[_currentIndex];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.accentOrange.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        border: Border.all(
          color: AppTheme.accentOrange.withValues(alpha: 0.35),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
          onTap: widget.onTap ?? (items.length > 1 ? _nextItem : null),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppTheme.accentOrange,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'FLASH INFO',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                              color: AppTheme.accentOrange,
                            ),
                          ),
                          if (items.length > 1) ...[
                            const SizedBox(width: 8),
                            Text(
                              '${_currentIndex + 1}/${items.length}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        current.libelle,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                if (items.length > 1) ...[
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Flash info précédent',
                    icon: const Icon(Icons.chevron_left, size: 20),
                    color: AppTheme.textDark,
                    onPressed: _previousItem,
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Flash info suivant',
                    icon: const Icon(Icons.chevron_right, size: 20),
                    color: AppTheme.textDark,
                    onPressed: _nextItem,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
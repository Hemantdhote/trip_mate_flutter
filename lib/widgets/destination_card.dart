import 'package:flutter/material.dart';

import '../models/destination_model.dart';
import '../theme/app_colors.dart';
import 'scenic_banner.dart';

class DestinationCard extends StatelessWidget {
  final DestinationModel destination;
  final bool isSaved;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;
  final bool showRating;

  const DestinationCard({
    super.key,
    required this.destination,
    required this.isSaved,
    required this.onTap,
    required this.onToggleSave,
    this.showRating = true,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ScenicBanner(
                imageUrl: destination.imageUrl,
                themeStyle: destination.themeStyle,
                width: 92,
                height: 100,
                borderRadius: 14,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      showRating
                          ? '${destination.country} · ${destination.category}'
                          : destination.country,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (showRating) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 12,
                              color: AppColors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${destination.rating.toStringAsFixed(1)} · Popular',
                              style: textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: onToggleSave,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSaved ? Icons.favorite : Icons.favorite_border,
                            size: 16,
                            color: isSaved
                                ? AppColors.error
                                : AppColors.primaryAction,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isSaved ? 'Saved' : 'Save',
                            style: textTheme.bodySmall?.copyWith(
                              color: isSaved
                                  ? AppColors.error
                                  : AppColors.primaryAction,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../models/trip_model.dart';
import '../theme/app_colors.dart';
import '../utils/date_helper.dart';
import 'scenic_banner.dart';

class TripCard extends StatelessWidget {
  final TripModel trip;
  final VoidCallback onTap;

  const TripCard({
    super.key,
    required this.trip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ScenicBanner(
                imageUrl: trip.imageUrl,
                themeStyle: trip.themeStyle,
                width: 96,
                height: 108,
                borderRadius: 14,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateHelper.formatDateRange(trip.startDate, trip.endDate),
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.people_outline_rounded,
                          size: 16,
                          color: AppColors.primaryAction,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${trip.travellers} ${trip.travellers == 1 ? 'traveller' : 'travellers'}',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.primaryAction,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'View details →',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.primaryAction,
                        fontWeight: FontWeight.w600,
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

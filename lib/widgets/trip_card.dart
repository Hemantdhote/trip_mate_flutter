import 'package:flutter/material.dart';

import '../models/trip_model.dart';
import '../theme/app_colors.dart';
import '../utils/date_helper.dart';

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
    String travellerText =
        trip.travellers == 1 ? '1 traveller' : '${trip.travellers} travellers';

    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 96,
                height: 108,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.softSurface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: trip.imageUrl.isNotEmpty
                    ? Image.network(
                        trip.imageUrl,
                        width: 96,
                        height: 108,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.luggage_rounded,
                            size: 38,
                            color: AppColors.primaryAction,
                          );
                        },
                      )
                    : const Icon(
                        Icons.luggage_rounded,
                        size: 38,
                        color: AppColors.primaryAction,
                      ),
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
                          travellerText,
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

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class WineRatingsSummary extends StatelessWidget {
  final Map<String, dynamic> wineData;

  const WineRatingsSummary({
    super.key,
    required this.wineData,
  });

  @override
  Widget build(BuildContext context) {
    final communityRating =
        (wineData['communityRating'] as num?)?.toDouble() ?? 0.0;
    final professionalRating =
        (wineData['professionalRating'] as num?)?.toDouble() ?? 0.0;
    final totalReviews = wineData['totalReviews'] as int? ?? 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Calificaciones',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: _buildRatingCard(
                  'Comunidad',
                  communityRating,
                  totalReviews,
                  AppTheme.lightTheme.colorScheme.primary,
                  true,
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: _buildRatingCard(
                  'Expertos',
                  professionalRating,
                  null,
                  AppTheme.lightTheme.colorScheme.secondary,
                  false,
                ),
              ),
            ],
          ),
          if (totalReviews > 0) ...[
            SizedBox(height: 2.h),
            _buildRatingBreakdown(),
          ],
        ],
      ),
    );
  }

  Widget _buildRatingCard(String title, double rating, int? reviewCount,
      Color color, bool showStars) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface
                  .withValues(alpha: 0.7),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 1.h),
          Row(
            children: [
              Text(
                rating.toStringAsFixed(1),
                style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              if (showStars) ...[
                SizedBox(width: 2.w),
                Expanded(
                  child: Row(
                    children: List.generate(5, (index) {
                      return CustomIconWidget(
                        iconName:
                            index < rating.floor() ? 'star' : 'star_border',
                        color: const Color(0xFFFFD700),
                        size: 16,
                      );
                    }),
                  ),
                ),
              ],
            ],
          ),
          if (reviewCount != null) ...[
            SizedBox(height: 0.5.h),
            Text(
              '$reviewCount reseñas',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.6),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRatingBreakdown() {
    final ratings = wineData['ratingBreakdown'] as Map<String, dynamic>? ?? {};
    final totalReviews = wineData['totalReviews'] as int? ?? 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Distribución de calificaciones',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 1.h),
        ...List.generate(5, (index) {
          final starCount = 5 - index;
          final count = ratings['$starCount'] as int? ?? 0;
          final percentage = totalReviews > 0 ? (count / totalReviews) : 0.0;

          return Padding(
            padding: EdgeInsets.symmetric(vertical: 0.5.h),
            child: Row(
              children: [
                Text(
                  '$starCount',
                  style: AppTheme.lightTheme.textTheme.bodySmall,
                ),
                SizedBox(width: 1.w),
                CustomIconWidget(
                  iconName: 'star',
                  color: const Color(0xFFFFD700),
                  size: 12,
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: percentage,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 2.w),
                Text(
                  '$count',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

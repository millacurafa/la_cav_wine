import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class FilterBottomSheet extends StatefulWidget {
  final Map<String, dynamic> currentFilters;
  final ValueChanged<Map<String, dynamic>>? onFiltersChanged;

  const FilterBottomSheet({
    super.key,
    required this.currentFilters,
    this.onFiltersChanged,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late Map<String, dynamic> _filters;

  final List<String> _wineTypes = [
    'All Types',
    'Red Wine',
    'White Wine',
    'Rosé Wine',
    'Sparkling Wine',
    'Dessert Wine',
  ];

  final List<String> _regions = [
    'All Regions',
    'Maipo Valley',
    'Colchagua Valley',
    'Casablanca Valley',
    'Aconcagua Valley',
    'Curicó Valley',
    'Maule Valley',
    'Bio Bio Valley',
  ];

  @override
  void initState() {
    super.initState();
    _filters = Map<String, dynamic>.from(widget.currentFilters);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10.w,
              height: 0.5.h,
              margin: EdgeInsets.only(top: 2.h, bottom: 2.h),
              decoration: BoxDecoration(
                color: theme.colorScheme.outline.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filter Wines',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton(
                    onPressed: _clearAllFilters,
                    child: Text(
                      'Clear All',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 2.h),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWineTypeFilter(context),
                    SizedBox(height: 3.h),
                    _buildRegionFilter(context),
                    SizedBox(height: 3.h),
                    _buildPriceRangeFilter(context),
                    SizedBox(height: 3.h),
                    _buildDrinkingWindowFilter(context),
                    SizedBox(height: 3.h),
                    _buildRatingFilter(context),
                    SizedBox(height: 4.h),
                  ],
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                border: Border(
                  top: BorderSide(
                    color: theme.colorScheme.outline.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 2.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _applyFilters,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 2.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Apply Filters',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWineTypeFilter(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Wine Type',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: _wineTypes.map((type) {
            final isSelected = _filters['wineType'] == type;
            return FilterChip(
              label: Text(type),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _filters['wineType'] = selected ? type : 'All Types';
                });
              },
              backgroundColor: theme.colorScheme.surface,
              selectedColor: theme.colorScheme.primary.withValues(alpha: 0.2),
              checkmarkColor: theme.colorScheme.primary,
              labelStyle: TextStyle(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRegionFilter(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Region',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: _regions.map((region) {
            final isSelected = _filters['region'] == region;
            return FilterChip(
              label: Text(region),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _filters['region'] = selected ? region : 'All Regions';
                });
              },
              backgroundColor: theme.colorScheme.surface,
              selectedColor: theme.colorScheme.secondary.withValues(alpha: 0.2),
              checkmarkColor: theme.colorScheme.secondary,
              labelStyle: TextStyle(
                color: isSelected
                    ? theme.colorScheme.secondary
                    : theme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPriceRangeFilter(BuildContext context) {
    final theme = Theme.of(context);
    final RangeValues currentRange =
        _filters['priceRange'] ?? const RangeValues(0, 500000);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Price Range (CLP)',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        RangeSlider(
          values: currentRange,
          min: 0,
          max: 500000,
          divisions: 50,
          labels: RangeLabels(
            '\$ ${(currentRange.start / 1000).round()}K',
            '\$ ${(currentRange.end / 1000).round()}K',
          ),
          onChanged: (RangeValues values) {
            setState(() {
              _filters['priceRange'] = values;
            });
          },
          activeColor: theme.colorScheme.primary,
          inactiveColor: theme.colorScheme.outline.withValues(alpha: 0.3),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '\$ ${(currentRange.start / 1000).round()}K',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            Text(
              '\$ ${(currentRange.end / 1000).round()}K',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDrinkingWindowFilter(BuildContext context) {
    final theme = Theme.of(context);
    final List<String> drinkingWindows = [
      'All',
      'Ready Now',
      'Ready in 1-2 years',
      'Ready in 3-5 years',
      'Ready in 5+ years',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Drinking Window',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: drinkingWindows.map((window) {
            final isSelected = _filters['drinkingWindow'] == window;
            return FilterChip(
              label: Text(window),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _filters['drinkingWindow'] = selected ? window : 'All';
                });
              },
              backgroundColor: theme.colorScheme.surface,
              selectedColor: theme.colorScheme.tertiary.withValues(alpha: 0.2),
              checkmarkColor: theme.colorScheme.tertiary,
              labelStyle: TextStyle(
                color: isSelected
                    ? theme.colorScheme.tertiary
                    : theme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRatingFilter(BuildContext context) {
    final theme = Theme.of(context);
    final double currentRating = _filters['minRating']?.toDouble() ?? 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Minimum Rating',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: currentRating,
                min: 0,
                max: 5,
                divisions: 10,
                label: currentRating == 0
                    ? 'Any'
                    : currentRating.toStringAsFixed(1),
                onChanged: (double value) {
                  setState(() {
                    _filters['minRating'] = value;
                  });
                },
                activeColor: Colors.amber,
                inactiveColor: theme.colorScheme.outline.withValues(alpha: 0.3),
              ),
            ),
            SizedBox(width: 3.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: 'star',
                    color: Colors.amber,
                    size: 4.w,
                  ),
                  SizedBox(width: 1.w),
                  Text(
                    currentRating == 0
                        ? 'Any'
                        : currentRating.toStringAsFixed(1),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.amber.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _clearAllFilters() {
    setState(() {
      _filters = {
        'wineType': 'All Types',
        'region': 'All Regions',
        'priceRange': const RangeValues(0, 500000),
        'drinkingWindow': 'All',
        'minRating': 0.0,
      };
    });
  }

  void _applyFilters() {
    widget.onFiltersChanged?.call(_filters);
    Navigator.pop(context);
  }
}

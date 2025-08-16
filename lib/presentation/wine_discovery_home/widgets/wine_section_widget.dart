import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import './wine_card_widget.dart';

class WineSectionWidget extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Map<String, dynamic>> wines;
  final VoidCallback? onSeeAll;
  final Function(Map<String, dynamic>)? onWineTap;
  final Function(Map<String, dynamic>)? onWineLongPress;

  const WineSectionWidget({
    super.key,
    required this.title,
    this.subtitle,
    required this.wines,
    this.onSeeAll,
    this.onWineTap,
    this.onWineLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(theme),
        SizedBox(height: 2.h),
        _buildWineList(),
      ],
    );
  }

  Widget _buildSectionHeader(ThemeData theme) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (subtitle != null) ...[
                  SizedBox(height: 0.5.h),
                  Text(
                    subtitle!,
                    style: GoogleFonts.inter(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              child: Text(
                'Ver todo',
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWineList() {
    if (wines.isEmpty) {
      return Container(
        height: 25.h,
        margin: EdgeInsets.symmetric(horizontal: 4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomIconWidget(
                iconName: 'wine_bar_outlined',
                color: AppTheme.lightTheme
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.4),
                size: 48,
              ),
              SizedBox(height: 2.h),
              Text(
                'No hay vinos disponibles',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.lightTheme
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 32.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        itemCount: wines.length,
        itemBuilder: (context, index) {
          final wine = wines[index];
          return WineCardWidget(
            wine: wine,
            onTap: () => onWineTap?.call(wine),
            onLongPress: () => onWineLongPress?.call(wine),
            isHorizontal: true,
          );
        },
      ),
    );
  }
}
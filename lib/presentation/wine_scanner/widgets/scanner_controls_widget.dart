import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ScannerControlsWidget extends StatelessWidget {
  final VoidCallback onCapture;
  final VoidCallback onGallery;
  final VoidCallback onToggleFlash;
  final VoidCallback onToggleMode;
  final bool isFlashOn;
  final bool isBarcodeMode;
  final bool isCapturing;
  final List<String> recentScans;

  const ScannerControlsWidget({
    super.key,
    required this.onCapture,
    required this.onGallery,
    required this.onToggleFlash,
    required this.onToggleMode,
    required this.isFlashOn,
    required this.isBarcodeMode,
    required this.isCapturing,
    required this.recentScans,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 25.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.8),
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Mode toggle
            _buildModeToggle(context),

            Spacer(),

            // Recent scans thumbnails
            if (recentScans.isNotEmpty) _buildRecentScans(context),

            SizedBox(height: 2.h),

            // Main controls
            _buildMainControls(context),

            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildModeToggle(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(0.5.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              if (isBarcodeMode) {
                HapticFeedback.lightImpact();
                onToggleMode();
              }
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: !isBarcodeMode
                    ? AppTheme.lightTheme.primaryColor
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: 'wine_bar',
                    color: !isBarcodeMode ? Colors.white : Colors.white70,
                    size: 16,
                  ),
                  SizedBox(width: 1.w),
                  Text(
                    'Etiqueta',
                    style: textTheme.bodySmall?.copyWith(
                      color: !isBarcodeMode ? Colors.white : Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              if (!isBarcodeMode) {
                HapticFeedback.lightImpact();
                onToggleMode();
              }
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: isBarcodeMode
                    ? AppTheme.lightTheme.primaryColor
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: 'qr_code_scanner',
                    color: isBarcodeMode ? Colors.white : Colors.white70,
                    size: 16,
                  ),
                  SizedBox(width: 1.w),
                  Text(
                    'Código',
                    style: textTheme.bodySmall?.copyWith(
                      color: isBarcodeMode ? Colors.white : Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentScans(BuildContext context) {
    return SizedBox(
      height: 8.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        itemCount: recentScans.length > 5 ? 5 : recentScans.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              // Navigate to wine details with recent scan
              Navigator.pushNamed(context, '/wine-details');
            },
            child: Container(
              width: 12.w,
              height: 8.h,
              margin: EdgeInsets.only(right: 2.w),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: CustomImageWidget(
                  imageUrl: recentScans[index],
                  width: 12.w,
                  height: 8.h,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMainControls(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Gallery button
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            onGallery();
          },
          child: Container(
            width: 12.w,
            height: 12.w,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: CustomIconWidget(
              iconName: 'photo_library',
              color: Colors.white,
              size: 24,
            ),
          ),
        ),

        // Capture button
        GestureDetector(
          onTap: isCapturing
              ? null
              : () {
                  HapticFeedback.heavyImpact();
                  onCapture();
                },
          child: AnimatedContainer(
            duration: Duration(milliseconds: 150),
            width: 20.w,
            height: 20.w,
            decoration: BoxDecoration(
              color: isCapturing
                  ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.8)
                  : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTheme.lightTheme.primaryColor,
                width: 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: isCapturing
                ? Center(
                    child: SizedBox(
                      width: 6.w,
                      height: 6.w,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                  )
                : CustomIconWidget(
                    iconName: isBarcodeMode ? 'qr_code_scanner' : 'camera_alt',
                    color: AppTheme.lightTheme.primaryColor,
                    size: 32,
                  ),
          ),
        ),

        // Flash button
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            onToggleFlash();
          },
          child: Container(
            width: 12.w,
            height: 12.w,
            decoration: BoxDecoration(
              color: isFlashOn
                  ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.8)
                  : Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: isFlashOn
                    ? AppTheme.lightTheme.primaryColor
                    : Colors.white.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: CustomIconWidget(
              iconName: isFlashOn ? 'flash_on' : 'flash_off',
              color: isFlashOn ? Colors.white : Colors.white,
              size: 24,
            ),
          ),
        ),
      ],
    );
  }
}

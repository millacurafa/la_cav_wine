import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class CameraOverlayWidget extends StatelessWidget {
  final bool isScanning;
  final String scanningTip;
  final double confidence;

  const CameraOverlayWidget({
    super.key,
    required this.isScanning,
    required this.scanningTip,
    required this.confidence,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Corner brackets overlay
        _buildCornerBrackets(context),

        // Center alignment indicator
        _buildCenterIndicator(context),

        // Scanning tips
        _buildScanningTips(context),

        // Confidence indicator
        if (confidence > 0) _buildConfidenceIndicator(context),
      ],
    );
  }

  Widget _buildCornerBrackets(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bracketColor = isScanning
        ? AppTheme.lightTheme.primaryColor
        : colorScheme.onSurface.withValues(alpha: 0.7);

    return Center(
      child: SizedBox(
        width: 80.w,
        height: 50.h,
        child: Stack(
          children: [
            // Top-left corner
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: bracketColor, width: 3),
                    left: BorderSide(color: bracketColor, width: 3),
                  ),
                ),
              ),
            ),
            // Top-right corner
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: bracketColor, width: 3),
                    right: BorderSide(color: bracketColor, width: 3),
                  ),
                ),
              ),
            ),
            // Bottom-left corner
            Positioned(
              bottom: 0,
              left: 0,
              child: Container(
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: bracketColor, width: 3),
                    left: BorderSide(color: bracketColor, width: 3),
                  ),
                ),
              ),
            ),
            // Bottom-right corner
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: bracketColor, width: 3),
                    right: BorderSide(color: bracketColor, width: 3),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterIndicator(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        width: 4.w,
        height: 4.w,
        decoration: BoxDecoration(
          color: isScanning
              ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.8)
              : colorScheme.onSurface.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  Widget _buildScanningTips(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Positioned(
      top: 15.h,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        margin: EdgeInsets.symmetric(horizontal: 8.w),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          scanningTip,
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildConfidenceIndicator(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Positioned(
      bottom: 25.h,
      left: 0,
      right: 0,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 8.w),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Reconociendo etiqueta... ${(confidence * 100).toInt()}%',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
            SizedBox(height: 1.h),
            Container(
              height: 0.5.h,
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: confidence,
                child: Container(
                  decoration: BoxDecoration(
                    color: confidence > 0.7
                        ? AppTheme.lightTheme.primaryColor
                        : Colors.orange,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

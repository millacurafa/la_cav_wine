import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ScannerHeaderWidget extends StatelessWidget {
  final VoidCallback onClose;
  final VoidCallback onToggleFlash;
  final bool isFlashOn;
  final bool showFlash;

  const ScannerHeaderWidget({
    super.key,
    required this.onClose,
    required this.onToggleFlash,
    required this.isFlashOn,
    required this.showFlash,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 12.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.8),
            Colors.transparent,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Close button
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  onClose();
                },
                child: Container(
                  width: 10.w,
                  height: 10.w,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                  child: CustomIconWidget(
                    iconName: 'close',
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),

              // Title
              Text(
                'Escanear Vino',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
              ),

              // Flash toggle (only show if supported)
              showFlash
                  ? GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        onToggleFlash();
                      },
                      child: Container(
                        width: 10.w,
                        height: 10.w,
                        decoration: BoxDecoration(
                          color: isFlashOn
                              ? AppTheme.lightTheme.primaryColor
                                  .withValues(alpha: 0.8)
                              : Colors.black.withValues(alpha: 0.4),
                          shape: BoxShape.circle,
                        ),
                        child: CustomIconWidget(
                          iconName: isFlashOn ? 'flash_on' : 'flash_off',
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    )
                  : SizedBox(width: 10.w), // Maintain spacing
            ],
          ),
        ),
      ),
    );
  }
}

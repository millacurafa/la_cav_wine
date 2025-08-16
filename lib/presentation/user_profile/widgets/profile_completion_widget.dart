import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class ProfileCompletionWidget extends StatelessWidget {
  final double completionPercentage;
  final List<String> missingItems;
  final VoidCallback? onCompleteTap;

  const ProfileCompletionWidget({
    super.key,
    required this.completionPercentage,
    required this.missingItems,
    this.onCompleteTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isComplete = completionPercentage >= 100;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isComplete
              ? [
                  theme.colorScheme.tertiary.withValues(alpha: 0.1),
                  theme.colorScheme.tertiary.withValues(alpha: 0.05),
                ]
              : [
                  theme.colorScheme.secondary.withValues(alpha: 0.1),
                  theme.colorScheme.secondary.withValues(alpha: 0.05),
                ],
        ),
        borderRadius: BorderRadius.circular(4.w),
        border: Border.all(
          color: isComplete
              ? theme.colorScheme.tertiary.withValues(alpha: 0.3)
              : theme.colorScheme.secondary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: isComplete ? 'check_circle' : 'account_circle',
                color: isComplete
                    ? theme.colorScheme.tertiary
                    : theme.colorScheme.secondary,
                size: 6.w,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isComplete ? 'Perfil Completo' : 'Completa tu Perfil',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      isComplete
                          ? 'Tu perfil está completo. ¡Disfruta de recomendaciones personalizadas!'
                          : 'Completa tu perfil para obtener mejores recomendaciones',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${completionPercentage.toInt()}%',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isComplete
                      ? theme.colorScheme.tertiary
                      : theme.colorScheme.secondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(1.w),
            child: LinearProgressIndicator(
              value: completionPercentage / 100,
              backgroundColor: theme.colorScheme.outline.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(
                isComplete
                    ? theme.colorScheme.tertiary
                    : theme.colorScheme.secondary,
              ),
              minHeight: 1.h,
            ),
          ),
          if (!isComplete && missingItems.isNotEmpty) ...[
            SizedBox(height: 2.h),
            Text(
              'Elementos faltantes:',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 1.h),
            Wrap(
              spacing: 2.w,
              runSpacing: 1.h,
              children: missingItems
                  .map((item) => Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 3.w, vertical: 0.5.h),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.secondary
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(2.w),
                          border: Border.all(
                            color: theme.colorScheme.secondary
                                .withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          item,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.secondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ))
                  .toList(),
            ),
            SizedBox(height: 2.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onCompleteTap,
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: theme.colorScheme.secondary),
                  foregroundColor: theme.colorScheme.secondary,
                  padding: EdgeInsets.symmetric(vertical: 1.5.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2.w),
                  ),
                ),
                child: Text(
                  'Completar Perfil',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

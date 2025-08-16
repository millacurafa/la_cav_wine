import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class PaymentMethodSection extends StatelessWidget {
  final List<Map<String, dynamic>> paymentMethods;
  final String selectedMethodId;
  final ValueChanged<String> onMethodSelected;
  final VoidCallback onAddCard;

  const PaymentMethodSection({
    super.key,
    required this.paymentMethods,
    required this.selectedMethodId,
    required this.onMethodSelected,
    required this.onAddCard,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Método de Pago',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                TextButton.icon(
                  onPressed: onAddCard,
                  icon: CustomIconWidget(
                    iconName: 'add',
                    color: theme.colorScheme.primary,
                    size: 18,
                  ),
                  label: Text(
                    'Agregar',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            ...paymentMethods
                .map((method) => _buildPaymentMethod(context, method))
                ,
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethod(
      BuildContext context, Map<String, dynamic> method) {
    final theme = Theme.of(context);
    final isSelected = method["id"] == selectedMethodId;

    return GestureDetector(
      onTap: () => onMethodSelected(method["id"] as String),
      child: Container(
        margin: EdgeInsets.only(bottom: 2.h),
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.1)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.outline.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Radio<String>(
              value: method["id"] as String,
              groupValue: selectedMethodId,
              onChanged: (value) => onMethodSelected(value!),
              activeColor: theme.colorScheme.primary,
            ),
            SizedBox(width: 2.w),
            _buildPaymentIcon(context, method["type"] as String),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method["name"] as String,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  if (method["description"] != null) ...[
                    SizedBox(height: 0.5.h),
                    Text(
                      method["description"] as String,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                  if (method["lastFour"] != null) ...[
                    SizedBox(height: 0.5.h),
                    Text(
                      '**** **** **** ${method["lastFour"]}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (method["isDefault"] == true)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Principal',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentIcon(BuildContext context, String type) {
    final theme = Theme.of(context);
    String iconName;
    Color iconColor = theme.colorScheme.onSurface.withValues(alpha: 0.7);

    switch (type) {
      case 'credit_card':
        iconName = 'credit_card';
        break;
      case 'bank_transfer':
        iconName = 'account_balance';
        break;
      case 'apple_pay':
        iconName = 'phone_iphone';
        break;
      case 'google_pay':
        iconName = 'phone_android';
        break;
      case 'webpay':
        iconName = 'payment';
        iconColor = theme.colorScheme.primary;
        break;
      default:
        iconName = 'payment';
    }

    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: CustomIconWidget(
        iconName: iconName,
        color: iconColor,
        size: 24,
      ),
    );
  }
}

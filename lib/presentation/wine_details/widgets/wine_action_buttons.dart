import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class WineActionButtons extends StatefulWidget {
  final Map<String, dynamic> wineData;
  final VoidCallback onAddToCart;
  final VoidCallback onAddToWishlist;
  final VoidCallback onAddToCellar;

  const WineActionButtons({
    super.key,
    required this.wineData,
    required this.onAddToCart,
    required this.onAddToWishlist,
    required this.onAddToCellar,
  });

  @override
  State<WineActionButtons> createState() => _WineActionButtonsState();
}

class _WineActionButtonsState extends State<WineActionButtons> {
  int _quantity = 1;
  bool _isInWishlist = false;
  bool _isInCellar = false;

  @override
  Widget build(BuildContext context) {
    final availability =
        widget.wineData['availability'] as String? ?? 'out_of_stock';
    final isAvailable =
        availability == 'in_stock' || availability == 'low_stock';

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Secondary action buttons
            Row(
              children: [
                Expanded(
                  child: _buildSecondaryButton(
                    icon: _isInWishlist ? 'favorite' : 'favorite_border',
                    label: _isInWishlist ? 'En Lista' : 'Lista de Deseos',
                    onPressed: () {
                      setState(() => _isInWishlist = !_isInWishlist);
                      widget.onAddToWishlist();
                    },
                    isActive: _isInWishlist,
                  ),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: _buildSecondaryButton(
                    icon: _isInCellar ? 'wine_bar' : 'wine_bar_outlined',
                    label: _isInCellar ? 'En Bodega' : 'Mi Bodega',
                    onPressed: () {
                      setState(() => _isInCellar = !_isInCellar);
                      widget.onAddToCellar();
                    },
                    isActive: _isInCellar,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            // Main action section
            Row(
              children: [
                // Quantity selector
                if (isAvailable) ...[
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.outline
                            .withValues(alpha: 0.3),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: _quantity > 1
                              ? () => setState(() => _quantity--)
                              : null,
                          child: Container(
                            padding: EdgeInsets.all(3.w),
                            child: CustomIconWidget(
                              iconName: 'remove',
                              color: _quantity > 1
                                  ? AppTheme.lightTheme.colorScheme.onSurface
                                  : AppTheme.lightTheme.colorScheme.onSurface
                                      .withValues(alpha: 0.3),
                              size: 20,
                            ),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 4.w, vertical: 3.w),
                          child: Text(
                            '$_quantity',
                            style: AppTheme.lightTheme.textTheme.bodyLarge
                                ?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.lightTheme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _quantity < 12
                              ? () => setState(() => _quantity++)
                              : null,
                          child: Container(
                            padding: EdgeInsets.all(3.w),
                            child: CustomIconWidget(
                              iconName: 'add',
                              color: _quantity < 12
                                  ? AppTheme.lightTheme.colorScheme.onSurface
                                  : AppTheme.lightTheme.colorScheme.onSurface
                                      .withValues(alpha: 0.3),
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 3.w),
                ],
                // Add to cart button
                Expanded(
                  child: _buildPrimaryButton(isAvailable),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryButton({
    required String icon,
    required String label,
    required VoidCallback onPressed,
    required bool isActive,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 3.w),
        decoration: BoxDecoration(
          color: isActive
              ? AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1)
              : AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: icon,
              color: isActive
                  ? AppTheme.lightTheme.colorScheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurface
                      .withValues(alpha: 0.7),
              size: 20,
            ),
            SizedBox(width: 2.w),
            Flexible(
              child: Text(
                label,
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isActive
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.lightTheme.colorScheme.onSurface
                          .withValues(alpha: 0.7),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrimaryButton(bool isAvailable) {
    final availability =
        widget.wineData['availability'] as String? ?? 'out_of_stock';

    if (!isAvailable) {
      return _buildWaitlistButton();
    }

    return GestureDetector(
      onTap: widget.onAddToCart,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 2.5.h),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.primary,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: AppTheme.lightTheme.colorScheme.primary
                  .withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'shopping_cart',
              color: AppTheme.lightTheme.colorScheme.onPrimary,
              size: 20,
            ),
            SizedBox(width: 2.w),
            Text(
              availability == 'low_stock'
                  ? 'Comprar Ahora'
                  : 'Agregar al Carrito',
              style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.lightTheme.colorScheme.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaitlistButton() {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Agregado a la lista de espera'),
            backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 2.5.h),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.secondary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'notifications',
              color: AppTheme.lightTheme.colorScheme.onSecondary,
              size: 20,
            ),
            SizedBox(width: 2.w),
            Text(
              'Lista de Espera',
              style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.lightTheme.colorScheme.onSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

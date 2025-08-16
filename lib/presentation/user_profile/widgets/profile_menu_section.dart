import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class ProfileMenuSection extends StatelessWidget {
  final VoidCallback? onPersonalInfoTap;
  final VoidCallback? onPasswordTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onWinePreferencesTap;
  final VoidCallback? onOrderHistoryTap;
  final VoidCallback? onLanguageTap;
  final VoidCallback? onCurrencyTap;
  final VoidCallback? onBiometricTap;
  final VoidCallback? onSupportTap;
  final VoidCallback? onSignOutTap;

  const ProfileMenuSection({
    super.key,
    this.onPersonalInfoTap,
    this.onPasswordTap,
    this.onNotificationsTap,
    this.onWinePreferencesTap,
    this.onOrderHistoryTap,
    this.onLanguageTap,
    this.onCurrencyTap,
    this.onBiometricTap,
    this.onSupportTap,
    this.onSignOutTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(context, 'Configuración de Cuenta'),
          SizedBox(height: 2.h),
          _buildMenuGroup(
            context,
            [
              _MenuItemData(
                icon: 'person',
                title: 'Información Personal',
                onTap: onPersonalInfoTap,
              ),
              _MenuItemData(
                icon: 'lock',
                title: 'Cambiar Contraseña',
                onTap: onPasswordTap,
              ),
              _MenuItemData(
                icon: 'notifications',
                title: 'Notificaciones',
                onTap: onNotificationsTap,
              ),
            ],
          ),
          SizedBox(height: 3.h),
          _buildSectionHeader(context, 'Preferencias de Vino'),
          SizedBox(height: 2.h),
          _buildMenuGroup(
            context,
            [
              _MenuItemData(
                icon: 'wine_bar',
                title: 'Tipos de Vino Favoritos',
                onTap: onWinePreferencesTap,
              ),
              _MenuItemData(
                icon: 'map',
                title: 'Regiones Preferidas',
                onTap: onWinePreferencesTap,
              ),
              _MenuItemData(
                icon: 'attach_money',
                title: 'Rango de Precios',
                onTap: onWinePreferencesTap,
              ),
            ],
          ),
          SizedBox(height: 3.h),
          _buildSectionHeader(context, 'Historial y Pedidos'),
          SizedBox(height: 2.h),
          _buildMenuGroup(
            context,
            [
              _MenuItemData(
                icon: 'history',
                title: 'Historial de Pedidos',
                onTap: onOrderHistoryTap,
              ),
              _MenuItemData(
                icon: 'favorite',
                title: 'Lista de Deseos',
                onTap: () =>
                    Navigator.pushNamed(context, '/virtual-wine-cellar'),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          _buildSectionHeader(context, 'Configuración de App'),
          SizedBox(height: 2.h),
          _buildMenuGroup(
            context,
            [
              _MenuItemData(
                icon: 'language',
                title: 'Idioma',
                subtitle: 'Español',
                onTap: onLanguageTap,
              ),
              _MenuItemData(
                icon: 'monetization_on',
                title: 'Moneda',
                subtitle: 'CLP (\$)',
                onTap: onCurrencyTap,
              ),
              _MenuItemData(
                icon: 'fingerprint',
                title: 'Autenticación Biométrica',
                onTap: onBiometricTap,
              ),
            ],
          ),
          SizedBox(height: 3.h),
          _buildSectionHeader(context, 'Soporte'),
          SizedBox(height: 2.h),
          _buildMenuGroup(
            context,
            [
              _MenuItemData(
                icon: 'help',
                title: 'Preguntas Frecuentes',
                onTap: onSupportTap,
              ),
              _MenuItemData(
                icon: 'contact_support',
                title: 'Contactar Soporte',
                onTap: onSupportTap,
              ),
              _MenuItemData(
                icon: 'info',
                title: 'Acerca de la App',
                subtitle: 'Versión 1.0.0',
                onTap: onSupportTap,
              ),
            ],
          ),
          SizedBox(height: 4.h),
          _buildSignOutButton(context),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);

    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.primary,
      ),
    );
  }

  Widget _buildMenuGroup(BuildContext context, List<_MenuItemData> items) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(3.w),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final isLast = index == items.length - 1;

          return Column(
            children: [
              _buildMenuItem(context, item),
              if (!isLast)
                Divider(
                  height: 1,
                  color: theme.colorScheme.outline.withValues(alpha: 0.1),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, _MenuItemData item) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Container(
        width: 10.w,
        height: 10.w,
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(2.w),
        ),
        child: CustomIconWidget(
          iconName: item.icon,
          color: theme.colorScheme.primary,
          size: 5.w,
        ),
      ),
      title: Text(
        item.title,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w500,
          color: theme.colorScheme.onSurface,
        ),
      ),
      subtitle: item.subtitle != null
          ? Text(
              item.subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            )
          : null,
      trailing: CustomIconWidget(
        iconName: 'chevron_right',
        color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
        size: 5.w,
      ),
      onTap: item.onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
    );
  }

  Widget _buildSignOutButton(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 2.w),
      child: ElevatedButton(
        onPressed: onSignOutTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.error,
          foregroundColor: theme.colorScheme.onError,
          padding: EdgeInsets.symmetric(vertical: 2.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(3.w),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'logout',
              color: theme.colorScheme.onError,
              size: 5.w,
            ),
            SizedBox(width: 2.w),
            Text(
              'Cerrar Sesión',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onError,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItemData {
  final String icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  const _MenuItemData({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });
}

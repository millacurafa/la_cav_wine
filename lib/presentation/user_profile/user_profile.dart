import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/profile_completion_widget.dart';
import './widgets/profile_menu_section.dart';
import './widgets/stats_cards_section.dart';
import './widgets/user_avatar_section.dart';

class UserProfile extends StatefulWidget {
  const UserProfile({super.key});

  @override
  State<UserProfile> createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> {
  int _currentBottomIndex = 4; // Profile tab index

  // Mock user data
  final Map<String, dynamic> _userData = {
    "id": 1,
    "name": "María González",
    "email": "maria.gonzalez@email.com",
    "level": "Sommelier Aficionado",
    "avatar":
        "https://images.unsplash.com/photo-1494790108755-2616b612b786?fm=jpg&q=60&w=400&ixlib=rb-4.0.3",
    "cellarCount": 24,
    "reviewsCount": 18,
    "winesTasted": 156,
    "profileCompletion": 75.0,
    "joinDate": "2023-03-15",
    "preferences": {
      "favoriteRegions": ["Valle del Maipo", "Casablanca", "Colchagua"],
      "favoriteTypes": ["Cabernet Sauvignon", "Chardonnay", "Carmenère"],
      "priceRange": {"min": 5000, "max": 50000},
      "notifications": {
        "recommendations": true,
        "orders": true,
        "community": false,
      }
    }
  };

  final List<String> _missingProfileItems = [
    "Foto de perfil",
    "Preferencias de región",
    "Rango de precios"
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: 'Mi Perfil',
        variant: CustomAppBarVariant.profile,
        onProfileTap: () => _showProfileOptions(context),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 2.h),
            UserAvatarSection(
              userName: _userData["name"] as String,
              userLevel: _userData["level"] as String,
              avatarUrl: _userData["avatar"] as String,
              onAvatarTap: () => _showAvatarOptions(context),
            ),
            SizedBox(height: 3.h),
            StatsCardsSection(
              cellarCount: _userData["cellarCount"] as int,
              reviewsCount: _userData["reviewsCount"] as int,
              winesTasted: _userData["winesTasted"] as int,
              onCellarTap: () =>
                  Navigator.pushNamed(context, '/virtual-wine-cellar'),
              onReviewsTap: () => _showReviewsHistory(context),
              onWinesTastedTap: () => _showWinesTastedHistory(context),
            ),
            SizedBox(height: 3.h),
            ProfileCompletionWidget(
              completionPercentage: _userData["profileCompletion"] as double,
              missingItems: _missingProfileItems,
              onCompleteTap: () => _showProfileCompletionDialog(context),
            ),
            SizedBox(height: 2.h),
            ProfileMenuSection(
              onPersonalInfoTap: () => _showPersonalInfoDialog(context),
              onPasswordTap: () => _showChangePasswordDialog(context),
              onNotificationsTap: () => _showNotificationSettings(context),
              onWinePreferencesTap: () => _showWinePreferences(context),
              onOrderHistoryTap: () =>
                  Navigator.pushNamed(context, '/wine-purchase-checkout'),
              onLanguageTap: () => _showLanguageDialog(context),
              onCurrencyTap: () => _showCurrencyDialog(context),
              onBiometricTap: () => _showBiometricDialog(context),
              onSupportTap: () => _showSupportDialog(context),
              onSignOutTap: () => _showSignOutDialog(context),
            ),
            SizedBox(height: 10.h), // Bottom padding for navigation
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomBar(
        currentIndex: _currentBottomIndex,
        onTap: (index) {
          setState(() {
            _currentBottomIndex = index;
          });
          _handleBottomNavigation(context, index);
        },
      ),
    );
  }

  void _handleBottomNavigation(BuildContext context, int index) {
    switch (index) {
      case 0:
        Navigator.pushNamed(context, '/wine-discovery-home');
        break;
      case 1:
        Navigator.pushNamed(context, '/virtual-wine-cellar');
        break;
      case 2:
        Navigator.pushNamed(context, '/wine-discovery-home');
        break;
      case 3:
        Navigator.pushNamed(context, '/wine-purchase-checkout');
        break;
      case 4:
        // Already on profile screen
        break;
    }
  }

  void _showAvatarOptions(BuildContext context) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(4.w)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: theme.colorScheme.outline.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(1.w),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Cambiar Foto de Perfil',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 3.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'camera_alt',
                color: theme.colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Tomar Foto'),
              onTap: () {
                Navigator.pop(context);
                _takePhoto();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'photo_library',
                color: theme.colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Elegir de Galería'),
              onTap: () {
                Navigator.pop(context);
                _selectFromGallery();
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _takePhoto() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Función de cámara disponible próximamente'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _selectFromGallery() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Función de galería disponible próximamente'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showProfileOptions(BuildContext context) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(4.w)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: theme.colorScheme.outline.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(1.w),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Opciones de Perfil',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 3.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'share',
                color: theme.colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Compartir Perfil'),
              onTap: () {
                Navigator.pop(context);
                _shareProfile();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'download',
                color: theme.colorScheme.primary,
                size: 6.w,
              ),
              title: const Text('Exportar Datos'),
              onTap: () {
                Navigator.pop(context);
                _exportData();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'delete_forever',
                color: theme.colorScheme.error,
                size: 6.w,
              ),
              title: Text(
                'Eliminar Cuenta',
                style: TextStyle(color: theme.colorScheme.error),
              ),
              onTap: () {
                Navigator.pop(context);
                _showDeleteAccountDialog(context);
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _shareProfile() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Compartiendo perfil...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _exportData() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Exportando datos del usuario...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(3.w),
        ),
        title: Text(
          'Eliminar Cuenta',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.error,
          ),
        ),
        content: Text(
          '¿Estás seguro de que deseas eliminar tu cuenta? Esta acción no se puede deshacer y perderás todos tus datos.',
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteAccount();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _deleteAccount() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Procesando eliminación de cuenta...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showReviewsHistory(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mostrando historial de reseñas...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showWinesTastedHistory(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mostrando historial de vinos catados...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showProfileCompletionDialog(BuildContext context) {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(3.w),
        ),
        title: Text(
          'Completar Perfil',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Para obtener mejores recomendaciones, completa los siguientes elementos:',
              style: theme.textTheme.bodyMedium,
            ),
            SizedBox(height: 2.h),
            ..._missingProfileItems.map((item) => Padding(
                  padding: EdgeInsets.symmetric(vertical: 0.5.h),
                  child: Row(
                    children: [
                      CustomIconWidget(
                        iconName: 'check_box_outline_blank',
                        color: theme.colorScheme.primary,
                        size: 4.w,
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: Text(
                          item,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Más Tarde'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _startProfileCompletion();
            },
            child: const Text('Completar Ahora'),
          ),
        ],
      ),
    );
  }

  void _startProfileCompletion() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Iniciando proceso de completar perfil...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showPersonalInfoDialog(BuildContext context) {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(3.w),
        ),
        title: Text(
          'Información Personal',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Nombre', _userData["name"] as String),
            _buildInfoRow('Email', _userData["email"] as String),
            _buildInfoRow('Miembro desde', '15 de Marzo, 2023'),
            _buildInfoRow('Nivel', _userData["level"] as String),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _editPersonalInfo();
            },
            child: const Text('Editar'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _editPersonalInfo() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Abriendo editor de información personal...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Abriendo cambio de contraseña...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showNotificationSettings(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Abriendo configuración de notificaciones...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showWinePreferences(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Abriendo preferencias de vino...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Configuración de idioma disponible próximamente'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showCurrencyDialog(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Configuración de moneda disponible próximamente'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showBiometricDialog(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Configuración biométrica disponible próximamente'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showSupportDialog(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Abriendo soporte al cliente...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showSignOutDialog(BuildContext context) {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(3.w),
        ),
        title: Text(
          'Cerrar Sesión',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          '¿Estás seguro de que deseas cerrar sesión?',
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _signOut();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
  }

  void _signOut() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login-screen',
      (route) => false,
    );
  }
}

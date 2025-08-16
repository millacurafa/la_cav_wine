import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../models/wine_model.dart';
import '../../services/auth_service.dart';
import '../../services/wine_service.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/hero_recommendations_widget.dart';
import './widgets/quick_actions_widget.dart';
import './widgets/search_bar_widget.dart';
import './widgets/wine_section_widget.dart';

class WineDiscoveryHome extends StatefulWidget {
  const WineDiscoveryHome({super.key});

  @override
  State<WineDiscoveryHome> createState() => _WineDiscoveryHomeState();
}

class _WineDiscoveryHomeState extends State<WineDiscoveryHome> {
  final ScrollController _scrollController = ScrollController();
  final WineService _wineService = WineService();
  final AuthService _authService = AuthService();

  bool _showFab = true;
  int _currentBottomIndex = 0;
  bool _isLoading = true;
  String? _error;

  // Wine data from Supabase
  List<WineModel> _heroRecommendations = [];
  List<WineModel> _trendingWines = [];
  List<WineModel> _chileanFavorites = [];
  List<WineModel> _foodPairings = [];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
    _loadWineData();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.offset > 100 && _showFab) {
      setState(() {
        _showFab = false;
      });
    } else if (_scrollController.offset <= 100 && !_showFab) {
      setState(() {
        _showFab = true;
      });
    }
  }

  Future<void> _loadWineData() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      // Load different wine collections in parallel
      final futures = await Future.wait([
        _authService.isAuthenticated
            ? _wineService.getRecommendedWines(_authService.currentUserId!,
                limit: 3)
            : _wineService.getTrendingWines(limit: 3),
        _wineService.getTrendingWines(limit: 6),
        _wineService.getChileanFavorites(limit: 4),
        _wineService.getWinesForPairing('Mariscos', limit: 4),
      ]);

      setState(() {
        _heroRecommendations = futures[0];
        _trendingWines = futures[1];
        _chileanFavorites = futures[2];
        _foodPairings = futures[3];
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: const CustomAppBar(
          title: 'La CAV Wine',
          variant: CustomAppBarVariant.primary,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
              SizedBox(height: 2.h),
              Text(
                'Cargando vinos...',
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: const CustomAppBar(
          title: 'La CAV Wine',
          variant: CustomAppBarVariant.primary,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: theme.colorScheme.error,
              ),
              SizedBox(height: 2.h),
              Text(
                'Error al cargar vinos',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.error,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                _error!,
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 3.h),
              ElevatedButton(
                onPressed: _loadWineData,
                child: Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: const CustomAppBar(
        title: 'La CAV Wine',
        variant: CustomAppBarVariant.primary,
      ),
      body: RefreshIndicator(
        onRefresh: _loadWineData,
        color: AppTheme.lightTheme.colorScheme.primary,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 2.h),
                  SearchBarWidget(
                    onTap: _handleSearchTap,
                    onMicTap: _handleVoiceSearch,
                    onFilterTap: _showFilterBottomSheet,
                  ),
                  SizedBox(height: 3.h),
                  if (_heroRecommendations.isNotEmpty)
                    HeroRecommendationsWidget(
                      recommendations: _heroRecommendations
                          .map((wine) => _wineToMap(wine))
                          .toList(),
                      onWineTap: (wineMap) =>
                          _handleWineTap(_mapToWine(wineMap)),
                      onWineLongPress: (wineMap) =>
                          _handleWineLongPress(_mapToWine(wineMap)),
                    ),
                  SizedBox(height: 4.h),
                  if (_trendingWines.isNotEmpty)
                    WineSectionWidget(
                      title: 'Vinos en Tendencia',
                      subtitle: 'Los más populares esta semana',
                      wines: _trendingWines
                          .map((wine) => _wineToMap(wine))
                          .toList(),
                      onWineTap: (wineMap) =>
                          _handleWineTap(_mapToWine(wineMap)),
                      onWineLongPress: (wineMap) =>
                          _handleWineLongPress(_mapToWine(wineMap)),
                      onSeeAll: () => _navigateToWineList('trending'),
                    ),
                  SizedBox(height: 4.h),
                  if (_chileanFavorites.isNotEmpty)
                    WineSectionWidget(
                      title: 'Favoritos Chilenos',
                      subtitle: 'Lo mejor de nuestros viñedos',
                      wines: _chileanFavorites
                          .map((wine) => _wineToMap(wine))
                          .toList(),
                      onWineTap: (wineMap) =>
                          _handleWineTap(_mapToWine(wineMap)),
                      onWineLongPress: (wineMap) =>
                          _handleWineLongPress(_mapToWine(wineMap)),
                      onSeeAll: () => _navigateToWineList('chilean'),
                    ),
                  SizedBox(height: 4.h),
                  if (_foodPairings.isNotEmpty)
                    WineSectionWidget(
                      title: 'Maridajes Perfectos',
                      subtitle: 'Vinos ideales para cada ocasión',
                      wines: _foodPairings
                          .map((wine) => _wineToMap(wine))
                          .toList(),
                      onWineTap: (wineMap) =>
                          _handleWineTap(_mapToWine(wineMap)),
                      onWineLongPress: (wineMap) =>
                          _handleWineLongPress(_mapToWine(wineMap)),
                      onSeeAll: () => _navigateToWineList('pairings'),
                    ),
                  SizedBox(height: 3.h),
                  QuickActionsWidget(
                    onWineLongPress: (wineMap) =>
                        _handleWineLongPress(_mapToWine(wineMap)),
                  ),
                  SizedBox(height: 10.h),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: AnimatedScale(
        scale: _showFab ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: FloatingActionButton.extended(
          onPressed: _handleScanWine,
          backgroundColor: AppTheme.lightTheme.colorScheme.primary,
          foregroundColor: Colors.white,
          elevation: 8.0,
          icon: CustomIconWidget(
            iconName: 'camera_alt',
            color: Colors.white,
            size: 24,
          ),
          label: Text(
            'Escanear',
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: CustomBottomBar(
        currentIndex: _currentBottomIndex,
        onTap: _handleBottomNavTap,
        variant: CustomBottomBarVariant.primary,
      ),
    );
  }

  // Helper methods to convert between WineModel and Map
  Map<String, dynamic> _wineToMap(WineModel wine) {
    return {
      'id': wine.id,
      'name': wine.name,
      'winery': wine.wineryName,
      'region': wine.region,
      'rating': wine.averageRating,
      'price': wine.formattedPrice,
      'image': wine.imageUrl ??
          'https://images.unsplash.com/photo-1506377247377-2a5b3b417ebb?w=800&h=600&fit=crop',
      'type': wine.typeDisplay,
      'year': wine.vintageYear,
      'pairing': wine.foodPairings.isNotEmpty ? wine.foodPairings.first : null,
    };
  }

  WineModel _mapToWine(Map<String, dynamic> wineMap) {
    // Find the actual wine model from our loaded data
    final wineId = wineMap['id'] as String?;

    final allWines = [
      ..._heroRecommendations,
      ..._trendingWines,
      ..._chileanFavorites,
      ..._foodPairings,
    ];

    return allWines.firstWhere(
      (wine) => wine.id == wineId,
      orElse: () => allWines.first,
    );
  }

  void _handleSearchTap() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildSearchBottomSheet(),
    );
  }

  void _handleVoiceSearch() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Búsqueda por voz activada. Di el nombre del vino que buscas.',
          style: GoogleFonts.inter(fontSize: 14.sp),
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildFilterBottomSheet(),
    );
  }

  void _handleWineTap(WineModel wine) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Abriendo detalles de ${wine.name}',
          style: GoogleFonts.inter(fontSize: 14.sp),
        ),
        duration: const Duration(seconds: 2),
      ),
    );

    // Save search history if user is authenticated
    if (_authService.isAuthenticated) {
      try {
        await _wineService.saveSearchHistory(
          _authService.currentUserId!,
          wine.name,
        );
      } catch (e) {
        // Silently fail for search history
      }
    }
  }

  void _handleWineLongPress(WineModel wine) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildWineActionsBottomSheet(wine),
    );
  }

  void _handleScanWine() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Abriendo cámara para escanear etiqueta de vino...',
          style: GoogleFonts.inter(fontSize: 14.sp),
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _navigateToWineList(String category) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Navegando a lista de vinos: $category',
          style: GoogleFonts.inter(fontSize: 14.sp),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleBottomNavTap(int index) {
    setState(() {
      _currentBottomIndex = index;
    });

    switch (index) {
      case 0:
        // Already on home
        break;
      case 1:
        Navigator.pushNamed(context, '/virtual-wine-cellar');
        break;
      case 2:
        _handleScanWine();
        break;
      case 3:
        Navigator.pushNamed(context, '/wine-purchase-checkout');
        break;
      case 4:
        Navigator.pushNamed(context, '/user-profile');
        break;
    }
  }

  Widget _buildSearchBottomSheet() {
    final theme = Theme.of(context);

    return Container(
      height: 70.h,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: EdgeInsets.symmetric(vertical: 2.h),
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: SearchBarWidget(
              hintText: 'Buscar vinos, bodegas, regiones...',
            ),
          ),
          SizedBox(height: 3.h),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Búsquedas Recientes',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  _buildSearchSuggestion('Carmenère'),
                  _buildSearchSuggestion('Valle del Maipo'),
                  _buildSearchSuggestion('Viña Santa Rita'),
                  SizedBox(height: 3.h),
                  Text(
                    'Categorías Populares',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  _buildCategoryChips(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSuggestion(String suggestion) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.only(bottom: 1.h),
      child: ListTile(
        leading: CustomIconWidget(
          iconName: 'history',
          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          size: 20,
        ),
        title: Text(
          suggestion,
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            color: theme.colorScheme.onSurface,
          ),
        ),
        trailing: CustomIconWidget(
          iconName: 'north_west',
          color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
          size: 16,
        ),
        onTap: () {
          Navigator.pop(context);
          _performSearch(suggestion);
        },
      ),
    );
  }

  Widget _buildCategoryChips() {
    final categories = ['Tintos', 'Blancos', 'Rosados', 'Espumantes', 'Dulces'];

    return Wrap(
      spacing: 2.w,
      runSpacing: 1.h,
      children: categories.map((category) {
        return GestureDetector(
          onTap: () {
            Navigator.pop(context);
            _navigateToWineList(category.toLowerCase());
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primary
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.lightTheme.colorScheme.primary
                    .withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              category,
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFilterBottomSheet() {
    final theme = Theme.of(context);

    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: EdgeInsets.symmetric(vertical: 2.h),
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              children: [
                Text(
                  'Filtros',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Limpiar',
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFilterSection('Tipo de Vino',
                      ['Tinto', 'Blanco', 'Rosado', 'Espumante']),
                  _buildFilterSection('Región', [
                    'Valle del Maipo',
                    'Valle de Casablanca',
                    'Valle de Colchagua'
                  ]),
                  _buildFilterSection('Precio', [
                    '\$ 5.000 - \$ 10.000',
                    '\$ 10.000 - \$ 20.000',
                    '\$ 20.000+'
                  ]),
                  _buildFilterSection('Calificación',
                      ['4+ estrellas', '3+ estrellas', '2+ estrellas']),
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancelar'),
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Filtros aplicados'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    child: Text('Aplicar'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection(String title, List<String> options) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 3.h),
        Text(
          title,
          style: GoogleFonts.playfairDisplay(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 2.h),
        ...options.map((option) => CheckboxListTile(
              title: Text(
                option,
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              value: false,
              onChanged: (value) {},
              controlAffinity: ListTileControlAffinity.leading,
            )),
      ],
    );
  }

  Widget _buildWineActionsBottomSheet(WineModel wine) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.symmetric(vertical: 2.h),
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Text(
                wine.name,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(height: 3.h),
            _buildActionTile('Agregar a Favoritos', 'favorite_border',
                () async {
              Navigator.pop(context);
              if (_authService.isAuthenticated) {
                try {
                  await _wineService.addToFavorites(
                      _authService.currentUserId!, wine.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Agregado a favoritos')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error al agregar a favoritos')),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text('Inicia sesión para agregar favoritos')),
                );
              }
            }),
            _buildActionTile('Compartir', 'share', () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Compartiendo vino...')),
              );
            }),
            _buildActionTile('Vinos Similares', 'wine_bar', () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Buscando vinos similares...')),
              );
            }),
            _buildActionTile('Agregar a Cava', 'inventory_2', () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Agregado a tu cava virtual')),
              );
            }),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile(String title, String iconName, VoidCallback onTap) {
    final theme = Theme.of(context);

    return ListTile(
      leading: CustomIconWidget(
        iconName: iconName,
        color: AppTheme.lightTheme.colorScheme.primary,
        size: 24,
      ),
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
          color: theme.colorScheme.onSurface,
        ),
      ),
      onTap: onTap,
    );
  }

  Future<void> _performSearch(String query) async {
    try {
      final searchResults = await _wineService.searchWines(query, limit: 20);

      // Save search history if user is authenticated
      if (_authService.isAuthenticated) {
        await _wineService.saveSearchHistory(
            _authService.currentUserId!, query);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Encontrados ${searchResults.length} vinos para "$query"'),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error en la búsqueda: $error'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}

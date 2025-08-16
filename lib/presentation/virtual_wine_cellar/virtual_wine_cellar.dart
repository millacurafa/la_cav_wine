import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/collection_statistics_card.dart';
import './widgets/empty_cellar_state.dart';
import './widgets/filter_bottom_sheet.dart';
import './widgets/wine_collection_card.dart';

class VirtualWineCellar extends StatefulWidget {
  const VirtualWineCellar({super.key});

  @override
  State<VirtualWineCellar> createState() => _VirtualWineCellarState();
}

class _VirtualWineCellarState extends State<VirtualWineCellar>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  bool _isMultiSelectMode = false;
  Set<int> _selectedWineIds = {};
  Map<String, dynamic> _currentFilters = {
    'wineType': 'All Types',
    'region': 'All Regions',
    'priceRange': const RangeValues(0, 500000),
    'drinkingWindow': 'All',
    'minRating': 0.0,
  };

  // Mock data for wine collection
  final List<Map<String, dynamic>> _myWines = [
    {
      "id": 1,
      "name": "Cabernet Sauvignon Reserva",
      "winery": "Viña Santa Rita",
      "vintage": "2019",
      "type": "Red Wine",
      "region": "Maipo Valley",
      "quantity": 3,
      "rating": 4.5,
      "purchaseDate": "15/03/2024",
      "price": 25000,
      "drinkingWindow": "Ready Now",
      "image":
          "https://images.unsplash.com/photo-1586370434639-0fe43b2d32d6?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
    },
    {
      "id": 2,
      "name": "Chardonnay Gran Reserva",
      "winery": "Concha y Toro",
      "vintage": "2021",
      "type": "White Wine",
      "region": "Casablanca Valley",
      "quantity": 2,
      "rating": 4.2,
      "purchaseDate": "08/02/2024",
      "price": 18000,
      "drinkingWindow": "Ready Now",
      "image":
          "https://images.unsplash.com/photo-1474722883778-792e7990302f?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
    },
    {
      "id": 3,
      "name": "Carmenère Reserva Especial",
      "winery": "Viña Carmen",
      "vintage": "2020",
      "type": "Red Wine",
      "region": "Colchagua Valley",
      "quantity": 1,
      "rating": 4.7,
      "purchaseDate": "22/01/2024",
      "price": 32000,
      "drinkingWindow": "Ready in 1-2 years",
      "image":
          "https://images.unsplash.com/photo-1510812431401-41d2bd2722f3?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
    },
    {
      "id": 4,
      "name": "Sauvignon Blanc Reserva",
      "winery": "Viña Undurraga",
      "vintage": "2022",
      "type": "White Wine",
      "region": "Aconcagua Valley",
      "quantity": 4,
      "rating": 4.0,
      "purchaseDate": "10/12/2023",
      "price": 15000,
      "drinkingWindow": "Ready Now",
      "image":
          "https://images.unsplash.com/photo-1547595628-c61a29f496f0?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
    },
  ];

  final List<Map<String, dynamic>> _wishlistWines = [
    {
      "id": 5,
      "name": "Pinot Noir Gran Reserva",
      "winery": "Viña Cono Sur",
      "vintage": "2020",
      "type": "Red Wine",
      "region": "Bio Bio Valley",
      "quantity": 0,
      "rating": 4.6,
      "purchaseDate": "",
      "price": 45000,
      "drinkingWindow": "Ready in 3-5 years",
      "image":
          "https://images.unsplash.com/photo-1566995541428-6b7e6b4b4a8e?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
    },
    {
      "id": 6,
      "name": "Merlot Reserva Premium",
      "winery": "Viña Montes",
      "vintage": "2018",
      "type": "Red Wine",
      "region": "Curicó Valley",
      "quantity": 0,
      "rating": 4.8,
      "purchaseDate": "",
      "price": 38000,
      "drinkingWindow": "Ready Now",
      "image":
          "https://images.unsplash.com/photo-1584464491033-06628f3a6b7b?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
    },
  ];

  List<Map<String, dynamic>> get _filteredWines {
    final wines = _tabController.index == 0 ? _myWines : _wishlistWines;
    final searchQuery = _searchController.text.toLowerCase();

    return wines.where((wine) {
      // Search filter
      if (searchQuery.isNotEmpty) {
        final name = (wine["name"] as String? ?? "").toLowerCase();
        final winery = (wine["winery"] as String? ?? "").toLowerCase();
        final vintage = (wine["vintage"] as String? ?? "").toLowerCase();

        if (!name.contains(searchQuery) &&
            !winery.contains(searchQuery) &&
            !vintage.contains(searchQuery)) {
          return false;
        }
      }

      // Wine type filter
      if (_currentFilters['wineType'] != 'All Types' &&
          wine["type"] != _currentFilters['wineType']) {
        return false;
      }

      // Region filter
      if (_currentFilters['region'] != 'All Regions' &&
          wine["region"] != _currentFilters['region']) {
        return false;
      }

      // Price range filter
      final priceRange = _currentFilters['priceRange'] as RangeValues;
      final price = wine["price"] as int? ?? 0;
      if (price < priceRange.start || price > priceRange.end) {
        return false;
      }

      // Drinking window filter
      if (_currentFilters['drinkingWindow'] != 'All' &&
          wine["drinkingWindow"] != _currentFilters['drinkingWindow']) {
        return false;
      }

      // Rating filter
      final minRating = _currentFilters['minRating'] as double;
      final rating = wine["rating"] as double? ?? 0.0;
      if (rating < minRating) {
        return false;
      }

      return true;
    }).toList();
  }

  Map<String, dynamic> get _collectionInsights {
    final totalBottles = _myWines.fold<int>(
        0, (sum, wine) => sum + (wine["quantity"] as int? ?? 0));
    final totalValue = _myWines.fold<int>(
        0,
        (sum, wine) =>
            sum +
            ((wine["price"] as int? ?? 0) * (wine["quantity"] as int? ?? 0)));
    final averageRating = _myWines.isNotEmpty
        ? _myWines.fold<double>(
                0, (sum, wine) => sum + (wine["rating"] as double? ?? 0.0)) /
            _myWines.length
        : 0.0;

    // Count wines ready to drink
    final readyToDrink =
        _myWines.where((wine) => wine["drinkingWindow"] == "Ready Now").length;

    // Find most common type
    final typeCount = <String, int>{};
    for (final wine in _myWines) {
      final type = wine["type"] as String? ?? "";
      typeCount[type] = (typeCount[type] ?? 0) + 1;
    }
    final mostCommonType = typeCount.entries.isNotEmpty
        ? typeCount.entries.reduce((a, b) => a.value > b.value ? a : b).key
        : "Red Wine";

    // Find top region
    final regionCount = <String, int>{};
    for (final wine in _myWines) {
      final region = wine["region"] as String? ?? "";
      regionCount[region] = (regionCount[region] ?? 0) + 1;
    }
    final topRegion = regionCount.entries.isNotEmpty
        ? regionCount.entries.reduce((a, b) => a.value > b.value ? a : b).key
        : "Maipo Valley";

    // Find oldest vintage
    final vintages = _myWines
        .map((wine) => int.tryParse(wine["vintage"] as String? ?? "0") ?? 0)
        .where((vintage) => vintage > 0)
        .toList();
    final oldestVintage = vintages.isNotEmpty
        ? vintages.reduce((a, b) => a < b ? a : b).toString()
        : "2015";

    return {
      "totalBottles": totalBottles,
      "estimatedValue": "\$ ${(totalValue / 1000).round()}.000",
      "averageRating": averageRating.toStringAsFixed(1),
      "readyToDrink": readyToDrink,
      "mostCommonType": mostCommonType,
      "topRegion": topRegion,
      "oldestVintage": oldestVintage,
    };
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_isMultiSelectMode) {
        _exitMultiSelectMode();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredWines = _filteredWines;
    final isWishlist = _tabController.index == 1;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          _buildTabBar(context),
          _buildSearchAndFilter(context),
          if (_tabController.index == 0 && _myWines.isNotEmpty)
            CollectionStatisticsCard(
              totalBottles: _collectionInsights["totalBottles"] as int,
              estimatedValue: _collectionInsights["estimatedValue"] as String,
              insights: _collectionInsights,
            ),
          Expanded(
            child: filteredWines.isEmpty
                ? EmptyCellarState(
                    isWishlist: isWishlist,
                    onStartBuilding: () =>
                        Navigator.pushNamed(context, '/wine-discovery-home'),
                  )
                : RefreshIndicator(
                    onRefresh: _refreshCollection,
                    child: ListView.builder(
                      padding: EdgeInsets.only(bottom: 10.h),
                      itemCount: filteredWines.length,
                      itemBuilder: (context, index) {
                        final wine = filteredWines[index];
                        final wineId = wine["id"] as int;

                        return WineCollectionCard(
                          wine: wine,
                          isSelected: _selectedWineIds.contains(wineId),
                          isMultiSelectMode: _isMultiSelectMode,
                          onTap: () => _handleWineTap(wine),
                          onSelectionChanged: (isSelected) =>
                              _handleWineSelection(wineId, isSelected),
                          onAddTastingNote: () => _handleAddTastingNote(wine),
                          onMarkConsumed: () => _handleMarkConsumed(wine),
                          onShare: () => _handleShareWine(wine),
                          onRemove: () => _handleRemoveWine(wine),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(context),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final theme = Theme.of(context);

    if (_isMultiSelectMode) {
      return AppBar(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        title: Text(
          '${_selectedWineIds.length} selected',
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: CustomIconWidget(
            iconName: 'close',
            color: theme.colorScheme.onPrimary,
            size: 6.w,
          ),
          onPressed: _exitMultiSelectMode,
        ),
        actions: [
          IconButton(
            icon: CustomIconWidget(
              iconName: 'select_all',
              color: theme.colorScheme.onPrimary,
              size: 6.w,
            ),
            onPressed: _selectAllWines,
          ),
          PopupMenuButton<String>(
            icon: CustomIconWidget(
              iconName: 'more_vert',
              color: theme.colorScheme.onPrimary,
              size: 6.w,
            ),
            onSelected: _handleBulkAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'export',
                child: Text('Export Data'),
              ),
              const PopupMenuItem(
                value: 'tasting_event',
                child: Text('Create Tasting Event'),
              ),
              const PopupMenuItem(
                value: 'organize',
                child: Text('Organize into Categories'),
              ),
            ],
          ),
        ],
      );
    }

    return AppBar(
      backgroundColor: theme.scaffoldBackgroundColor,
      foregroundColor: theme.colorScheme.onSurface,
      title: Text(
        'My Wine Cellar',
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        IconButton(
          icon: CustomIconWidget(
            iconName: 'search',
            color: theme.colorScheme.onSurface,
            size: 6.w,
          ),
          onPressed: () => Navigator.pushNamed(context, '/wine-discovery-home'),
        ),
        IconButton(
          icon: CustomIconWidget(
            iconName: 'person_outline',
            color: theme.colorScheme.onSurface,
            size: 6.w,
          ),
          onPressed: () => Navigator.pushNamed(context, '/user-profile'),
        ),
      ],
    );
  }

  Widget _buildTabBar(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: theme.colorScheme.primary,
          borderRadius: BorderRadius.circular(10),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: theme.colorScheme.onPrimary,
        unselectedLabelColor:
            theme.colorScheme.onSurface.withValues(alpha: 0.7),
        labelStyle: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w400,
        ),
        tabs: const [
          Tab(text: 'My Wines'),
          Tab(text: 'Wishlist'),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.colorScheme.outline.withValues(alpha: 0.2),
                ),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search wines, wineries, vintages...',
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(3.w),
                    child: CustomIconWidget(
                      iconName: 'search',
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      size: 5.w,
                    ),
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: CustomIconWidget(
                            iconName: 'clear',
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.6),
                            size: 5.w,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 4.w,
                    vertical: 2.h,
                  ),
                ),
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ),
          SizedBox(width: 3.w),
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: CustomIconWidget(
                iconName: 'tune',
                color: theme.colorScheme.onPrimary,
                size: 6.w,
              ),
              onPressed: _showFilterBottomSheet,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton(BuildContext context) {
    final theme = Theme.of(context);

    return FloatingActionButton(
      onPressed: _showAddWineOptions,
      backgroundColor: theme.colorScheme.primary,
      foregroundColor: theme.colorScheme.onPrimary,
      child: CustomIconWidget(
        iconName: 'add',
        color: theme.colorScheme.onPrimary,
        size: 7.w,
      ),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          height: 8.h,
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBottomNavItem(context, 'wine_bar', 'Discover',
                  '/wine-discovery-home', false),
              _buildBottomNavItem(context, 'inventory_2', 'Cellar',
                  '/virtual-wine-cellar', true),
              _buildBottomNavItem(
                  context, 'camera_alt', 'Scan', '/wine-discovery-home', false),
              _buildBottomNavItem(context, 'shopping_cart', 'Cart',
                  '/wine-purchase-checkout', false),
              _buildBottomNavItem(
                  context, 'person', 'Profile', '/user-profile', false),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem(
    BuildContext context,
    String iconName,
    String label,
    String route,
    bool isSelected,
  ) {
    final theme = Theme.of(context);
    final color = isSelected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return GestureDetector(
      onTap: () {
        if (!isSelected) {
          Navigator.pushNamed(context, route);
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: color,
            size: 6.w,
          ),
          SizedBox(height: 0.5.h),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  void _handleWineTap(Map<String, dynamic> wine) {
    if (_isMultiSelectMode) {
      final wineId = wine["id"] as int;
      _handleWineSelection(wineId, !_selectedWineIds.contains(wineId));
    } else {
      // Navigate to wine details or show tasting notes
      _showWineDetails(wine);
    }
  }

  void _handleWineSelection(int wineId, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedWineIds.add(wineId);
        if (!_isMultiSelectMode) {
          _isMultiSelectMode = true;
        }
      } else {
        _selectedWineIds.remove(wineId);
        if (_selectedWineIds.isEmpty) {
          _isMultiSelectMode = false;
        }
      }
    });
  }

  void _exitMultiSelectMode() {
    setState(() {
      _isMultiSelectMode = false;
      _selectedWineIds.clear();
    });
  }

  void _selectAllWines() {
    setState(() {
      final filteredWines = _filteredWines;
      _selectedWineIds = filteredWines.map((wine) => wine["id"] as int).toSet();
    });
  }

  void _handleBulkAction(String action) {
    switch (action) {
      case 'export':
        _exportSelectedWines();
        break;
      case 'tasting_event':
        _createTastingEvent();
        break;
      case 'organize':
        _organizeIntoCategories();
        break;
    }
  }

  void _handleAddTastingNote(Map<String, dynamic> wine) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Tasting Note'),
        content: Text(
            'Tasting note feature for "${wine["name"]}" will be available soon.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _handleMarkConsumed(Map<String, dynamic> wine) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Mark as Consumed'),
        content: Text('Mark "${wine["name"]}" as consumed?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Handle mark as consumed logic
            },
            child: Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _handleShareWine(Map<String, dynamic> wine) {
    // Handle share wine experience
  }

  void _handleRemoveWine(Map<String, dynamic> wine) {
    // Handle remove wine from collection
  }

  void _showWineDetails(Map<String, dynamic> wine) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 10.w,
                      height: 0.5.h,
                      margin: EdgeInsets.only(bottom: 3.h),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .outline
                            .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Text(
                    wine["name"] as String,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    "${wine["winery"]} • ${wine["vintage"]}",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.7),
                        ),
                  ),
                  SizedBox(height: 3.h),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CustomImageWidget(
                      imageUrl: wine["image"] as String,
                      width: double.infinity,
                      height: 30.h,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    'Wine Details',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  SizedBox(height: 2.h),
                  _buildDetailRow('Type', wine["type"] as String),
                  _buildDetailRow('Region', wine["region"] as String),
                  _buildDetailRow('Quantity', "${wine["quantity"]}"),
                  _buildDetailRow('Rating', "${wine["rating"]} ⭐"),
                  if (wine["purchaseDate"] != "")
                    _buildDetailRow(
                        'Purchase Date', wine["purchaseDate"] as String),
                  _buildDetailRow('Price', "\$ ${wine["price"]}"),
                  _buildDetailRow(
                      'Drinking Window', wine["drinkingWindow"] as String),
                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 30.w,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheet(
        currentFilters: _currentFilters,
        onFiltersChanged: (filters) {
          setState(() {
            _currentFilters = filters;
          });
        },
      ),
    );
  }

  void _showAddWineOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10.w,
                height: 0.5.h,
                margin: EdgeInsets.only(top: 2.h, bottom: 3.h),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .outline
                      .withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Text(
                  'Add Wine to Cellar',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              SizedBox(height: 3.h),
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomIconWidget(
                    iconName: 'camera_alt',
                    color: Theme.of(context).colorScheme.primary,
                    size: 6.w,
                  ),
                ),
                title: Text('Scan Wine Label'),
                subtitle: Text('Use your camera to scan wine labels'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .secondary
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomIconWidget(
                    iconName: 'search',
                    color: Theme.of(context).colorScheme.secondary,
                    size: 6.w,
                  ),
                ),
                title: Text('Search Catalog'),
                subtitle: Text('Browse our extensive wine catalog'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/wine-discovery-home');
                },
              ),
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .tertiary
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomIconWidget(
                    iconName: 'edit',
                    color: Theme.of(context).colorScheme.tertiary,
                    size: 6.w,
                  ),
                ),
                title: Text('Manual Entry'),
                subtitle: Text('Add wine details manually'),
                onTap: () => Navigator.pop(context),
              ),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _refreshCollection() async {
    // Simulate refresh delay
    await Future.delayed(const Duration(seconds: 1));
    setState(() {});
  }

  void _exportSelectedWines() {
    // Handle export selected wines
    _exitMultiSelectMode();
  }

  void _createTastingEvent() {
    // Handle create tasting event
    _exitMultiSelectMode();
  }

  void _organizeIntoCategories() {
    // Handle organize into categories
    _exitMultiSelectMode();
  }
}

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import './widgets/wine_action_buttons.dart';
import './widgets/wine_basic_info.dart';
import './widgets/wine_food_pairing.dart';
import './widgets/wine_hero_section.dart';
import './widgets/wine_ratings_summary.dart';
import './widgets/wine_reviews_section.dart';
import './widgets/wine_similar_wines.dart';
import './widgets/wine_tasting_notes.dart';

class WineDetails extends StatefulWidget {
  const WineDetails({super.key});

  @override
  State<WineDetails> createState() => _WineDetailsState();
}

class _WineDetailsState extends State<WineDetails> {
  late ScrollController _scrollController;
  bool _isRefreshing = false;

  // Mock wine data
  final Map<String, dynamic> _wineData = {
    "id": 1,
    "name": "Cabernet Sauvignon Reserva Especial",
    "vintage": "2019",
    "region": "Valle del Maipo, Chile",
    "price": "\$ 45.000",
    "availability": "in_stock",
    "image":
        "https://images.unsplash.com/photo-1586370434639-0fe43b2d32d6?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3",
    "description":
        """Un vino elegante y complejo que refleja la tradición vitivinícola chilena. 
    Este Cabernet Sauvignon presenta una estructura robusta con taninos suaves y un final persistente. 
    Ideal para acompañar carnes rojas y quesos maduros.""",
    "communityRating": 4.3,
    "professionalRating": 92.0,
    "totalReviews": 127,
    "ratingBreakdown": {"5": 45, "4": 52, "3": 23, "2": 5, "1": 2},
    "tastingNotes": {
      "aroma": "Frutas rojas maduras, vainilla y especias",
      "taste": "Cerezas negras, chocolate y notas herbales",
      "finish": "Largo y persistente con taninos sedosos",
      "body": "Cuerpo medio a completo, bien estructurado",
      "additionalNotes":
          "Criado en barricas de roble francés durante 12 meses. Presenta una acidez equilibrada que complementa perfectamente su estructura tánica. Se recomienda decantar 30 minutos antes del servicio para una experiencia óptima."
    },
    "foodPairings": [
      {
        "name": "Carnes Rojas",
        "icon": "restaurant",
        "description": "Asado, cordero"
      },
      {"name": "Quesos", "icon": "cake", "description": "Manchego, Gouda"},
      {
        "name": "Pasta",
        "icon": "restaurant_menu",
        "description": "Boloñesa, Carbonara"
      },
      {
        "name": "Chocolate",
        "icon": "local_cafe",
        "description": "Chocolate negro"
      }
    ]
  };

  final List<Map<String, dynamic>> _similarWines = [
    {
      "id": 2,
      "name": "Merlot Gran Reserva",
      "region": "Valle de Colchagua",
      "price": "\$ 38.000",
      "rating": 4.1,
      "image":
          "https://images.unsplash.com/photo-1596142332133-327e2a0d4d13?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3"
    },
    {
      "id": 3,
      "name": "Carmenère Premium",
      "region": "Valle del Rapel",
      "price": "\$ 52.000",
      "rating": 4.5,
      "image":
          "https://images.unsplash.com/photo-1510812431401-41d2bd2722f3?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3"
    },
    {
      "id": 4,
      "name": "Syrah Reserva",
      "region": "Valle de Aconcagua",
      "price": "\$ 41.000",
      "rating": 4.2,
      "image":
          "https://images.unsplash.com/photo-1547595628-c61a29f496f0?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3"
    }
  ];

  final List<Map<String, dynamic>> _reviews = [
    {
      "id": 1,
      "userName": "María González",
      "userAvatar":
          "https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png",
      "rating": 5.0,
      "comment":
          "Excelente vino, perfecto para una cena especial. Los taninos están muy bien integrados y el final es realmente persistente. Lo recomiendo ampliamente.",
      "date": "15/08/2025",
      "isVerifiedPurchase": true,
      "helpfulVotes": 12
    },
    {
      "id": 2,
      "userName": "Carlos Mendoza",
      "userAvatar":
          "https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png",
      "rating": 4.0,
      "comment":
          "Muy buen vino para el precio. Las notas de chocolate son muy evidentes y combina perfecto con carnes rojas.",
      "date": "12/08/2025",
      "isVerifiedPurchase": true,
      "helpfulVotes": 8
    },
    {
      "id": 3,
      "userName": "Ana Silva",
      "userAvatar":
          "https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png",
      "rating": 4.0,
      "comment":
          "Un Cabernet Sauvignon muy equilibrado. Me gustó mucho la complejidad aromática.",
      "date": "10/08/2025",
      "isVerifiedPurchase": false,
      "helpfulVotes": 5
    }
  ];

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);

    // Simulate API call to refresh wine data
    await Future.delayed(const Duration(seconds: 2));

    setState(() => _isRefreshing = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Información actualizada'),
          backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        ),
      );
    }
  }

  void _handleShare() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Compartiendo ${_wineData['name']}...'),
        backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
      ),
    );
  }

  void _handleAddToCart() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_wineData['name']} agregado al carrito'),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        action: SnackBarAction(
          label: 'Ver Carrito',
          textColor: AppTheme.lightTheme.colorScheme.onPrimary,
          onPressed: () {
            // Navigate to cart
          },
        ),
      ),
    );
  }

  void _handleAddToWishlist() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Agregado a lista de deseos'),
        backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
      ),
    );
  }

  void _handleAddToCellar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Agregado a mi bodega virtual'),
        backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: AppTheme.lightTheme.colorScheme.primary,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            WineHeroSection(
              wineData: _wineData,
              onSharePressed: _handleShare,
              scrollController: _scrollController,
            ),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  SizedBox(height: 2.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: WineBasicInfo(wineData: _wineData),
                  ),
                  SizedBox(height: 2.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: WineRatingsSummary(wineData: _wineData),
                  ),
                  SizedBox(height: 2.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: WineTastingNotes(wineData: _wineData),
                  ),
                  SizedBox(height: 2.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: WineFoodPairing(wineData: _wineData),
                  ),
                  SizedBox(height: 2.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: WineSimilarWines(similarWines: _similarWines),
                  ),
                  SizedBox(height: 2.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: WineReviewsSection(reviews: _reviews),
                  ),
                  SizedBox(height: 10.h), // Space for fixed bottom buttons
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: WineActionButtons(
        wineData: _wineData,
        onAddToCart: _handleAddToCart,
        onAddToWishlist: _handleAddToWishlist,
        onAddToCellar: _handleAddToCellar,
      ),
    );
  }
}

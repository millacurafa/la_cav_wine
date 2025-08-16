import 'package:flutter/material.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/user_profile/user_profile.dart';
import '../presentation/login_screen/login_screen.dart';
import '../presentation/virtual_wine_cellar/virtual_wine_cellar.dart';
import '../presentation/wine_purchase_checkout/wine_purchase_checkout.dart';
import '../presentation/wine_discovery_home/wine_discovery_home.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String splash = '/splash-screen';
  static const String userProfile = '/user-profile';
  static const String login = '/login-screen';
  static const String virtualWineCellar = '/virtual-wine-cellar';
  static const String winePurchaseCheckout = '/wine-purchase-checkout';
  static const String wineDiscoveryHome = '/wine-discovery-home';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    splash: (context) => const SplashScreen(),
    userProfile: (context) => const UserProfile(),
    login: (context) => const LoginScreen(),
    virtualWineCellar: (context) => const VirtualWineCellar(),
    winePurchaseCheckout: (context) => const WinePurchaseCheckout(),
    wineDiscoveryHome: (context) => const WineDiscoveryHome(),
    // TODO: Add your other routes here
  };
}

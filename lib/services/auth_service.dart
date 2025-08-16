import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';
import '../services/supabase_service.dart';
import '../models/wine_model.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final _client = SupabaseService.instance.client;

  /// Get current user
  User? get currentUser => _client.auth.currentUser;

  /// Check if user is authenticated
  bool get isAuthenticated => currentUser != null;

  /// Get current user's ID
  String? get currentUserId => currentUser?.id;

  /// Sign up with email and password
  Future<AuthResponse> signUpWithEmail(
    String email,
    String password, {
    String? fullName,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName ?? email.split('@')[0],
          ...?metadata,
        },
      );

      if (response.user == null) {
        throw Exception('Signup failed: No user returned');
      }

      return response;
    } catch (error) {
      throw Exception('Signup failed: $error');
    }
  }

  /// Sign in with email and password
  Future<AuthResponse> signInWithEmail(String email, String password) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Login failed: Invalid credentials');
      }

      return response;
    } catch (error) {
      throw Exception('Login failed: $error');
    }
  }

  /// Sign in with Google OAuth
  Future<bool> signInWithGoogle() async {
    try {
      return await _client.auth.signInWithOAuth(OAuthProvider.google);
    } catch (error) {
      throw Exception('Google sign in failed: $error');
    }
  }

  /// Sign in with Apple OAuth
  Future<bool> signInWithApple() async {
    try {
      return await _client.auth.signInWithOAuth(OAuthProvider.apple);
    } catch (error) {
      throw Exception('Apple sign in failed: $error');
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (error) {
      throw Exception('Signout failed: $error');
    }
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } catch (error) {
      throw Exception('Password reset failed: $error');
    }
  }

  /// Update user password
  Future<UserResponse> updatePassword(String newPassword) async {
    try {
      final response = await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );

      if (response.user == null) {
        throw Exception('Password update failed');
      }

      return response;
    } catch (error) {
      throw Exception('Password update failed: $error');
    }
  }

  /// Update user email
  Future<UserResponse> updateEmail(String newEmail) async {
    try {
      final response = await _client.auth.updateUser(
        UserAttributes(email: newEmail),
      );

      if (response.user == null) {
        throw Exception('Email update failed');
      }

      return response;
    } catch (error) {
      throw Exception('Email update failed: $error');
    }
  }

  /// Get current user profile
  Future<UserProfileModel?> getCurrentUserProfile() async {
    if (!isAuthenticated) return null;

    try {
      final response = await _client
          .from('user_profiles')
          .select('*')
          .eq('id', currentUserId!)
          .single();

      return UserProfileModel.fromJson(response);
    } catch (error) {
      throw Exception('Failed to fetch user profile: $error');
    }
  }

  /// Update user profile
  Future<UserProfileModel> updateUserProfile({
    String? fullName,
    String? location,
    String? bio,
    List<String>? winePreferences,
  }) async {
    if (!isAuthenticated) {
      throw Exception('User not authenticated');
    }

    try {
      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (fullName != null) updates['full_name'] = fullName;
      if (location != null) updates['location'] = location;
      if (bio != null) updates['bio'] = bio;
      if (winePreferences != null) {
        updates['wine_preferences'] = winePreferences;
      }

      final response = await _client
          .from('user_profiles')
          .update(updates)
          .eq('id', currentUserId!)
          .select()
          .single();

      return UserProfileModel.fromJson(response);
    } catch (error) {
      throw Exception('Failed to update profile: $error');
    }
  }

  /// Update user avatar
  Future<String> updateUserAvatar(String imagePath) async {
    if (!isAuthenticated) {
      throw Exception('User not authenticated');
    }

    try {
      final fileName =
          '${currentUserId!}/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Upload image to storage
      await _client.storage.from('user-avatars').upload(fileName, File(imagePath));

      // Get public URL
      final imageUrl =
          _client.storage.from('user-avatars').getPublicUrl(fileName);

      // Update user profile with new avatar URL
      await _client
          .from('user_profiles')
          .update({'avatar_url': imageUrl}).eq('id', currentUserId!);

      return imageUrl;
    } catch (error) {
      throw Exception('Failed to update avatar: $error');
    }
  }

  /// Delete user account
  Future<void> deleteAccount() async {
    if (!isAuthenticated) {
      throw Exception('User not authenticated');
    }

    try {
      // Delete user profile and related data (handled by CASCADE)
      await _client.from('user_profiles').delete().eq('id', currentUserId!);

      // Sign out the user
      await signOut();
    } catch (error) {
      throw Exception('Failed to delete account: $error');
    }
  }

  /// Listen to auth state changes
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Check if current user is admin
  Future<bool> isCurrentUserAdmin() async {
    if (!isAuthenticated) return false;

    try {
      final profile = await getCurrentUserProfile();
      return profile?.role == 'admin';
    } catch (error) {
      return false;
    }
  }

  /// Check if current user is sommelier
  Future<bool> isCurrentUserSommelier() async {
    if (!isAuthenticated) return false;

    try {
      final profile = await getCurrentUserProfile();
      return profile?.role == 'sommelier';
    } catch (error) {
      return false;
    }
  }

  /// Get user statistics for profile
  Future<Map<String, dynamic>> getUserStatistics(String userId) async {
    try {
      final ratingsData = await _client
          .from('wine_ratings')
          .select('id')
          .eq('user_id', userId)
          .count();

      final favoritesData = await _client
          .from('wine_favorites')
          .select('id')
          .eq('user_id', userId)
          .count();

      final cellarData = await _client
          .from('cellar_wines')
          .select('quantity')
          .eq('cellar_id', userId);

      final totalBottles = cellarData.fold<int>(
        0,
        (sum, item) => sum + (item['quantity'] as int? ?? 0),
      );

      final ordersData = await _client
          .from('orders')
          .select('id')
          .eq('user_id', userId)
          .count();

      return {
        'total_ratings': ratingsData.count,
        'total_favorites': favoritesData.count,
        'total_bottles': totalBottles,
        'total_orders': ordersData.count,
      };
    } catch (error) {
      return {
        'total_ratings': 0,
        'total_favorites': 0,
        'total_bottles': 0,
        'total_orders': 0,
      };
    }
  }
}
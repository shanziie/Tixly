import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/profile_model.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';

class AuthNotifier extends StateNotifier<AsyncValue<Profile?>> {
  final AuthService _authService = AuthService();
  final ProfileService _profileService = ProfileService();

  AuthNotifier() : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() {
    // Listen to Supabase authentication state updates
    _authService.authStateChanges.listen((event) async {
      final session = event.session;
      if (session == null) {
        state = const AsyncValue.data(null);
      } else {
        await refreshProfile(session.user.id);
      }
    });

    // Handle initial app load session check
    final initialSession = _authService.currentSession;
    if (initialSession != null) {
      refreshProfile(initialSession.user.id);
    } else {
      state = const AsyncValue.data(null);
    }
  }

  // Load / Reload profile from DB
  Future<void> refreshProfile(String userId) async {
    try {
      final profile = await _profileService.getProfile(userId);
      if (!profile.isActive) {
        // Automatically boot user out if deactivated by admin
        await _authService.signOut();
        state = const AsyncValue.data(null);
      } else {
        state = AsyncValue.data(profile);
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  // Sign In action
  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final profile = await _authService.signIn(email: email, password: password);
      state = AsyncValue.data(profile);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  // Sign Up action
  Future<void> register({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String? department,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _authService.signUp(
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
        department: department,
      );
      // Auth listener will handle fetching the profile and updating the state
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  // Sign Out action
  Future<void> logout() async {
    state = const AsyncValue.loading();
    try {
      await _authService.signOut();
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  // Edit current profile name
  Future<void> updateName(String newName) async {
    final currentProfile = state.value;
    if (currentProfile == null) return;
    
    try {
      await _profileService.updateProfileName(currentProfile.id, newName);
      state = AsyncValue.data(currentProfile.copyWith(fullName: newName));
    } catch (e) {
      rethrow;
    }
  }

  // Update Avatar
  Future<void> updateAvatar(String filePath) async {
    final currentProfile = state.value;
    if (currentProfile == null) return;

    try {
      final url = await _profileService.uploadAvatar(currentProfile.id, filePath);
      state = AsyncValue.data(currentProfile.copyWith(avatarUrl: url));
    } catch (e) {
      rethrow;
    }
  }

  // Sync profile directly (useful after OAuth)
  void syncProfile(Profile profile) {
    state = AsyncValue.data(profile);
  }
}

// Global Auth Provider
final authProvider = StateNotifierProvider<AuthNotifier, AsyncValue<Profile?>>((ref) {
  return AuthNotifier();
});

// Selector provider for the user's role to simplify views
final userRoleProvider = Provider<String?>((ref) {
  return ref.watch(authProvider).maybeWhen(
        data: (profile) => profile?.role,
        orElse: () => null,
      );
});

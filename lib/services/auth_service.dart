import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart' as gsignin;
import '../models/profile_model.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  // Stream of auth changes
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  // Current session
  Session? get currentSession => _client.auth.currentSession;

  // Current user
  User? get currentUser => _client.auth.currentUser;

  // Login
  Future<Profile> signIn({required String email, required String password}) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (response.user == null) {
        throw Exception('Login gagal: User tidak ditemukan');
      }

      // Fetch profile to verify if active
      final profile = await getProfile(response.user!.id);
      
      if (!profile.isActive) {
        // Sign out if deactivated
        await signOut();
        throw Exception('Akun Anda telah dinonaktifkan oleh administrator.');
      }

      return profile;
    } catch (e) {
      rethrow;
    }
  }

  // Register
  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String? department,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'phone': phone,
          'department': department,
        },
      );

      if (response.user != null) {
        // Upsert profile in the database to ensure it exists
        // (This acts as a fallback if the DB trigger doesn't execute immediately)
        await _client.from('profiles').upsert({
          'id': response.user!.id,
          'email': email,
          'full_name': fullName,
          'role': 'user',
          'is_active': true,
          'created_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // Forgot password
  Future<void> sendPasswordReset(String email) async {
    try {
      // Direct supabase reset email link
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: 'io.supabase.tixly://reset-callback',
      );
    } catch (e) {
      rethrow;
    }
  }

  // Helper to fetch profile details
  Future<Profile> getProfile(String userId) async {
    try {
      final data = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      return Profile.fromJson(data);
    } catch (e) {
      throw Exception('Gagal memuat profil pengguna: $e');
    }
  }

  // Google Sign-In Native Flow
  Future<Profile> signInWithGoogle() async {
    try {
      // NOTE: Replace these with your actual Client IDs from Google Cloud Console
      const webClientId = 'YOUR_WEB_CLIENT_ID.apps.googleusercontent.com';
      const iosClientId = 'YOUR_IOS_CLIENT_ID.apps.googleusercontent.com';

      await gsignin.GoogleSignIn.instance.initialize(
        clientId: iosClientId,
        serverClientId: webClientId,
      );

      final googleUser = await gsignin.GoogleSignIn.instance.authenticate();
      
      final clientAuth = await googleUser.authorizationClient.authorizeScopes(['email', 'profile']);
      final accessToken = clientAuth.accessToken;
      final idToken = googleUser.authentication.idToken;

      if (idToken == null) {
        throw Exception('Tidak ditemukan ID Token.');
      }

      final response = await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      if (response.user == null) {
        throw Exception('Gagal membuat sesi pengguna Supabase.');
      }

      // Upsert profile for first-time Google logins
      await _client.from('profiles').upsert({
        'id': response.user!.id,
        'email': response.user!.email,
        'full_name': googleUser.displayName ?? 'Google User',
        'role': 'user',
        'is_active': true,
        'created_at': DateTime.now().toIso8601String(),
      });

      // Fetch the updated profile to return
      final profile = await getProfile(response.user!.id);
      
      if (!profile.isActive) {
        await signOut();
        throw Exception('Akun Anda telah dinonaktifkan oleh administrator.');
      }

      return profile;
    } catch (e) {
      rethrow;
    }
  }
}

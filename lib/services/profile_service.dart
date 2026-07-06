import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile_model.dart';

class ProfileService {
  final SupabaseClient _client = Supabase.instance.client;

  // Get single profile
  Future<Profile> getProfile(String id) async {
    try {
      final res = await _client.from('profiles').select().eq('id', id).single();
      return Profile.fromJson(res);
    } catch (e) {
      rethrow;
    }
  }

  // Update profile name
  Future<void> updateProfileName(String id, String fullName) async {
    try {
      await _client
          .from('profiles')
          .update({'full_name': fullName})
          .eq('id', id);
    } catch (e) {
      rethrow;
    }
  }

  // Get active helpdesk personnel (for admin to assign ticket)
  Future<List<Profile>> getActiveHelpdesks() async {
    try {
      final res = await _client
          .from('profiles')
          .select()
          .eq('role', 'helpdesk')
          .eq('is_active', true)
          .order('full_name', ascending: true);
      
      return (res as List).map((e) => Profile.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  // Admin: Get all profiles
  Future<List<Profile>> getAllProfiles() async {
    try {
      final res = await _client
          .from('profiles')
          .select()
          .order('role', ascending: false)
          .order('full_name', ascending: true);
      
      return (res as List).map((e) => Profile.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  // Admin: Toggle active status
  Future<void> toggleUserActive(String id, bool isActive) async {
    try {
      await _client
          .from('profiles')
          .update({'is_active': isActive})
          .eq('id', id);
    } catch (e) {
      rethrow;
    }
  }

  // Admin: Change user role
  Future<void> updateUserRole(String id, String role) async {
    try {
      await _client
          .from('profiles')
          .update({'role': role})
          .eq('id', id);
    } catch (e) {
      rethrow;
    }
  }

  // Upload Avatar
  Future<String> uploadAvatar(String id, String filePath) async {
    try {
      final file = File(filePath);
      final fileExt = filePath.split('.').last;
      final fileName = '$id-${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final path = 'avatars/$fileName';

      await _client.storage.from('public_assets').upload(path, file);
      
      final imageUrl = _client.storage.from('public_assets').getPublicUrl(path);

      await _client
          .from('profiles')
          .update({'avatar_url': imageUrl})
          .eq('id', id);

      return imageUrl;
    } catch (e) {
      rethrow;
    }
  }
}

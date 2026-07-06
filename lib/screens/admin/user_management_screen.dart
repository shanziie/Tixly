import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/router.dart';
import '../../core/theme.dart';
import '../../models/profile_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/profile_service.dart';
import '../../widgets/loading_indicator.dart';

// Provider to fetch all user profiles for Admin management
final allProfilesProvider = FutureProvider<List<Profile>>((ref) async {
  return ProfileService().getAllProfiles();
});

class UserManagementScreen extends ConsumerStatefulWidget {
  const UserManagementScreen({super.key});

  @override
  ConsumerState<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends ConsumerState<UserManagementScreen> {
  final _profileService = ProfileService();
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    
    // Security Route Guard check on initialization
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final currentProfileValue = ref.read(authProvider).value;
      if (currentProfileValue == null || currentProfileValue.role != 'admin') {
        Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Akses ditolak: Menu ini hanya untuk Administrator!'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  Future<void> _toggleActiveState(Profile userProfile, bool isActive) async {
    final currentAdmin = ref.read(authProvider).value;
    if (currentAdmin != null && userProfile.id == currentAdmin.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aksi Ditolak: Anda tidak dapat menonaktifkan akun Anda sendiri!'),
          backgroundColor: Colors.amber,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      await _profileService.toggleUserActive(userProfile.id, isActive);
      
      // Invalidate provider to trigger list reload
      ref.invalidate(allProfilesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isActive
                  ? 'Akun ${userProfile.fullName} berhasil Diaktifkan.'
                  : 'Akun ${userProfile.fullName} berhasil Dinonaktifkan.',
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui status: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _changeRole(Profile userProfile, String newRole) async {
    final currentAdmin = ref.read(authProvider).value;
    if (currentAdmin != null && userProfile.id == currentAdmin.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aksi Ditolak: Anda tidak dapat mengubah role Anda sendiri!'),
          backgroundColor: Colors.amber,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      await _profileService.updateUserRole(userProfile.id, newRole);
      ref.invalidate(allProfilesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Role ${userProfile.fullName} diubah menjadi $newRole'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui role: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profilesAsync = ref.watch(allProfilesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Pengguna'),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            profilesAsync.when(
              loading: () => const LoadingIndicator(message: 'Memuat data pengguna...'),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 60, color: Colors.red.shade400),
                      const SizedBox(height: 16),
                      Text('Gagal memuat pengguna: $e'),
                    ],
                  ),
                ),
              ),
              data: (profiles) {
                return ListView.separated(
                  itemCount: profiles.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final user = profiles[index];
                    
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: _getRoleColor(user.role).withValues(alpha: 0.1),
                        child: Text(
                          user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'U',
                          style: TextStyle(
                            color: _getRoleColor(user.role),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              user.fullName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Role chip
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getRoleColor(user.role).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              user.role.toUpperCase(),
                              style: TextStyle(
                                color: _getRoleColor(user.role),
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(user.email, style: const TextStyle(fontSize: 12)),
                          const SizedBox(height: 8),
                          
                          // Dropdown to change role
                          Row(
                            children: [
                              const Text('Ubah Role: ', style: TextStyle(fontSize: 11, color: Colors.grey)),
                              const SizedBox(width: 4),
                              DropdownButton<String>(
                                value: user.role,
                                style: TextStyle(fontSize: 11, color: isDark ? Colors.white : Colors.black87),
                                iconSize: 16,
                                underline: const SizedBox(),
                                onChanged: (String? val) {
                                  if (val != null && val != user.role) {
                                    _changeRole(user, val);
                                  }
                                },
                                items: const [
                                  DropdownMenuItem(value: 'user', child: Text('USER')),
                                  DropdownMenuItem(value: 'helpdesk', child: Text('HELPDESK')),
                                  DropdownMenuItem(value: 'admin', child: Text('ADMIN')),
                                ],
                              )
                            ],
                          )
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            user.isActive ? 'Aktif' : 'Nonaktif',
                            style: TextStyle(
                              fontSize: 12,
                              color: user.isActive ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Switch(
                            value: user.isActive,
                             activeThumbColor: Colors.green,
                            onChanged: (bool value) => _toggleActiveState(user, value),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            if (_isProcessing)
              Container(
                 color: Colors.black.withValues(alpha: 0.3),
                child: const Center(
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Sedang memproses perubahan...'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return Colors.red;
      case 'helpdesk':
        return Colors.teal;
      case 'user':
      default:
        return AppTheme.primaryColor;
    }
  }
}

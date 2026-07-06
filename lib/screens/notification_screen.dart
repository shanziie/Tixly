import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/loading_indicator.dart';

class NotificationScreen extends ConsumerWidget {
  const NotificationScreen({super.key});

  // Relative Time Helper
  String _getRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 60) {
      if (difference.inMinutes <= 1) return 'Just now';
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('dd MMM, HH:mm').format(dateTime);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationStreamProvider);
    final currentProfile = ref.watch(authProvider).value;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Base Cream background
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false, // Inside bottom navigation
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Color(0xFF332014),
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: true,
        actions: [
          if (currentProfile != null)
            IconButton(
              icon: const Icon(Icons.mark_chat_read_outlined, color: Color(0xFF7C3AED)),
              tooltip: 'Tandai Semua Dibaca',
              onPressed: () async {
                try {
                  await ref.read(notificationServiceProvider).markAllAsRead(currentProfile.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Semua notifikasi ditandai telah dibaca'),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: Color(0xFF5E8B75),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Gagal menandai notifikasi: $e')),
                    );
                  }
                }
              },
            ),
        ],
      ),
      body: SafeArea(
        child: notificationsAsync.when(
          loading: () => const LoadingIndicator(message: 'Memuat notifikasi...'),
          error: (e, _) => Center(child: Text('Gagal memuat notifikasi: $e')),
          data: (notifications) {
            if (notifications.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_none_outlined,
                        size: 80,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Tidak ada notifikasi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF332014),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Anda akan menerima pemberitahuan saat status tiket diperbarui atau ada komentar baru.',
                        style: TextStyle(fontSize: 12, color: Colors.black45),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notif = notifications[index];
                final relativeTime = _getRelativeTime(notif.createdAt);

                // Category classification icons & colors
                IconData leadingIcon = Icons.notifications_active_outlined;
                Color leadingBg = const Color(0xFFEEF2FF);
                Color leadingColor = const Color(0xFF7C3AED);

                final msgLower = notif.message.toLowerCase();
                if (msgLower.contains('komentar') || msgLower.contains('comment') || msgLower.contains('reply')) {
                  leadingIcon = Icons.chat_bubble_outline;
                  leadingBg = const Color(0xFFD6C7FF);
                  leadingColor = const Color(0xFF8164F4);
                } else if (msgLower.contains('selesai') || msgLower.contains('resolved') || msgLower.contains('tutup')) {
                  leadingIcon = Icons.check_circle_outline;
                  leadingBg = const Color(0xFFC7DFD3);
                  leadingColor = const Color(0xFF5E8B75);
                } else if (msgLower.contains('tugaskan') || msgLower.contains('assign')) {
                  leadingIcon = Icons.person_add_alt_1_outlined;
                  leadingBg = const Color(0xFFB3D9FF);
                  leadingColor = const Color(0xFF3882E4);
                }

                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shadowColor: Colors.black.withValues(alpha: 0.02),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.0),
                    side: BorderSide(
                      color: notif.isRead ? const Color(0xFFF8FAFC) : const Color(0xFFE2D6C5),
                      width: 1.0,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: leadingBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        leadingIcon,
                        color: leadingColor,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      notif.message,
                      style: TextStyle(
                        fontSize: 14,
                        color: const Color(0xFF332014),
                        fontWeight: notif.isRead ? FontWeight.w500 : FontWeight.bold,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        relativeTime,
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                      ),
                    ),
                    trailing: !notif.isRead
                        ? Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFFD47043), // Orange/Brown dot
                              shape: BoxShape.circle,
                            ),
                          )
                        : null,
                    onTap: () async {
                      // 1. Mark as read
                      if (!notif.isRead) {
                        await ref.read(notificationServiceProvider).markAsRead(notif.id);
                      }
                      
                      // 2. Navigate to ticket detail
                      if (notif.ticketId != null && context.mounted) {
                        Navigator.of(context).pushNamed(
                          AppRoutes.ticketsDetail,
                          arguments: notif.ticketId,
                        );
                      }
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';
import 'auth_provider.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

// Stream provider for notifications
final notificationStreamProvider = StreamProvider<List<TicketNotification>>((ref) {
  final service = ref.read(notificationServiceProvider);
  final authState = ref.watch(authProvider).value;
  
  if (authState == null) {
    return Stream.value([]);
  }
  
  return service.streamNotifications(authState.id);
});

// Unread notifications count provider
final unreadNotificationCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationStreamProvider).value ?? [];
  return notifications.where((n) => !n.isRead).length;
});

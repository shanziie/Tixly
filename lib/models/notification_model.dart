class TicketNotification {
  final String id;
  final String userId;
  final String? ticketId;
  final String message;
  final bool isRead;
  final DateTime createdAt;

  TicketNotification({
    required this.id,
    required this.userId,
    this.ticketId,
    required this.message,
    required this.isRead,
    required this.createdAt,
  });

  factory TicketNotification.fromJson(Map<String, dynamic> json) {
    return TicketNotification(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      ticketId: json['ticket_id'] as String?,
      message: json['message'] as String? ?? '',
      isRead: json['is_read'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'ticket_id': ticketId,
      'message': message,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

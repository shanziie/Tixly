import 'profile_model.dart';

class TicketHistory {
  final String id;
  final String ticketId;
  final String? oldStatus;
  final String newStatus;
  final String changedBy;
  final DateTime changedAt;
  
  // Relations loaded dynamically
  final Profile? changedByProfile;

  TicketHistory({
    required this.id,
    required this.ticketId,
    this.oldStatus,
    required this.newStatus,
    required this.changedBy,
    required this.changedAt,
    this.changedByProfile,
  });

  factory TicketHistory.fromJson(Map<String, dynamic> json) {
    Profile? profile;
    if (json['profiles'] != null) {
      profile = Profile.fromJson(json['profiles'] as Map<String, dynamic>);
    }

    return TicketHistory(
      id: json['id'] as String,
      ticketId: json['ticket_id'] as String,
      oldStatus: json['old_status'] as String?,
      newStatus: json['new_status'] as String? ?? 'open',
      changedBy: json['changed_by'] as String,
      changedAt: json['changed_at'] != null
          ? DateTime.parse(json['changed_at'] as String)
          : DateTime.now(),
      changedByProfile: profile,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticket_id': ticketId,
      'old_status': oldStatus,
      'new_status': newStatus,
      'changed_by': changedBy,
      'changed_at': changedAt.toIso8601String(),
    };
  }
}

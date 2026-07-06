import 'profile_model.dart';

class TicketComment {
  final String id;
  final String ticketId;
  final String userId;
  final String comment;
  final DateTime createdAt;
  
  // Relations loaded dynamically
  final Profile? user;

  TicketComment({
    required this.id,
    required this.ticketId,
    required this.userId,
    required this.comment,
    required this.createdAt,
    this.user,
  });

  factory TicketComment.fromJson(Map<String, dynamic> json) {
    Profile? userProfile;
    if (json['profiles'] != null) {
      userProfile = Profile.fromJson(json['profiles'] as Map<String, dynamic>);
    }

    return TicketComment(
      id: json['id'] as String,
      ticketId: json['ticket_id'] as String,
      userId: json['user_id'] as String,
      comment: json['comment'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      user: userProfile,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticket_id': ticketId,
      'user_id': userId,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

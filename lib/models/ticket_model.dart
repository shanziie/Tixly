import 'profile_model.dart';

class TicketAttachment {
  final String id;
  final String ticketId;
  final String fileUrl;
  final String uploadedBy;
  final DateTime createdAt;

  TicketAttachment({
    required this.id,
    required this.ticketId,
    required this.fileUrl,
    required this.uploadedBy,
    required this.createdAt,
  });

  factory TicketAttachment.fromJson(Map<String, dynamic> json) {
    return TicketAttachment(
      id: json['id'] as String,
      ticketId: json['ticket_id'] as String,
      fileUrl: json['file_url'] as String? ?? '',
      uploadedBy: json['uploaded_by'] as String,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticket_id': ticketId,
      'file_url': fileUrl,
      'uploaded_by': uploadedBy,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class Ticket {
  final String id;
  final String userId;
  final String? assignedTo;
  final String title;
  final String description;
  final String status; // 'open' | 'assigned' | 'in_progress' | 'closed'
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Relations loaded dynamically
  final Profile? creator;
  final Profile? assignee;
  final List<TicketAttachment> attachments;

  Ticket({
    required this.id,
    required this.userId,
    this.assignedTo,
    required this.title,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.creator,
    this.assignee,
    this.attachments = const [],
  });

  String get priority {
    final t = title.toLowerCase();
    if (t.contains('urgent') || t.contains('penting') || t.contains('critical') || t.contains('mati') || t.contains('down') || t.contains('error') || t.contains('gagal') || t.contains('server')) {
      return 'high';
    } else if (t.contains('wifi') || t.contains('lambat') || t.contains('jaringan')) {
      return 'medium';
    }
    return 'low';
  }

  factory Ticket.fromJson(Map<String, dynamic> json) {
    // Parse nested creator profile
    Profile? creatorProfile;
    if (json['creator'] != null) {
      creatorProfile = Profile.fromJson(json['creator'] as Map<String, dynamic>);
    } else if (json['profiles'] != null) {
      // In case we query and Supabase returns the table name
      creatorProfile = Profile.fromJson(json['profiles'] as Map<String, dynamic>);
    }

    // Parse nested assignee profile
    Profile? assigneeProfile;
    if (json['assignee'] != null) {
      assigneeProfile = Profile.fromJson(json['assignee'] as Map<String, dynamic>);
    }

    // Parse nested attachments
    List<TicketAttachment> attachmentsList = [];
    if (json['ticket_attachments'] != null) {
      attachmentsList = (json['ticket_attachments'] as List)
          .map((item) => TicketAttachment.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return Ticket(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      assignedTo: json['assigned_to'] as String?,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? 'open',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      creator: creatorProfile,
      assignee: assigneeProfile,
      attachments: attachmentsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'assigned_to': assignedTo,
      'title': title,
      'description': description,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Ticket copyWith({
    String? id,
    String? userId,
    String? assignedTo,
    String? title,
    String? description,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    Profile? creator,
    Profile? assignee,
    List<TicketAttachment>? attachments,
  }) {
    return Ticket(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      assignedTo: assignedTo ?? this.assignedTo,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      creator: creator ?? this.creator,
      assignee: assignee ?? this.assignee,
      attachments: attachments ?? this.attachments,
    );
  }
}

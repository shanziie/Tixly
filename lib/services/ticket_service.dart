import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/ticket_model.dart';
import '../models/comment_model.dart';
import '../models/history_model.dart';

class TicketService {
  final SupabaseClient _client = Supabase.instance.client;

  // Read Tickets - paginated & filtered
  Future<List<Ticket>> getTickets({
    required String role,
    required String userId,
    String? statusFilter,
    String? searchQuery,
    String? assignedToFilter,
    int page = 0,
    int limit = 10,
  }) async {
    try {
      // Disambiguate joins with column names
      var query = _client.from('tickets').select('''
        *,
        creator:profiles!user_id(*),
        assignee:profiles!assigned_to(*),
        ticket_attachments(*)
      ''');

      // Filters based on roles (security RLS also handles this, but query filtering makes it explicit)
      if (role == 'user') {
        query = query.eq('user_id', userId);
      } else if (role == 'helpdesk') {
        query = query.eq('assigned_to', userId);
      }

      // Admin filtering by assigned helpdesk agent (SRS FR-007 point 3)
      if (role == 'admin' && assignedToFilter != null && assignedToFilter != 'all') {
        query = query.eq('assigned_to', assignedToFilter);
      }

      // Status filter
      if (statusFilter != null && statusFilter != 'all') {
        query = query.eq('status', statusFilter);
      }

      // Search filter (ilike query on title or description)
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        query = query.or('title.ilike.%$searchQuery%,description.ilike.%$searchQuery%');
      }

      // Ordering and pagination
      final data = await query
          .order('created_at', ascending: false)
          .range(page * limit, (page * limit) + limit - 1);

      return (data as List).map((e) => Ticket.fromJson(e)).toList();
    } catch (e) {
      throw Exception('Gagal memuat tiket: $e');
    }
  }

  // Fetch ticket statistics
  Future<Map<String, int>> getTicketStats({
    required String role,
    required String userId,
  }) async {
    try {
      var query = _client.from('tickets').select('status');
      
      if (role == 'user') {
        query = query.eq('user_id', userId);
      } else if (role == 'helpdesk') {
        query = query.eq('assigned_to', userId);
      }

      final data = await query;
      final list = data as List;
      
      return {
        'total': list.length,
        'open': list.where((t) => t['status'] == 'open').length,
        'assigned': list.where((t) => t['status'] == 'assigned').length,
        'in_progress': list.where((t) => t['status'] == 'in_progress').length,
        'closed': list.where((t) => t['status'] == 'closed').length,
      };
    } catch (e) {
      throw Exception('Gagal memuat statistik tiket: $e');
    }
  }

  // Create new ticket
  Future<Ticket> createTicket({
    required String title,
    required String description,
    required String userId,
    List<String>? attachmentFilePaths,
  }) async {
    try {
      // 1. Insert ticket row
      final ticketData = await _client.from('tickets').insert({
        'user_id': userId,
        'title': title,
        'description': description,
        'status': 'open',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      }).select().single();

      final ticketId = ticketData['id'] as String;

      // 2. Upload attachments if any
      if (attachmentFilePaths != null && attachmentFilePaths.isNotEmpty) {
        for (final filePath in attachmentFilePaths) {
          final file = File(filePath);
          final fileName = filePath.split(Platform.isWindows ? '\\' : '/').last;
          final storagePath = '$userId/$ticketId/$fileName';

          // Upload to storage bucket
          await _client.storage
              .from('ticket-attachments')
              .upload(storagePath, file);

          // Get URL
          final fileUrl = _client.storage
              .from('ticket-attachments')
              .getPublicUrl(storagePath);

          // Insert into ticket_attachments table
          await _client.from('ticket_attachments').insert({
            'ticket_id': ticketId,
            'file_url': fileUrl,
            'uploaded_by': userId,
            'created_at': DateTime.now().toIso8601String(),
          });
        }
      }

      // Fetch the full ticket details including profiles and attachments
      final fullTicket = await _client.from('tickets').select('''
        *,
        creator:profiles!user_id(*),
        assignee:profiles!assigned_to(*),
        ticket_attachments(*)
      ''').eq('id', ticketId).single();

      return Ticket.fromJson(fullTicket);
    } catch (e) {
      throw Exception('Gagal membuat tiket: $e');
    }
  }

  // Assign ticket to Helpdesk (Admin action)
  Future<void> assignTicket(String ticketId, String helpdeskId) async {
    try {
      await _client.from('tickets').update({
        'assigned_to': helpdeskId,
        'status': 'assigned',
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', ticketId);
    } catch (e) {
      throw Exception('Gagal menugaskan tiket: $e');
    }
  }

  // Update status (Helpdesk & Admin action)
  Future<void> updateTicketStatus(String ticketId, String status) async {
    try {
      await _client.from('tickets').update({
        'status': status,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', ticketId);
    } catch (e) {
      throw Exception('Gagal memperbarui status tiket: $e');
    }
  }

  // Send a comment
  Future<void> addComment({
    required String ticketId,
    required String userId,
    required String commentText,
  }) async {
    try {
      await _client.from('ticket_comments').insert({
        'ticket_id': ticketId,
        'user_id': userId,
        'comment': commentText,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Gagal menambahkan komentar: $e');
    }
  }

  // Realtime Comments Stream
  Stream<List<TicketComment>> streamComments(String ticketId) {
    return _client
        .from('ticket_comments')
        .stream(primaryKey: ['id'])
        .eq('ticket_id', ticketId)
        .order('created_at', ascending: true)
        .map((list) => list.map((e) => TicketComment.fromJson(e)).toList());
  }

  // Realtime History Stream
  Stream<List<TicketHistory>> streamHistory(String ticketId) {
    return _client
        .from('ticket_history')
        .stream(primaryKey: ['id'])
        .eq('ticket_id', ticketId)
        .order('changed_at', ascending: true)
        .map((list) => list.map((e) => TicketHistory.fromJson(e)).toList());
  }
}

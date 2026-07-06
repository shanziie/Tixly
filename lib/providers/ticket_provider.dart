import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ticket_model.dart';
import '../models/comment_model.dart';
import '../models/history_model.dart';
import '../models/profile_model.dart';
import '../services/ticket_service.dart';
import '../services/profile_service.dart';
import 'auth_provider.dart';

// Provider to fetch active helpdesk personnel for Admin dropdown
final activeHelpdeskListProvider = FutureProvider<List<Profile>>((ref) async {
  return ProfileService().getActiveHelpdesks();
});

final ticketServiceProvider = Provider<TicketService>((ref) {
  return TicketService();
});

// Search query provider
final ticketSearchQueryProvider = StateProvider<String>((ref) => '');

// Status filter provider ('all', 'open', 'assigned', 'in_progress', 'closed')
final ticketStatusFilterProvider = StateProvider<String>((ref) => 'all');

// Helpdesk agent filter provider (for admin selection)
final ticketHelpdeskFilterProvider = StateProvider<String>((ref) => 'all');

// Paginated Ticket List State
class TicketListState {
  final List<Ticket> tickets;
  final bool hasMore;
  final bool isLoadingMore;
  final int page;
  final String error;

  TicketListState({
    this.tickets = const [],
    this.hasMore = true,
    this.isLoadingMore = false,
    this.page = 0,
    this.error = '',
  });

  TicketListState copyWith({
    List<Ticket>? tickets,
    bool? hasMore,
    bool? isLoadingMore,
    int? page,
    String? error,
  }) {
    return TicketListState(
      tickets: tickets ?? this.tickets,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      page: page ?? this.page,
      error: error ?? this.error,
    );
  }
}

class TicketListNotifier extends StateNotifier<AsyncValue<TicketListState>> {
  final Ref _ref;
  final TicketService _service;
  static const int _limit = 10;

  TicketListNotifier(this._ref, this._service) : super(const AsyncValue.loading()) {
    refresh();
  }

  // Fetch initial page
  Future<void> refresh() async {
    final authState = _ref.read(authProvider).value;
    if (authState == null) {
      state = AsyncValue.data(TicketListState(hasMore: false));
      return;
    }

    final role = authState.role;
    final userId = authState.id;
    final statusFilter = _ref.read(ticketStatusFilterProvider);
    final search = _ref.read(ticketSearchQueryProvider);
    final helpdeskFilter = _ref.read(ticketHelpdeskFilterProvider);

    state = const AsyncValue.loading();
    try {
      final tickets = await _service.getTickets(
        role: role,
        userId: userId,
        statusFilter: statusFilter,
        searchQuery: search,
        assignedToFilter: helpdeskFilter,
        page: 0,
        limit: _limit,
      );

      state = AsyncValue.data(TicketListState(
        tickets: tickets,
        hasMore: tickets.length >= _limit,
        page: 0,
      ));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  // Load next page
  Future<void> loadMore() async {
    final currentState = state.value;
    if (currentState == null || currentState.isLoadingMore || !currentState.hasMore) return;

    final authState = _ref.read(authProvider).value;
    if (authState == null) return;

    final role = authState.role;
    final userId = authState.id;
    final statusFilter = _ref.read(ticketStatusFilterProvider);
    final search = _ref.read(ticketSearchQueryProvider);
    final helpdeskFilter = _ref.read(ticketHelpdeskFilterProvider);
    final nextPage = currentState.page + 1;

    // Set loading more state
    state = AsyncValue.data(currentState.copyWith(isLoadingMore: true));

    try {
      final newTickets = await _service.getTickets(
        role: role,
        userId: userId,
        statusFilter: statusFilter,
        searchQuery: search,
        assignedToFilter: helpdeskFilter,
        page: nextPage,
        limit: _limit,
      );

      state = AsyncValue.data(currentState.copyWith(
        tickets: [...currentState.tickets, ...newTickets],
        hasMore: newTickets.length >= _limit,
        isLoadingMore: false,
        page: nextPage,
      ));
    } catch (e) {
      state = AsyncValue.data(currentState.copyWith(
        isLoadingMore: false,
        error: e.toString(),
      ));
    }
  }

  // Helper to create ticket and refresh
  Future<Ticket> createTicket({
    required String title,
    required String description,
    List<String>? attachmentFilePaths,
  }) async {
    final authState = _ref.read(authProvider).value;
    if (authState == null) throw Exception('Silakan login terlebih dahulu');

    final ticket = await _service.createTicket(
      title: title,
      description: description,
      userId: authState.id,
      attachmentFilePaths: attachmentFilePaths,
    );

    // Invalidate everything to refresh screen values
    refresh();
    _ref.invalidate(ticketStatsProvider);

    return ticket;
  }

  // Helper to update ticket status
  Future<void> updateStatus(String ticketId, String status) async {
    await _service.updateTicketStatus(ticketId, status);
    refresh();
    _ref.invalidate(ticketStatsProvider);
  }

  // Helper to assign a ticket
  Future<void> assignTicket(String ticketId, String helpdeskId) async {
    await _service.assignTicket(ticketId, helpdeskId);
    refresh();
    _ref.invalidate(ticketStatsProvider);
  }
}

// Provider for Ticket list state
final ticketListProvider = StateNotifierProvider<TicketListNotifier, AsyncValue<TicketListState>>((ref) {
  final service = ref.read(ticketServiceProvider);
  return TicketListNotifier(ref, service);
});

// FutureProvider for Dashboard stats
final ticketStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  final service = ref.read(ticketServiceProvider);
  final authState = ref.watch(authProvider).value;
  if (authState == null) return {'total': 0, 'open': 0, 'assigned': 0, 'in_progress': 0, 'closed': 0};

  return service.getTicketStats(
    role: authState.role,
    userId: authState.id,
  );
});

// Stream provider for Live Comments
final ticketCommentsStreamProvider = StreamProvider.family<List<TicketComment>, String>((ref, ticketId) {
  final service = ref.read(ticketServiceProvider);
  return service.streamComments(ticketId);
});

// Stream provider for Live History Tracking
final ticketHistoryStreamProvider = StreamProvider.family<List<TicketHistory>, String>((ref, ticketId) {
  final service = ref.read(ticketServiceProvider);
  return service.streamHistory(ticketId);
});

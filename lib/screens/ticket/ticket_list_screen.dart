import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/router.dart';
import '../../core/theme.dart';
import '../../providers/ticket_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/ticket_card.dart';
import '../../widgets/loading_indicator.dart';

class TicketListScreen extends ConsumerStatefulWidget {
  const TicketListScreen({super.key});

  @override
  ConsumerState<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends ConsumerState<TicketListScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchController.text = ref.read(ticketSearchQueryProvider);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(ticketListProvider.notifier).loadMore();
    }
  }

  void _onSearchChanged(String text) {
    ref.read(ticketSearchQueryProvider.notifier).state = text;
    ref.read(ticketListProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final ticketStateAsync = ref.watch(ticketListProvider);

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        title: const Text('All Tickets'),
        automaticallyImplyLeading: false, // Inside dashboard bottom tab
      ),
      body: Column(
        children: [
          // 1. Search Box
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search tickets...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              ),
            ),
          ),

          // 2. Horizontal Status Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                _buildFilterChip('all', 'All'),
                _buildFilterChip('open', 'Open'),
                _buildFilterChip('assigned', 'Assigned'),
                _buildFilterChip('in_progress', 'In Progress'),
                _buildFilterChip('closed', 'Resolved'),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // 2.5. Helpdesk Filter (Admin only)
          Consumer(
            builder: (context, ref, child) {
              final authState = ref.watch(authProvider).value;
              if (authState?.role != 'admin') return const SizedBox.shrink();

              return ref.watch(activeHelpdeskListProvider).when(
                    data: (helpdesks) {
                      final selectedHelpdesk = ref.watch(ticketHelpdeskFilterProvider);
                      return Padding(
                        padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 8.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade200),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedHelpdesk,
                              isExpanded: true,
                              hint: const Text('Filter by Helpdesk Agent'),
                              icon: const Icon(Icons.arrow_drop_down, color: AppTheme.primaryColor),
                              items: [
                                const DropdownMenuItem<String>(
                                  value: 'all',
                                  child: Text('All Helpdesk Agents'),
                                ),
                                ...helpdesks.map(
                                  (h) => DropdownMenuItem<String>(
                                    value: h.id,
                                    child: Text(h.fullName),
                                  ),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  ref.read(ticketHelpdeskFilterProvider.notifier).state = val;
                                  ref.read(ticketListProvider.notifier).refresh();
                                }
                              },
                            ),
                          ),
                        ),
                      );
                    },
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                    error: (error, stack) => const SizedBox.shrink(),
                  );
            },
          ),
          const SizedBox(height: 8),

          // 3. Tickets Paginated List
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await ref.read(ticketListProvider.notifier).refresh();
              },
              child: ticketStateAsync.when(
                loading: () => const LoadingIndicator(message: 'Loading tickets...'),
                error: (e, stack) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 60, color: Colors.red.shade400),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading tickets: $e',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            ref.read(ticketListProvider.notifier).refresh();
                          },
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (state) {
                  if (state.tickets.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(height: MediaQuery.of(context).size.height * 0.15),
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inbox_outlined,
                                size: 80,
                                color: Colors.grey.shade300,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'No tickets found',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkText,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Try adjusting your filters or search query.',
                                style: TextStyle(color: AppTheme.lightText),
                              )
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16.0),
                    itemCount: state.tickets.length + (state.hasMore ? 1 : 0),
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index == state.tickets.length) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      final ticket = state.tickets[index];
                      return TicketCard(
                        ticket: ticket,
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            AppRoutes.ticketsDetail,
                            arguments: ticket.id,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String filterValue, String label) {
    final currentFilter = ref.watch(ticketStatusFilterProvider);
    final isSelected = currentFilter == filterValue;

    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            ref.read(ticketStatusFilterProvider.notifier).state = filterValue;
          } else {
            ref.read(ticketStatusFilterProvider.notifier).state = 'all';
          }
          ref.read(ticketListProvider.notifier).refresh();
        },
        backgroundColor: Colors.white,
        selectedColor: AppTheme.primaryLight,
        labelStyle: TextStyle(
          color: isSelected ? AppTheme.primaryColor : AppTheme.darkText,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? AppTheme.primaryColor : Colors.grey.shade300,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/router.dart';
import '../../core/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/ticket_card.dart';
import '../../widgets/loading_indicator.dart';
import '../ticket/ticket_list_screen.dart';
import '../notification_screen.dart';
import '../profile_screen.dart';
import 'package:flutter_animate/flutter_animate.dart';

class HelpdeskDashboardScreen extends ConsumerStatefulWidget {
  const HelpdeskDashboardScreen({super.key});

  @override
  ConsumerState<HelpdeskDashboardScreen> createState() => _HelpdeskDashboardScreenState();
}

class _HelpdeskDashboardScreenState extends ConsumerState<HelpdeskDashboardScreen> {
  int _currentIndex = 0;

  Widget _getBody(Widget dashboardHome) {
    switch (_currentIndex) {
      case 0:
        return dashboardHome;
      case 1:
        return const TicketListScreen();
      case 2:
        return const NotificationScreen();
      case 3:
        return const ProfileScreen();
      default:
        return dashboardHome;
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(authProvider).value;
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    final dashboardHome = Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(ticketStatsProvider);
            ref.read(ticketListProvider.notifier).refresh();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Greeting
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Helpdesk Portal',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.lightText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          profile?.fullName ?? 'Helpdesk Agent',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.darkText,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        // Notification Bell
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.notifications_outlined, size: 24, color: AppTheme.darkText),
                                onPressed: () {
                                  setState(() => _currentIndex = 2);
                                },
                              ),
                            ),
                            if (unreadCount > 0)
                              Positioned(
                                right: -4,
                                top: -4,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: AppTheme.accentRed,
                                    shape: BoxShape.circle,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 20,
                                    minHeight: 20,
                                  ),
                                  child: Text(
                                    '$unreadCount',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        // Avatar
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.3)),
                          ),
                          child: Center(
                            child: Text(
                              (profile?.fullName.isNotEmpty ?? false)
                                  ? profile!.fullName[0].toUpperCase()
                                  : 'H',
                              style: const TextStyle(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 32),

                // Statistics Grid (My Workload)
                const Text(
                  'My Workload',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkText),
                ),
                const SizedBox(height: 16),

                ref.watch(ticketStatsProvider).when(
                      loading: () => const SizedBox(
                        height: 150,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (e, _) => Center(child: Text('Gagal memuat stats: $e')),
                      data: (stats) {
                        return GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.5,
                          children: [
                            StatCard(
                              title: 'Assigned to Me',
                              value: '${stats['assigned'] ?? 0}', // Note: Ensure backend supports this stat if available
                              icon: Icons.assignment_ind_outlined,
                              color: AppTheme.accentBlue,
                              onTap: () {
                                ref.read(ticketStatusFilterProvider.notifier).state = 'assigned';
                                setState(() => _currentIndex = 1);
                              },
                            ),
                            StatCard(
                              title: 'In Progress',
                              value: '${stats['in_progress'] ?? 0}',
                              icon: Icons.sync,
                              color: AppTheme.accentOrange,
                              onTap: () {
                                ref.read(ticketStatusFilterProvider.notifier).state = 'in_progress';
                                setState(() => _currentIndex = 1);
                              },
                            ),
                          ],
                        );
                      },
                    ),

                const SizedBox(height: 32),

                // Assigned Tickets List
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recently Assigned',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkText),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() => _currentIndex = 1);
                      },
                      child: const Text('View All', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                ref.watch(ticketListProvider).when(
                      loading: () => const LoadingIndicator(message: 'Memuat tiket...'),
                      error: (e, _) => Center(child: Text('Gagal memuat tiket: $e')),
                      data: (state) {
                        // Filter logic should ideally happen in the provider based on role, 
                        // but here we just show the recent ones available to the provider.
                        if (state.tickets.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 32.0),
                              child: Column(
                                children: [
                                  Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade300),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'You have no assigned tickets.',
                                    style: TextStyle(fontSize: 16, color: Colors.black45),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        final recentTickets = state.tickets.take(5).toList();

                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: recentTickets.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final ticket = recentTickets[index];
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
              ].animate(interval: 100.ms).fade(duration: 400.ms).slideY(begin: 0.1),
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      body: _getBody(dashboardHome),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: Colors.grey.shade400,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_outlined),
            activeIcon: Icon(Icons.list_alt),
            label: 'My Tickets',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_outlined),
            activeIcon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../providers/ticket_provider.dart';
import 'ticket_detail_screen.dart'; // import profileByIdProvider
import '../../widgets/status_badge.dart';
import '../../widgets/loading_indicator.dart';

class TicketTrackingScreen extends ConsumerWidget {
  final String ticketId;

  const TicketTrackingScreen({super.key, required this.ticketId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(ticketHistoryStreamProvider(ticketId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tracking Tiket'),
      ),
      body: SafeArea(
        child: historyAsync.when(
          loading: () => const LoadingIndicator(message: 'Memuat riwayat tracking...'),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 60, color: Colors.red.shade400),
                  const SizedBox(height: 16),
                  Text('Gagal memuat tracking: $e'),
                ],
              ),
            ),
          ),
          data: (historyList) {
            if (historyList.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 80, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      const Text(
                        'Belum ada riwayat perubahan status.',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Status saat ini adalah "Open". Riwayat akan otomatis bertambah ketika petugas memperbarui status.',
                        style: TextStyle(fontSize: 12, color: Colors.black38),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(24.0),
              itemCount: historyList.length,
              itemBuilder: (context, index) {
                final history = historyList[index];
                final formattedDate = DateFormat('dd MMM yyyy, HH:mm').format(history.changedAt);
                final isLast = index == historyList.length - 1;

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Timeline nodes and lines
                    Column(
                      children: [
                        // Circle Indicator node
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: isLast ? AppTheme.primaryColor : Colors.grey.shade300,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isLast ? AppTheme.primaryColor.withValues(alpha: 0.3) : Colors.transparent,
                              width: 4,
                            ),
                          ),
                          child: isLast
                              ? const Icon(Icons.check, size: 12, color: Colors.white)
                              : null,
                        ),
                        // Line connector
                        if (!isLast)
                          Container(
                            width: 2,
                            height: 80,
                            color: Colors.grey.shade300,
                          ),
                      ],
                    ),
                    const SizedBox(width: 16),

                    // Log Details Card
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: isLast
                              ? (isDark ? AppTheme.primaryColor.withValues(alpha: 0.08) : AppTheme.primaryColor.withValues(alpha: 0.05))
                              : (isDark ? const Color(0xFF1E1E1E) : Colors.white),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isLast
                                ? AppTheme.primaryColor.withValues(alpha: 0.2)
                                : Colors.grey.shade300.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  formattedDate,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? Colors.white38 : Colors.black38,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (isLast)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryColor.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'Terbaru',
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: AppTheme.primaryColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Status transition info
                            Row(
                              children: [
                                if (history.oldStatus != null) ...[
                                  StatusBadge(status: history.oldStatus!),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.arrow_forward, size: 14, color: Colors.grey),
                                  const SizedBox(width: 6),
                                ],
                                StatusBadge(status: history.newStatus),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Modifier Profile Name (reactive loader)
                            Consumer(
                              builder: (context, ref, child) {
                                final profileAsync = ref.watch(profileByIdProvider(history.changedBy));
                                return profileAsync.maybeWhen(
                                  data: (profile) => Text(
                                    'Diubah oleh: ${profile.fullName} (${profile.role.toUpperCase()})',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark ? Colors.white60 : Colors.black54,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  orElse: () => const Text(
                                    'Diubah oleh: ...',
                                    style: TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

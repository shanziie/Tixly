import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/profile_model.dart';
import '../../models/ticket_model.dart';
import '../../models/comment_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../services/profile_service.dart';
import '../../widgets/loading_indicator.dart';
import '../image_viewer_screen.dart';

// Provider to fetch and cache user profiles by ID (used for comment authors)
final profileByIdProvider = FutureProvider.family<Profile, String>((ref, id) async {
  return ProfileService().getProfile(id);
});

class TicketDetailScreen extends ConsumerStatefulWidget {
  final String ticketId;

  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  ConsumerState<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends ConsumerState<TicketDetailScreen> {
  final _commentController = TextEditingController();
  final _scrollController = ScrollController();
  
  bool _isSendingComment = false;
  bool _isUpdatingStatus = false;
  String? _selectedHelpdeskId;

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _submitComment(String currentUserId) async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isSendingComment = true);
    _commentController.clear();

    try {
      final ticketService = ref.read(ticketServiceProvider);
      await ticketService.addComment(
        ticketId: widget.ticketId,
        userId: currentUserId,
        commentText: text,
      );
      
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengirim komentar: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSendingComment = false);
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _updateTicketStatus(String newStatus) async {
    setState(() => _isUpdatingStatus = true);
    try {
      await ref.read(ticketListProvider.notifier).updateStatus(widget.ticketId, newStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status berhasil diperbarui menjadi "$newStatus"'),
            backgroundColor: const Color(0xFF5E8B75),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui status: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
      }
    }
  }

  Future<void> _assignHelpdesk(String helpdeskId) async {
    setState(() => _isUpdatingStatus = true);
    try {
      await ref.read(ticketListProvider.notifier).assignTicket(widget.ticketId, helpdeskId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tiket berhasil ditugaskan ke petugas!'),
            backgroundColor: Color(0xFF5E8B75),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menugaskan tiket: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingStatus = false);
      }
    }
  }

// Helpers for tracking timeline
  int _getCurrentStep(String status, bool isAssigned) {
    if (status == 'closed' || status == 'resolved') return 3;
    if (status == 'in_progress') return 2;
    if (isAssigned) return 1;
    return 0; // Open/Created
  }

  Widget _buildTrackingTimeline(Ticket ticket) {
    final currentStep = _getCurrentStep(ticket.status, ticket.assignedTo != null);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Live Tracking',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF332014)),
          ),
          const SizedBox(height: 16),
          Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(primary: Color(0xFF2563EB)),
            ),
            child: Stepper(
              physics: const NeverScrollableScrollPhysics(),
              margin: EdgeInsets.zero,
              controlsBuilder: (context, details) => const SizedBox.shrink(),
              currentStep: currentStep,
              steps: [
                Step(
                  title: const Text('Ticket Created', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(DateFormat('dd MMM HH:mm').format(ticket.createdAt)),
                  content: const SizedBox.shrink(),
                  isActive: currentStep >= 0,
                  state: currentStep > 0 ? StepState.complete : StepState.indexed,
                ),
                Step(
                  title: const Text('Assigned to Agent', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(ticket.assignee != null ? 'Assigned to ${ticket.assignee!.fullName}' : 'Waiting for assignment'),
                  content: const SizedBox.shrink(),
                  isActive: currentStep >= 1,
                  state: currentStep > 1 ? StepState.complete : StepState.indexed,
                ),
                Step(
                  title: const Text('In Progress', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Helpdesk is working on it'),
                  content: const SizedBox.shrink(),
                  isActive: currentStep >= 2,
                  state: currentStep > 2 ? StepState.complete : StepState.indexed,
                ),
                Step(
                  title: const Text('Resolved', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Issue has been fixed'),
                  content: const SizedBox.shrink(),
                  isActive: currentStep >= 3,
                  state: currentStep == 3 ? StepState.complete : StepState.indexed,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ticketListAsync = ref.watch(ticketListProvider);
    final authState = ref.watch(authProvider).value;

    if (ticketListAsync.isLoading || ticketListAsync.value == null || authState == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Tiket')),
        body: const LoadingIndicator(message: 'Memuat detail tiket...'),
      );
    }

    final ticketListState = ticketListAsync.value!;
    final matches = ticketListState.tickets.where((t) => t.id == widget.ticketId);
    if (matches.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Tiket')),
        body: const LoadingIndicator(message: 'Memuat detail tiket...'),
      );
    }

    final ticket = matches.first;
    final formattedDate = DateFormat('dd MMMM yyyy, HH:mm').format(ticket.createdAt);
    final userRole = authState.role;

    // Status colors
    Color statusColor = const Color(0xFF3882E4);
    String statusLabel = 'Open';
    if (ticket.status == 'in_progress') {
      statusColor = const Color(0xFFD47043);
      statusLabel = 'In Progress';
    } else if (ticket.status == 'closed' || ticket.status == 'resolved') {
      statusColor = const Color(0xFF5E8B75);
      statusLabel = 'Resolved';
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Ticket #${ticket.id.substring(0, math.min(ticket.id.length, 6)).toUpperCase()}'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NEW: Tracking Timeline
                  _buildTrackingTimeline(ticket),

                  // 1. Core Ticket Details Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  statusLabel,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text(
                                formattedDate,
                                style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            ticket.title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 12),
                          Text(
                            ticket.description,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Icon(Icons.person_outline, size: 16, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text(
                                'Reported by: ${ticket.creator?.fullName ?? "Pelapor"}',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.support_agent_outlined, size: 16, color: Colors.grey),
                              const SizedBox(width: 6),
                              Text(
                                'Assignee: ${ticket.assignee?.fullName ?? "Belum ditugaskan"}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: ticket.assignee != null ? const Color(0xFF5E8B75) : Colors.grey,
                                  fontWeight: ticket.assignee != null ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 2. Attachments Section
                  if (ticket.attachments.isNotEmpty) ...[
                    Text(
                      'Attachment Images',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: ticket.attachments.length,
                        itemBuilder: (context, index) {
                          final fileUrl = ticket.attachments[index].fileUrl;
                          return GestureDetector(
                            onTap: () => _viewAttachmentFullscreen(fileUrl),
                            child: Container(
                              width: 120,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.white, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.network(
                                fileUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (ctx, err, stack) => const Center(
                                  child: Icon(Icons.broken_image_outlined, color: Colors.grey),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // 3. Vertical Timeline Progress Tracking
                  const Text(
                    'Ticket Tracking Progress',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF332014),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    color: Colors.white,
                    elevation: 2,
                    shadowColor: Colors.black.withValues(alpha: 0.02),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          _buildTimelineStep(
                            title: 'Open / Ticket Created',
                            subtitle: 'Ticket successfully submitted by reporter',
                            time: DateFormat('dd MMM, HH:mm').format(ticket.createdAt),
                            isReached: true,
                            isActive: ticket.status == 'open',
                            isLast: false,
                            stepColor: const Color(0xFF3882E4),
                          ),
                          _buildTimelineStep(
                            title: 'Assigned to Helpdesk',
                            subtitle: ticket.assignee != null
                                ? 'Assigned to ${ticket.assignee!.fullName}'
                                : 'Waiting for desk dispatch',
                            time: ticket.assignee != null
                                ? DateFormat('dd MMM, HH:mm').format(ticket.updatedAt)
                                : '',
                            isReached: ticket.status != 'open',
                            isActive: ticket.status == 'assigned',
                            isLast: false,
                            stepColor: const Color(0xFF7C3AED),
                          ),
                          _buildTimelineStep(
                            title: 'In Progress Work',
                            subtitle: 'Staff resolving issue',
                            time: ticket.status == 'in_progress' || ticket.status == 'closed'
                                ? DateFormat('dd MMM, HH:mm').format(ticket.updatedAt)
                                : '',
                            isReached: ticket.status == 'in_progress' || ticket.status == 'closed',
                            isActive: ticket.status == 'in_progress',
                            isLast: false,
                            stepColor: const Color(0xFFD47043),
                          ),
                          _buildTimelineStep(
                            title: 'Resolved / Closed',
                            subtitle: 'Complaint closed',
                            time: ticket.status == 'closed'
                                ? DateFormat('dd MMM, HH:mm').format(ticket.updatedAt)
                                : '',
                            isReached: ticket.status == 'closed',
                            isActive: ticket.status == 'closed',
                            isLast: true,
                            stepColor: const Color(0xFF5E8B75),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 4. Role Action Center
                  if (_isUpdatingStatus)
                    const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()))
                  else ...[
                    // User Action
                    if (userRole == 'user' && ticket.status != 'closed')
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD43838), // Soft Red
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24.0),
                            ),
                          ),
                          onPressed: () => _updateTicketStatus('closed'),
                          icon: const Icon(Icons.cancel_outlined, size: 18),
                          label: const Text('Close Ticket & Confirm', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),

                    // Helpdesk Actions
                    if (userRole == 'helpdesk') ...[
                      const Text(
                        'Helpdesk Control Actions',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF332014)),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          if (ticket.status == 'open' || ticket.status == 'assigned')
                            Expanded(
                              child: SizedBox(
                                height: 48,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFD47043), // Orange/Brown In Progress
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                  ),
                                  onPressed: () => _updateTicketStatus('in_progress'),
                                  icon: const Icon(Icons.play_arrow),
                                  label: const Text('Start Working', style: TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                          if (ticket.status == 'in_progress')
                            Expanded(
                              child: SizedBox(
                                height: 48,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF5E8B75), // Sage Green
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                                  ),
                                  onPressed: () => _updateTicketStatus('closed'),
                                  icon: const Icon(Icons.check),
                                  label: const Text('Resolve Ticket', style: TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],

                    // Admin Actions
                    if (userRole == 'admin') ...[
                      const Text(
                        'Administrator Controls',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF332014)),
                      ),
                      const SizedBox(height: 10),
                      
                      // 1. Assign dropdown
                      ref.watch(activeHelpdeskListProvider).when(
                            loading: () => const Text('Loading staff list...'),
                            error: (err, _) => Text('Error loading helpdesks: $err'),
                            data: (helpdesks) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    hint: const Text('Assign this Ticket to Helpdesk Staff'),
                                    value: _selectedHelpdeskId,
                                    isExpanded: true,
                                    onChanged: (String? val) {
                                      if (val != null) {
                                        setState(() => _selectedHelpdeskId = val);
                                        _assignHelpdesk(val);
                                      }
                                    },
                                    items: helpdesks.map((h) {
                                      return DropdownMenuItem<String>(
                                        value: h.id,
                                        child: Text(h.fullName),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              );
                            },
                          ),
                      const SizedBox(height: 12),

                      // 2. State controls
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFD47043),
                                side: const BorderSide(color: Color(0xFFD47043)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                              ),
                              onPressed: () => _updateTicketStatus('in_progress'),
                              child: const Text('Set In Progress', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF5E8B75),
                                side: const BorderSide(color: Color(0xFF5E8B75)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                              ),
                              onPressed: () => _updateTicketStatus('closed'),
                              child: const Text('Set Resolved', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                  const SizedBox(height: 24),

                  // 5. Comment Discussion Thread title
                  const Text(
                    'Support Thread & Discussions',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF332014)),
                  ),
                  const SizedBox(height: 12),

                  // Comments section
                  ref.watch(ticketCommentsStreamProvider(widget.ticketId)).when(
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (err, _) => Center(child: Text('Gagal memuat diskusi: $err')),
                        data: (comments) {
                          if (comments.isEmpty) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 24.0),
                                child: Text(
                                  'No responses yet. Send a message to start support chat!',
                                  style: TextStyle(color: Colors.black45, fontSize: 13),
                                ),
                              ),
                            );
                          }

                          WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

                          return ListView.builder(
                            shrinkWrap: true,
                            controller: _scrollController,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: comments.length,
                            itemBuilder: (context, index) {
                              final comment = comments[index];
                              final isMe = comment.userId == authState.id;
                              return _buildCommentBubble(comment, isMe);
                            },
                          );
                        },
                      ),
                ],
              ),
            ),
          ),

          // 6. Response Message Input Bar (Pill design)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, -1),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2EFEA),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFE5DFD5)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.attach_file, color: Colors.black45, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _commentController,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _submitComment(authState.id),
                            style: const TextStyle(fontSize: 14),
                            decoration: const InputDecoration(
                              hintText: 'Tulis tanggapan...',
                              hintStyle: TextStyle(color: Colors.black38),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _isSendingComment
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                    : CircleAvatar(
                        radius: 20,
                        backgroundColor: const Color(0xFF7C3AED),
                        child: IconButton(
                          icon: const Icon(Icons.send, size: 18, color: Colors.white),
                          onPressed: () => _submitComment(authState.id),
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Vertical Timeline Step Helper Widget
  Widget _buildTimelineStep({
    required String title,
    required String subtitle,
    required String time,
    required bool isReached,
    required bool isActive,
    required bool isLast,
    required Color stepColor,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left Node column
          Column(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: isReached ? stepColor : Colors.grey.shade300,
                  shape: BoxShape.circle,
                  border: isActive
                      ? Border.all(color: stepColor.withValues(alpha: 0.3), width: 6)
                      : null,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2.5,
                    color: isReached ? stepColor.withValues(alpha: 0.4) : Colors.grey.shade200,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          // Description details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isReached ? const Color(0xFF332014) : Colors.grey.shade400,
                        ),
                      ),
                      if (time.isNotEmpty)
                        Text(
                          time,
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade400,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isReached ? Colors.grey.shade600 : Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Comment Bubble Widget
  Widget _buildCommentBubble(TicketComment comment, bool isMe) {
    final formattedTime = DateFormat('HH:mm').format(comment.createdAt);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xFF7C3AED).withValues(alpha: 0.1),
              child: Text(
                comment.userId.substring(0, math.min(comment.userId.length, 1)).toUpperCase(),
                style: const TextStyle(color: Color(0xFF7C3AED), fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isMe
                    ? const Color(0xFFEEF2FF) // Warm light primary color tint for my messages
                    : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 0),
                  bottomRight: Radius.circular(isMe ? 0 : 16),
                ),
                border: Border.all(
                  color: isMe ? const Color(0xFFE2D6C5) : const Color(0xFFE5DFD5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Author Name lookup reactively
                  if (!isMe)
                    Consumer(
                      builder: (context, ref, child) {
                        final profileAsync = ref.watch(profileByIdProvider(comment.userId));
                        return profileAsync.maybeWhen(
                          data: (profile) => Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                profile.fullName,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF7C3AED),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  profile.role.toUpperCase(),
                                  style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.black54),
                                ),
                              )
                            ],
                          ),
                          orElse: () => const Text(
                            'Loading...',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 6),
                  Text(
                    comment.comment,
                    style: const TextStyle(
                      color: Color(0xFF332014),
                      fontSize: 13.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Text(
                      formattedTime,
                      style: TextStyle(
                        fontSize: 9,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: 10),
            CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xFF7C3AED).withValues(alpha: 0.2),
              child: const Icon(Icons.face, size: 16, color: Color(0xFF7C3AED)),
            ),
          ]
        ],
      ),
    );
  }

  void _viewAttachmentFullscreen(String url) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ImageViewerScreen(imageUrl: url),
      ),
    );
  }
}

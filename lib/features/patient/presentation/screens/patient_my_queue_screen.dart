import 'dart:async';

import 'package:flutter/material.dart';

import '../../../auth/domain/errors/auth_failure.dart';
import '../../../auth/domain/errors/api_failure.dart';
import '../../../auth/presentation/widgets/auth_account_menu.dart';
import '../../domain/entities/patient_active_queue.dart';
import '../../domain/repositories/patient_queue_repository.dart';

class PatientMyQueueScreen extends StatefulWidget {
  const PatientMyQueueScreen({
    required this.repository,
    this.isVisible = true,
    super.key,
  });

  final PatientQueueRepository repository;
  final bool isVisible;

  @override
  PatientMyQueueScreenState createState() => PatientMyQueueScreenState();
}

class PatientMyQueueScreenState extends State<PatientMyQueueScreen> {
  static const _refreshInterval = Duration(seconds: 20);

  List<PatientActiveQueue> _queues = const [];
  Future<void>? _loadFuture;
  Timer? _refreshTimer;
  String? _errorMessage;
  String? _leavingEntryId;
  bool _isLoading = true;
  bool _hasLoaded = false;

  @override
  void initState() {
    super.initState();
    _syncPolling();
    unawaited(refresh());
  }

  @override
  void didUpdateWidget(PatientMyQueueScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isVisible != widget.isVisible) {
      _syncPolling();
      if (widget.isVisible) unawaited(refresh());
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _syncPolling() {
    _refreshTimer?.cancel();
    if (widget.isVisible) {
      _refreshTimer = Timer.periodic(_refreshInterval, (_) {
        if (_loadFuture == null && _leavingEntryId == null) {
          unawaited(refresh());
        }
      });
    }
  }

  Future<void> refresh() {
    final inProgress = _loadFuture;
    if (inProgress != null) {
      return inProgress;
    }

    final load = _loadQueues();
    _loadFuture = load;
    return load.whenComplete(() {
      if (identical(_loadFuture, load)) {
        _loadFuture = null;
      }
    });
  }

  Future<void> _loadQueues() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final queues = await widget.repository.getActiveQueues();
      if (!mounted) {
        return;
      }
      setState(() {
        _queues = queues;
        _hasLoaded = true;
        _isLoading = false;
      });
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _errorMessage = failure.message;
          _hasLoaded = true;
          _isLoading = false;
        });
      }
    } on AuthFailure catch (failure) {
      if (mounted) {
        setState(() {
          _errorMessage = failure.message;
          _hasLoaded = true;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _confirmLeave(PatientActiveQueue queue) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Leave this queue?'),
        content: Text(
          'Your token ${queue.displayToken} at ${queue.clinicName} will be '
          'cancelled.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Stay in queue'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Leave queue'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    setState(() {
      _leavingEntryId = queue.entryId;
      _errorMessage = null;
    });
    try {
      await widget.repository.leaveQueue(queue);
      if (!mounted) {
        return;
      }
      setState(() {
        _queues = _queues
            .where((entry) => entry.entryId != queue.entryId)
            .toList();
        _leavingEntryId = null;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('You left the queue.')));
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _leavingEntryId = null;
          _errorMessage = failure.message;
        });
      }
    } on AuthFailure catch (failure) {
      if (mounted) {
        setState(() {
          _leavingEntryId = null;
          _errorMessage = failure.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8F6),
        surfaceTintColor: Colors.transparent,
        title: const Text('My Queue'),
        actions: const [AuthAccountMenu(), SizedBox(width: 12)],
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        color: const Color(0xFF117B6C),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            if (_errorMessage case final message?)
              _QueueErrorCard(message: message, onRetry: refresh),
            if (_isLoading && !_hasLoaded)
              const SizedBox(
                height: 300,
                child: Center(
                  child: CircularProgressIndicator(color: Color(0xFF117B6C)),
                ),
              )
            else if (_hasLoaded && _queues.isEmpty && _errorMessage == null)
              const _EmptyQueueState()
            else
              for (final queue in _queues)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ActiveQueueCard(
                    queue: queue,
                    isLeaving: _leavingEntryId == queue.entryId,
                    onLeave: queue.status == PatientQueueEntryStatus.waiting
                        ? () => _confirmLeave(queue)
                        : null,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _ActiveQueueCard extends StatelessWidget {
  const _ActiveQueueCard({
    required this.queue,
    required this.isLeaving,
    required this.onLeave,
  });

  final PatientActiveQueue queue;
  final bool isLeaving;
  final VoidCallback? onLeave;

  @override
  Widget build(BuildContext context) {
    final isServing = queue.status == PatientQueueEntryStatus.serving;
    final estimatedWait = queue.estimatedWaitMinutes;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EEEB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_hospital_outlined,
                color: Color(0xFF117B6C),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  queue.clinicName,
                  style: const TextStyle(
                    color: Color(0xFF183B35),
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _QueueStatusBadge(status: queue.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${queue.doctorName} · ${queue.doctorSpecialization}',
            style: const TextStyle(color: Color(0xFF687C77), fontSize: 13),
          ),
          if (queue.clinicCity.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              queue.clinicCity,
              style: const TextStyle(color: Color(0xFF83938E), fontSize: 12),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _QueueMetric(
                  label: 'Your token',
                  value: queue.displayToken,
                ),
              ),
              Expanded(
                child: _QueueMetric(
                  label: 'Position',
                  value: isServing
                      ? 'Now serving'
                      : queue.status == PatientQueueEntryStatus.waiting
                      ? '${queue.patientsAhead + 1}'
                      : '—',
                ),
              ),
              Expanded(
                child: _QueueMetric(
                  label: 'Est. wait',
                  value: isServing
                      ? 'Now'
                      : queue.status != PatientQueueEntryStatus.waiting
                      ? '—'
                      : estimatedWait == null
                      ? 'Unavailable'
                      : '${estimatedWait.round()} min',
                ),
              ),
            ],
          ),
          if (queue.sessionStatus == PatientQueueSessionStatus.paused) ...[
            const SizedBox(height: 12),
            const Text(
              'This queue is temporarily paused.',
              style: TextStyle(
                color: Color(0xFF94682C),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (queue.status == PatientQueueEntryStatus.served ||
              queue.status == PatientQueueEntryStatus.noShow ||
              queue.status == PatientQueueEntryStatus.cancelled) ...[
            const SizedBox(height: 12),
            Text(
              switch (queue.status) {
                PatientQueueEntryStatus.served =>
                  'The clinic marked this visit as served.',
                PatientQueueEntryStatus.noShow =>
                  'The clinic marked this visit as a no-show.',
                PatientQueueEntryStatus.cancelled =>
                  'This queue entry has been cancelled.',
                PatientQueueEntryStatus.waiting ||
                PatientQueueEntryStatus.serving => '',
              },
              style: const TextStyle(
                color: Color(0xFF687C77),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (onLeave != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: isLeaving ? null : onLeave,
              child: Text(isLeaving ? 'Leaving...' : 'Leave Queue'),
            ),
          ],
        ],
      ),
    );
  }
}

class _QueueMetric extends StatelessWidget {
  const _QueueMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF83938E), fontSize: 11),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFF25463F),
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _QueueStatusBadge extends StatelessWidget {
  const _QueueStatusBadge({required this.status});

  final PatientQueueEntryStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, background, foreground) = switch (status) {
      PatientQueueEntryStatus.waiting => (
        'Waiting',
        const Color(0xFFEAF4F0),
        const Color(0xFF176F62),
      ),
      PatientQueueEntryStatus.serving => (
        'Now serving',
        const Color(0xFFE7F2F8),
        const Color(0xFF176D9A),
      ),
      PatientQueueEntryStatus.served => (
        'Served',
        const Color(0xFFEAF4F0),
        const Color(0xFF176F62),
      ),
      PatientQueueEntryStatus.noShow => (
        'No-show',
        const Color(0xFFFFF1F0),
        const Color(0xFF8E3F3A),
      ),
      PatientQueueEntryStatus.cancelled => (
        'Cancelled',
        const Color(0xFFF0F2F1),
        const Color(0xFF687C77),
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyQueueState extends StatelessWidget {
  const _EmptyQueueState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 82, horizontal: 18),
      child: Column(
        children: [
          Icon(
            Icons.confirmation_number_outlined,
            color: Color(0xFF8A9995),
            size: 42,
          ),
          SizedBox(height: 12),
          Text(
            'No queue updates today',
            style: TextStyle(
              color: Color(0xFF183B35),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Your active and completed queue entries for today will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF7C8D89), fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _QueueErrorCard extends StatelessWidget {
  const _QueueErrorCard({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F0),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: const TextStyle(color: Color(0xFF8E3F3A), height: 1.4),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ),
        ],
      ),
    );
  }
}

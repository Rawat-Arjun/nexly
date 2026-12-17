import 'dart:async';

import 'package:flutter/material.dart';

import '../../../auth/domain/errors/api_failure.dart';
import '../../../auth/domain/errors/auth_failure.dart';
import '../../domain/entities/clinic_owner_clinic.dart';
import '../clinic_workspace_controller.dart';
import '../widgets/clinic_workspace_widgets.dart';

class ClinicQueueScreen extends StatefulWidget {
  const ClinicQueueScreen({
    required this.workspace,
    required this.clinic,
    required this.isVisible,
    super.key,
  });

  final ClinicWorkspaceController workspace;
  final ClinicOwnerClinic? clinic;
  final bool isVisible;

  @override
  State<ClinicQueueScreen> createState() => _ClinicQueueScreenState();
}

class _ClinicQueueScreenState extends State<ClinicQueueScreen> {
  static const _refreshInterval = Duration(seconds: 20);

  Timer? _refreshTimer;
  List<ClinicDoctor> _doctors = const [];
  ClinicQueueBoard? _board;
  String? _selectedDoctorId;
  String? _error;
  bool _isLoadingDoctors = false;
  bool _isLoadingBoard = false;
  bool _isMutating = false;
  int _loadGeneration = 0;

  ClinicDoctor? get _selectedDoctor {
    for (final doctor in _doctors) {
      if (doctor.id == _selectedDoctorId) return doctor;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _syncPolling();
    unawaited(_loadDoctors());
  }

  @override
  void didUpdateWidget(ClinicQueueScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isVisible != widget.isVisible) {
      _syncPolling();
      if (widget.isVisible) unawaited(_refreshBoard());
    }
    if (oldWidget.clinic?.id != widget.clinic?.id ||
        oldWidget.clinic?.isActive != widget.clinic?.isActive) {
      unawaited(_loadDoctors());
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
        if (!_isMutating) unawaited(_refreshBoard());
      });
    }
  }

  Future<void> _refresh() async {
    await _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    final generation = ++_loadGeneration;
    final clinic = widget.clinic;
    if (clinic == null || !clinic.isActive) {
      if (!mounted) return;
      setState(() {
        _doctors = const [];
        _board = null;
        _selectedDoctorId = null;
        _error = null;
        _isLoadingDoctors = false;
        _isLoadingBoard = false;
      });
      return;
    }

    setState(() {
      _isLoadingDoctors = true;
      _error = null;
    });
    try {
      final doctors = await widget.workspace.repository.getDoctors(clinic.id);
      if (!mounted || generation != _loadGeneration) return;
      final availableDoctors = doctors.where((doctor) => doctor.isActive);
      final firstAvailableDoctor = availableDoctors.isEmpty
          ? null
          : availableDoctors.first;
      final selectedId = doctors.any((doctor) => doctor.id == _selectedDoctorId)
          ? _selectedDoctorId
          : firstAvailableDoctor?.id ??
                (doctors.isEmpty ? null : doctors.first.id);
      setState(() {
        _doctors = doctors;
        _selectedDoctorId = selectedId;
        _isLoadingDoctors = false;
      });
      if (selectedId != null) {
        await _loadBoardFor(
          doctors.firstWhere((doctor) => doctor.id == selectedId),
          generation: generation,
        );
      } else {
        setState(() {
          _board = null;
          _isLoadingBoard = false;
        });
      }
    } on ApiFailure catch (failure) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _error = failure.message;
        _isLoadingDoctors = false;
        _isLoadingBoard = false;
      });
    } on AuthFailure catch (failure) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _error = failure.message;
        _isLoadingDoctors = false;
        _isLoadingBoard = false;
      });
    }
  }

  Future<void> _refreshBoard() async {
    final doctor = _selectedDoctor;
    if (doctor == null || _isMutating) return;
    await _loadBoardFor(doctor);
  }

  Future<void> _loadBoardFor(ClinicDoctor doctor, {int? generation}) async {
    final clinic = widget.clinic;
    if (clinic == null) return;
    final currentGeneration = generation ?? ++_loadGeneration;
    setState(() {
      _isLoadingBoard = true;
      _error = null;
    });
    try {
      final board = await widget.workspace.repository.getQueueBoard(
        clinicId: clinic.id,
        doctor: doctor,
      );
      if (!mounted ||
          currentGeneration != _loadGeneration ||
          _selectedDoctorId != doctor.id) {
        return;
      }
      setState(() {
        _board = board;
        _isLoadingBoard = false;
      });
    } on ApiFailure catch (failure) {
      if (!mounted || currentGeneration != _loadGeneration) return;
      setState(() {
        _error = failure.message;
        _isLoadingBoard = false;
      });
    } on AuthFailure catch (failure) {
      if (!mounted || currentGeneration != _loadGeneration) return;
      setState(() {
        _error = failure.message;
        _isLoadingBoard = false;
      });
    }
  }

  Future<void> _selectDoctor(String? doctorId) async {
    if (doctorId == null || doctorId == _selectedDoctorId) return;
    setState(() {
      _selectedDoctorId = doctorId;
      _board = null;
    });
    final doctor = _selectedDoctor;
    if (doctor != null) await _loadBoardFor(doctor);
  }

  Future<void> _createSession() async {
    final clinic = widget.clinic;
    final doctor = _selectedDoctor;
    if (clinic == null ||
        doctor == null ||
        !clinic.isActive ||
        !doctor.isActive) {
      return;
    }
    final confirmed = await _confirm(
      title: 'Start today’s queue?',
      message:
          'This creates a persistent queue session for ${doctor.name} for '
          'today. Patients can join while the session is active.',
      confirmLabel: 'Start queue',
    );
    if (!confirmed || !mounted) return;
    await _runMutation(
      'Today’s queue is active.',
      () => widget.workspace.repository.createTodaySession(
        clinicId: clinic.id,
        doctor: doctor,
      ),
    );
  }

  Future<void> _callNext() async {
    final clinic = widget.clinic;
    final doctor = _selectedDoctor;
    if (clinic == null || doctor == null) return;
    await _runMutation('', () async {
      final token = await widget.workspace.repository.callNext(
        clinicId: clinic.id,
        doctor: doctor,
      );
      if (token == null) {
        _showMessage('There are no waiting patients.');
      } else {
        _showMessage('Called patient $token.');
      }
    });
  }

  Future<void> _pauseQueue() async {
    final clinic = widget.clinic;
    final doctor = _selectedDoctor;
    if (clinic == null || doctor == null) return;
    final confirmed = await _confirm(
      title: 'Pause this queue?',
      message:
          'Patients will not be able to join this queue until it is resumed.',
      confirmLabel: 'Pause queue',
    );
    if (!confirmed || !mounted) return;
    await _runMutation(
      'Queue paused.',
      () => widget.workspace.repository.pauseQueue(
        clinicId: clinic.id,
        doctor: doctor,
      ),
    );
  }

  Future<void> _resumeQueue() async {
    final clinic = widget.clinic;
    final doctor = _selectedDoctor;
    if (clinic == null || doctor == null) return;
    await _runMutation(
      'Queue resumed.',
      () => widget.workspace.repository.resumeQueue(
        clinicId: clinic.id,
        doctor: doctor,
      ),
    );
  }

  Future<void> _completeQueue() async {
    final clinic = widget.clinic;
    final doctor = _selectedDoctor;
    if (clinic == null || doctor == null) return;
    final confirmed = await _confirm(
      title: 'Complete today’s queue?',
      message:
          'This permanently closes the session. It can only be completed '
          'when no patient is waiting or being served.',
      confirmLabel: 'Complete queue',
    );
    if (!confirmed || !mounted) return;
    await _runMutation(
      'Queue completed.',
      () => widget.workspace.repository.completeQueue(
        clinicId: clinic.id,
        doctor: doctor,
      ),
    );
  }

  Future<void> _markServed(ClinicQueueEntry entry) async {
    final clinic = widget.clinic;
    final doctor = _selectedDoctor;
    if (clinic == null || doctor == null) return;
    final confirmed = await _confirm(
      title: 'Mark ${entry.displayToken} as served?',
      message: 'This will close the patient’s active queue entry.',
      confirmLabel: 'Mark served',
    );
    if (!confirmed || !mounted) return;
    await _runMutation(
      'Patient marked as served.',
      () => widget.workspace.repository.markServed(
        clinicId: clinic.id,
        doctor: doctor,
        entry: entry,
      ),
    );
  }

  Future<void> _markNoShow(ClinicQueueEntry entry) async {
    final clinic = widget.clinic;
    final doctor = _selectedDoctor;
    if (clinic == null || doctor == null) return;
    final confirmed = await _confirm(
      title: 'Mark ${entry.displayToken} as a no-show?',
      message: 'This will close the patient’s active queue entry.',
      confirmLabel: 'Mark no-show',
    );
    if (!confirmed || !mounted) return;
    await _runMutation(
      'Patient marked as no-show.',
      () => widget.workspace.repository.markNoShow(
        clinicId: clinic.id,
        doctor: doctor,
        entry: entry,
      ),
    );
  }

  Future<void> _markEmergency(ClinicQueueEntry entry) async {
    final clinic = widget.clinic;
    final doctor = _selectedDoctor;
    if (clinic == null || doctor == null) return;
    final confirmed = await _confirm(
      title: 'Prioritize ${entry.displayToken} as an emergency?',
      message:
          'The backend will prioritize this waiting patient according to '
          'the queue’s emergency ordering rules.',
      confirmLabel: 'Set emergency priority',
    );
    if (!confirmed || !mounted) return;
    await _runMutation(
      'Emergency priority updated.',
      () => widget.workspace.repository.markEmergency(
        clinicId: clinic.id,
        doctor: doctor,
        entry: entry,
      ),
    );
  }

  Future<void> _runMutation(
    String successMessage,
    Future<void> Function() action,
  ) async {
    if (_isMutating) return;
    setState(() => _isMutating = true);
    try {
      await action();
      if (!mounted) return;
      if (successMessage.isNotEmpty) _showMessage(successMessage);
      await _refreshBoardAfterMutation();
    } on ApiFailure catch (failure) {
      if (mounted) _showMessage(failure.message, isError: true);
    } on AuthFailure catch (failure) {
      if (mounted) _showMessage(failure.message, isError: true);
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _refreshBoardAfterMutation() async {
    final clinic = widget.clinic;
    final doctor = _selectedDoctor;
    if (clinic == null || doctor == null) return;
    try {
      final board = await widget.workspace.repository.getQueueBoard(
        clinicId: clinic.id,
        doctor: doctor,
      );
      if (mounted && _selectedDoctorId == doctor.id) {
        setState(() {
          _board = board;
          _isLoadingBoard = false;
        });
      }
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() => _error = failure.message);
      }
    } on AuthFailure catch (failure) {
      if (mounted) {
        setState(() => _error = failure.message);
      }
    }
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(confirmLabel),
            ),
          ],
        ),
      ) ??
      false;

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? ClinicColors.error : ClinicColors.deep,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final clinic = widget.clinic;
    final doctor = _selectedDoctor;
    return ClinicWorkspaceScaffold(
      onRefresh: _refresh,
      children: [
        ClinicPageHeader(
          eyebrow: clinic?.name ?? 'Patient flow',
          title: 'Queue management',
          subtitle:
              'Monitor real patient entries and manage each doctor’s session.',
          icon: Icons.confirmation_number_outlined,
        ),
        const SizedBox(height: 17),
        if (widget.workspace.isLoading)
          const ClinicLoadingSkeleton()
        else if (clinic == null)
          const ClinicUnavailableCard(
            heading: 'No clinic is associated with this account',
            message:
                'Queue data is only available after an authenticated owner '
                'clinic has been registered or linked.',
            nextStep: 'Register your clinic from the Dashboard tab.',
            icon: Icons.domain_disabled_outlined,
          )
        else if (!clinic.isActive)
          const ClinicUnavailableCard(
            heading: 'Queue operations are unavailable',
            message:
                'This clinic is inactive, so patients cannot join its queues.',
            nextStep:
                'Clinic reactivation is not supported by the current backend. '
                'Contact an administrator.',
            icon: Icons.pause_circle_outline_rounded,
          )
        else if (widget.workspace.errorMessage case final message?)
          ClinicErrorCard(
            message: message,
            onRetry: widget.workspace.refreshClinics,
          )
        else ...[
          ClinicSelectionCard(
            clinics: widget.workspace.clinics,
            selectedClinic: clinic,
            onSelected: widget.workspace.selectClinic,
          ),
          const SizedBox(height: 19),
          const ClinicSectionHeading(
            title: 'Doctor queue',
            subtitle: 'Choose a doctor to view their current session',
          ),
          const SizedBox(height: 10),
          if (_isLoadingDoctors)
            const ClinicLoadingSkeleton()
          else if (_error case final message?)
            ClinicErrorCard(message: message, onRetry: _loadDoctors)
          else if (_doctors.isEmpty)
            const ClinicEmptyStateCard(
              icon: Icons.medical_services_outlined,
              title: 'No doctors are available yet',
              message:
                  'Add doctors in the Doctors tab before setting up their '
                  'queue sessions.',
            )
          else ...[
            _DoctorPicker(
              doctors: _doctors,
              selectedDoctorId: _selectedDoctorId,
              onChanged: _selectDoctor,
            ),
            const SizedBox(height: 12),
            if (doctor != null)
              _QueueOperations(
                doctor: doctor,
                board: _board,
                isLoading: _isLoadingBoard,
                isMutating: _isMutating,
                onCreateSession: _createSession,
                onCallNext: _callNext,
                onPause: _pauseQueue,
                onResume: _resumeQueue,
                onComplete: _completeQueue,
              ),
            const SizedBox(height: 20),
            const ClinicSectionHeading(
              title: 'Patient entries',
              subtitle:
                  'Anonymous queue tokens and their current backend status',
            ),
            const SizedBox(height: 10),
            if (_isLoadingBoard)
              const ClinicLoadingSkeleton()
            else if (_error case final message?)
              ClinicErrorCard(message: message, onRetry: _refreshBoard)
            else if (_board == null || _board!.sessionId == null)
              const ClinicEmptyStateCard(
                icon: Icons.hourglass_empty_rounded,
                title: 'No queue session today',
                message:
                    'Start a session for this doctor to begin accepting '
                    'patients. Patient entries will appear here after they '
                    'join through Nexly.',
              )
            else if (_board!.entries.isEmpty)
              const ClinicEmptyStateCard(
                icon: Icons.groups_2_outlined,
                title: 'No active patient entries',
                message:
                    'The backend reports no waiting or currently serving '
                    'patients for this session.',
              )
            else
              ..._board!.entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _QueueEntryCard(
                    entry: entry,
                    isMutating: _isMutating,
                    onMarkServed: () => _markServed(entry),
                    onMarkNoShow: () => _markNoShow(entry),
                    onMarkEmergency: () => _markEmergency(entry),
                  ),
                ),
              ),
          ],
        ],
      ],
    );
  }
}

class _DoctorPicker extends StatelessWidget {
  const _DoctorPicker({
    required this.doctors,
    required this.selectedDoctorId,
    required this.onChanged,
  });

  final List<ClinicDoctor> doctors;
  final String? selectedDoctorId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: selectedDoctorId,
      decoration: const InputDecoration(
        labelText: 'Doctor',
        prefixIcon: Icon(Icons.medical_services_outlined),
      ),
      items: doctors
          .map(
            (doctor) => DropdownMenuItem(
              value: doctor.id,
              child: Text(
                '${doctor.name}${doctor.isActive ? '' : ' (unavailable)'}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }
}

class _QueueOperations extends StatelessWidget {
  const _QueueOperations({
    required this.doctor,
    required this.board,
    required this.isLoading,
    required this.isMutating,
    required this.onCreateSession,
    required this.onCallNext,
    required this.onPause,
    required this.onResume,
    required this.onComplete,
  });

  final ClinicDoctor doctor;
  final ClinicQueueBoard? board;
  final bool isLoading;
  final bool isMutating;
  final VoidCallback onCreateSession;
  final VoidCallback onCallNext;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final status = board?.sessionStatus;
    final hasSession = board?.sessionId != null;
    final currentServing = board?.currentlyServing != null;
    final hasWaiting = (board?.patientsWaiting ?? 0) > 0;
    final canComplete =
        hasSession &&
        !currentServing &&
        !hasWaiting &&
        status != ClinicQueueSessionStatus.completed;
    final statusText = switch (status) {
      ClinicQueueSessionStatus.active => 'Active',
      ClinicQueueSessionStatus.paused => 'Paused',
      ClinicQueueSessionStatus.completed => 'Completed',
      null => 'Not started',
    };
    final statusColor = switch (status) {
      ClinicQueueSessionStatus.active => ClinicColors.primary,
      ClinicQueueSessionStatus.paused => ClinicColors.amber,
      ClinicQueueSessionStatus.completed => ClinicColors.muted,
      null => ClinicColors.muted,
    };

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ClinicColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.tune_rounded,
                color: ClinicColors.primary,
                size: 19,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  doctor.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ClinicColors.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: ClinicColors.canvas,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (!doctor.isActive) ...[
            const SizedBox(height: 10),
            const Text(
              'This doctor is unavailable for new patients. Existing queue '
              'entries can still be managed by the clinic.',
              style: TextStyle(
                color: ClinicColors.amber,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 13),
          if (isLoading)
            const LinearProgressIndicator(minHeight: 2)
          else if (!hasSession)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isMutating || !doctor.isActive
                    ? null
                    : onCreateSession,
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(
                  doctor.isActive
                      ? 'Start today’s queue'
                      : 'Doctor unavailable',
                ),
              ),
            )
          else ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed:
                      isMutating ||
                          status != ClinicQueueSessionStatus.active ||
                          currentServing ||
                          !hasWaiting ||
                          !doctor.isActive
                      ? null
                      : onCallNext,
                  icon: const Icon(Icons.campaign_outlined, size: 18),
                  label: const Text('Call next'),
                ),
                if (status == ClinicQueueSessionStatus.active)
                  OutlinedButton.icon(
                    onPressed: isMutating ? null : onPause,
                    icon: const Icon(
                      Icons.pause_circle_outline_rounded,
                      size: 18,
                    ),
                    label: const Text('Pause'),
                  ),
                if (status == ClinicQueueSessionStatus.paused)
                  OutlinedButton.icon(
                    onPressed: isMutating || !doctor.isActive ? null : onResume,
                    icon: const Icon(
                      Icons.play_circle_outline_rounded,
                      size: 18,
                    ),
                    label: const Text('Resume'),
                  ),
                OutlinedButton.icon(
                  onPressed: isMutating || !canComplete ? null : onComplete,
                  icon: const Icon(Icons.done_all_rounded, size: 18),
                  label: const Text('Complete'),
                ),
              ],
            ),
            if (!canComplete && status != ClinicQueueSessionStatus.completed)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Complete is enabled after all active entries are served '
                  'or marked no-show.',
                  style: TextStyle(color: ClinicColors.muted, fontSize: 10),
                ),
              ),
          ],
          if (isMutating) ...[
            const SizedBox(height: 10),
            const LinearProgressIndicator(minHeight: 2),
          ],
        ],
      ),
    );
  }
}

class _QueueEntryCard extends StatelessWidget {
  const _QueueEntryCard({
    required this.entry,
    required this.isMutating,
    required this.onMarkServed,
    required this.onMarkNoShow,
    required this.onMarkEmergency,
  });

  final ClinicQueueEntry entry;
  final bool isMutating;
  final VoidCallback onMarkServed;
  final VoidCallback onMarkNoShow;
  final VoidCallback onMarkEmergency;

  @override
  Widget build(BuildContext context) {
    final isServing = entry.status == ClinicQueueEntryStatus.serving;
    final isEmergency = entry.priority == ClinicQueuePriority.emergency;
    final color = isEmergency ? ClinicColors.amber : ClinicColors.primary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isServing ? ClinicColors.primary : ClinicColors.line,
          width: isServing ? 1.4 : 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isEmergency
                      ? ClinicColors.amberTint
                      : ClinicColors.mint,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  entry.displayToken,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isServing ? 'Currently serving' : 'Waiting',
                      style: const TextStyle(
                        color: ClinicColors.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Joined ${_formatTime(entry.joinedAt)}',
                      style: const TextStyle(
                        color: ClinicColors.muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              if (isEmergency)
                const _PriorityPill(
                  label: 'EMERGENCY',
                  color: ClinicColors.amber,
                ),
            ],
          ),
          if (isServing) ...[
            const SizedBox(height: 11),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isMutating ? null : onMarkNoShow,
                    icon: const Icon(Icons.person_off_outlined, size: 17),
                    label: const Text('No-show'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: isMutating ? null : onMarkServed,
                    icon: const Icon(Icons.check_circle_outline, size: 17),
                    label: const Text('Served'),
                  ),
                ),
              ],
            ),
          ] else if (!isEmergency) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: isMutating ? null : onMarkEmergency,
                icon: const Icon(Icons.emergency_outlined, size: 17),
                label: const Text('Mark emergency'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _formatTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}

class _PriorityPill extends StatelessWidget {
  const _PriorityPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: ClinicColors.amberTint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 8,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.35,
        ),
      ),
    );
  }
}

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/academy_models.dart';
import '../providers/academy_providers.dart';
import '../theme/academy_colors.dart';
import '../theme/academy_theme.dart';
import '../utils/exam_notification_helper.dart';
import '../utils/media_file_helper.dart';
import '../widgets/academy_components.dart';
import 'about_academy_screen.dart';

enum _StudentTab {
  home('Home', Icons.home_rounded),
  attendance('Attend', Icons.calendar_month_rounded),
  study('HW & Tests', Icons.assignment_rounded),
  fees('Fees', Icons.payments_rounded),
  updates('Updates', Icons.notifications_active_rounded);

  const _StudentTab(this.label, this.icon);
  final String label;
  final IconData icon;
}

class StudentPortal extends StatefulWidget {
  const StudentPortal({
    super.key,
    required this.profile,
    required this.profileController,
    required this.controller,
    required this.onSignOut,
  });

  final UserProfile profile;
  final ProfileController profileController;
  final StudentController controller;
  final VoidCallback onSignOut;

  @override
  State<StudentPortal> createState() => _StudentPortalState();
}

class _StudentPortalState extends State<StudentPortal> {
  _StudentTab _activeTab = _StudentTab.home;
  int _studySubTab = 0;
  int _updatesSubTab = 0;

  final Set<String> _seenUpdateIds = {};
  bool _initializedUpdates = false;
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onStudentUpdate);
    widget.profileController.addListener(_onProfileFeedback);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onStudentUpdate);
    widget.profileController.removeListener(_onProfileFeedback);
    super.dispose();
  }

  void _onProfileFeedback() {
    final msg = widget.profileController.feedback;
    if (msg != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      widget.profileController.clearFeedback();
    }
  }

  void _onStudentUpdate() {
    final msg = widget.controller.message;
    if (msg != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      widget.controller.clearMessage();
    }

    final myUpdates = _filterUpdates(
      widget.controller.updatesState.valueOrNull ?? const [],
    );
    if (myUpdates.isEmpty) return;

    final currentIds = myUpdates.map((u) => u.id).toSet();
    if (!_initializedUpdates) {
      _seenUpdateIds.addAll(currentIds);
      _initializedUpdates = true;
    } else {
      final fresh =
          myUpdates.where((u) => !_seenUpdateIds.contains(u.id)).toList();
      if (fresh.isNotEmpty) {
        if (mounted) {
          setState(() => _unreadCount += fresh.length);
        }
        if (widget.profile.alertsEnabled) {
          for (final upd in fresh.take(2)) {
            ExamNotificationHelper.showExamUpdateNotification(
              notificationId: upd.id.hashCode,
              title: 'Anadkat Academy • ${upd.categoryEnum.label}',
              message: '${upd.title}: ${upd.message}',
            );
          }
        }
        _seenUpdateIds.addAll(currentIds);
      }
    }
  }

  List<ExamUpdate> _filterUpdates(List<ExamUpdate> all) {
    final filtered = all.where((upd) {
      final boardOk =
          upd.targetBoard == 'ALL' || upd.targetBoard == widget.profile.board;
      final gradeOk = upd.targetGradeInt == 0 ||
          upd.targetGradeInt == widget.profile.gradeInt;
      return boardOk && gradeOk;
    }).toList()
      ..sort((a, b) =>
          (b.createdAt?.seconds ?? 0).compareTo(a.createdAt?.seconds ?? 0));
    return filtered;
  }

  Future<void> _openHomeworkAttachment(HomeworkAssignment hw) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening ${hw.attachmentName}...')),
    );
    try {
      final chunks = await widget.controller.loadHomeworkChunks(hw.id);
      final bytes = MediaFileHelper.decodeChunksToBytes(chunks);
      await MediaFileHelper.openBytesWithSystemViewer(
        bytes: bytes,
        fileName: hw.attachmentName,
        mimeType: hw.attachmentMimeType,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to open attachment')),
        );
      }
    }
  }

  Future<void> _openOwnPdf(HomeworkSubmission sub) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening ${sub.fileName}...')),
    );
    try {
      final chunks = await widget.controller.loadOwnSubmissionChunks(sub.id);
      final bytes = MediaFileHelper.decodeChunksToBytes(chunks);
      await MediaFileHelper.openBytesWithSystemViewer(
        bytes: bytes,
        fileName: sub.fileName,
        mimeType: sub.mimeType,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to download PDF')),
        );
      }
    }
  }

  Future<void> _openSubmitPdfDialog(
    HomeworkAssignment hw,
    StudentRecord? student,
  ) {
    final safeStudent = student ??
        StudentRecord(
          id: widget.profile.uid,
          ownerUid: widget.profile.uid,
          fullName: widget.profile.displayName,
          rollNumber: widget.profile.rollNumber,
          board: widget.profile.board,
          grade: widget.profile.grade,
          stream: widget.profile.stream,
          branch: widget.profile.branch,
          studentPhone: widget.profile.studentPhone,
          parentPhone: widget.profile.parentPhone,
          address: widget.profile.address,
        );
    return showDialog<void>(
      context: context,
      builder: (_) => _SubmitHomeworkPdfDialog(
        homework: hw,
        student: safeStudent,
        controller: widget.controller,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.controller, widget.profileController]),
      builder: (context, _) {
        final ctrl = widget.controller;
        final batches = ctrl.batchesState.valueOrNull ?? const [];
        final student =
            (ctrl.studentRecordState.valueOrNull ?? const []).firstOrNull;
        final attendance = ctrl.attendanceState.valueOrNull ?? const [];
        final payments = ctrl.feePaymentsState.valueOrNull ?? const [];
        final allHomework = ctrl.homeworkState.valueOrNull ?? const [];
        final submissions = ctrl.submissionsState.valueOrNull ?? const [];
        final results = ctrl.resultsState.valueOrNull ?? const [];
        final myUpdates =
            _filterUpdates(ctrl.updatesState.valueOrNull ?? const []);

        final exactBatch = student?.batchId ?? '';
        final myHomework = allHomework.where((hw) {
          final boardGradeMatch = hw.board == widget.profile.board &&
              hw.gradeInt == widget.profile.gradeInt;
          final branchMatch = hw.batchId.isEmpty ||
              (exactBatch.isNotEmpty && hw.batchId == exactBatch) ||
              hw.batchId.endsWith(
                '_${widget.profile.branchEnum.raw.toLowerCase()}',
              );
          return boardGradeMatch && branchMatch;
        }).toList()
          ..sort((a, b) =>
              (b.createdAt?.seconds ?? 0).compareTo(a.createdAt?.seconds ?? 0));

        final pendingPdfCount = myHomework.where((hw) {
          return hw.submissionTypeEnum == SubmissionType.homePdfRequired &&
              submissions.every((s) => s.homeworkId != hw.id);
        }).length;

        return LayoutBuilder(
          builder: (context, constraints) {
            final useRail = constraints.maxWidth >= 700;
            final body = Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: switch (_activeTab) {
                  _StudentTab.home => _StudentHomeTab(
                      profile: widget.profile,
                      student: student,
                      pendingPdfCount: pendingPdfCount,
                      results: results,
                      updates: myUpdates,
                      onGoToHomework: () => setState(() {
                        _activeTab = _StudentTab.study;
                        _studySubTab = 0;
                      }),
                      onGoToResults: () => setState(() {
                        _activeTab = _StudentTab.study;
                        _studySubTab = 1;
                      }),
                      onGoToFees: () =>
                          setState(() => _activeTab = _StudentTab.fees),
                      onGoToUpdates: () => setState(() {
                        _activeTab = _StudentTab.updates;
                        _updatesSubTab = 0;
                        _unreadCount = 0;
                      }),
                      onGoToProfile: () => setState(() {
                        _activeTab = _StudentTab.updates;
                        _updatesSubTab = 1;
                      }),
                    ),
                  _StudentTab.attendance => _StudentAttendanceTab(
                      student: student,
                      attendance: attendance,
                    ),
                  _StudentTab.study => _StudentStudyTab(
                      subTab: _studySubTab,
                      onSubTabChange: (i) => setState(() => _studySubTab = i),
                      homeworkList: myHomework,
                      submissions: submissions,
                      results: results,
                      onSubmitPdf: (hw) => _openSubmitPdfDialog(hw, student),
                      onOpenHwAttachment: _openHomeworkAttachment,
                      onOpenOwnPdf: _openOwnPdf,
                    ),
                  _StudentTab.fees => _StudentFeesTab(
                      student: student,
                      payments: payments,
                    ),
                  _StudentTab.updates => _StudentUpdatesAndProfileTab(
                      subTab: _updatesSubTab,
                      onSubTabChange: (i) => setState(() => _updatesSubTab = i),
                      profile: widget.profile,
                      batches: batches,
                      updates: myUpdates,
                      profileBusy: widget.profileController.busy,
                      onToggleAlerts: (enabled) async {
                        if (enabled) {
                          final messenger = ScaffoldMessenger.of(context);
                          final granted =
                              await ExamNotificationHelper.requestPermission();
                          if (mounted) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  granted
                                      ? 'Exam alerts enabled!'
                                      : 'Notification permission denied. Updates still appear in-app.',
                                ),
                              ),
                            );
                          }
                        }
                        await widget.profileController.toggleAlerts(enabled);
                      },
                      onSaveProfile: ({
                        required String fullName,
                        required String studentPhone,
                        required String parentPhone,
                        required String address,
                        required AcademicBoard board,
                        required int grade,
                        required AcademicStream stream,
                        required AcademyBranch branch,
                        required String rollNumber,
                        required String batchId,
                      }) {
                        widget.profileController.saveStudent(
                          fullName: fullName,
                          studentPhone: studentPhone,
                          parentPhone: parentPhone,
                          parentName: '',
                          address: address,
                          board: board,
                          grade: grade,
                          stream: stream,
                          branch: branch,
                          rollNumber: rollNumber,
                          batchId: batchId,
                          isUpdate: true,
                        );
                      },
                      onOpenAbout: () => showAboutAcademyScreen(context),
                      onSignOut: widget.onSignOut,
                    ),
                },
              ),
            );

            Widget buildTabIcon(_StudentTab tab) {
              if (tab == _StudentTab.updates && _unreadCount > 0) {
                return Badge(
                  label: Text('$_unreadCount'),
                  child: Icon(tab.icon),
                );
              }
              return Icon(tab.icon);
            }

            return Scaffold(
              body: SafeArea(
                child: useRail
                    ? Row(
                        children: [
                          NavigationRail(
                            selectedIndex: _activeTab.index,
                            onDestinationSelected: (i) => setState(() {
                              _activeTab = _StudentTab.values[i];
                              if (_activeTab == _StudentTab.updates) {
                                _unreadCount = 0;
                              }
                            }),
                            labelType: NavigationRailLabelType.all,
                            destinations: _StudentTab.values
                                .map(
                                  (t) => NavigationRailDestination(
                                    icon: buildTabIcon(t),
                                    label: Text(t.label),
                                  ),
                                )
                                .toList(),
                          ),
                          const VerticalDivider(width: 1),
                          Expanded(child: body),
                        ],
                      )
                    : body,
              ),
              bottomNavigationBar: useRail
                  ? null
                  : NavigationBar(
                      selectedIndex: _activeTab.index,
                      onDestinationSelected: (i) => setState(() {
                        _activeTab = _StudentTab.values[i];
                        if (_activeTab == _StudentTab.updates) {
                          _unreadCount = 0;
                        }
                      }),
                      destinations: _StudentTab.values
                          .map(
                            (t) => NavigationDestination(
                              icon: buildTabIcon(t),
                              label: t.label,
                            ),
                          )
                          .toList(),
                    ),
            );
          },
        );
      },
    );
  }
}

class _StudentHomeTab extends StatelessWidget {
  const _StudentHomeTab({
    required this.profile,
    required this.student,
    required this.pendingPdfCount,
    required this.results,
    required this.updates,
    required this.onGoToHomework,
    required this.onGoToResults,
    required this.onGoToFees,
    required this.onGoToUpdates,
    required this.onGoToProfile,
  });

  final UserProfile profile;
  final StudentRecord? student;
  final int pendingPdfCount;
  final List<TestResult> results;
  final List<ExamUpdate> updates;
  final VoidCallback onGoToHomework;
  final VoidCallback onGoToResults;
  final VoidCallback onGoToFees;
  final VoidCallback onGoToUpdates;
  final VoidCallback onGoToProfile;

  @override
  Widget build(BuildContext context) {
    final attPct = student?.attendancePercent ?? 0;
    final avgScore = results.isEmpty
        ? 0
        : (results.map((r) => r.percentage).reduce((a, b) => a + b) /
                results.length)
            .round();
    final pendingFee = student?.pendingFee ?? 0;
    final latestUpdate = updates.firstOrNull;
    final firstName = profile.displayName.split(' ').first.trim();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AcademyHeroBanner(
          eyebrow: AcademyFormat.batchDisplayLabel(
            board: profile.boardEnum,
            grade: profile.gradeInt,
            stream: profile.streamEnum,
            branch: profile.branchEnum,
          ),
          title: 'Hello, ${firstName.isNotEmpty ? firstName : 'Student'}',
          subtitle: profile.rollNumber.isNotEmpty
              ? 'Roll #${profile.rollNumber} • ${profile.branchEnum.shortLabel} Branch'
              : '${profile.branchEnum.label} • Anadkat Academy',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ThemeModeIconButton(color: Colors.white),
              AttendanceDonutRing(percentage: attPct, size: 68),
            ],
          ),
        ),
        if (pendingPdfCount > 0) ...[
          const SizedBox(height: 14),
          AcademyCard(
            onTap: onGoToHomework,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: context.semantic.dangerContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.upload_file_rounded,
                    color: context.semantic.danger,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$pendingPdfCount PDF Homework Pending',
                        style: context.text.titleSmall,
                      ),
                      Text(
                        'Tap to view worksheet and upload your PDF from home.',
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: KpiMetricCard(
                label: 'Avg Test Score',
                value: results.isEmpty ? '—' : '$avgScore%',
                caption: '${results.length} test(s) graded',
                icon: Icons.auto_graph_rounded,
                accent: context.semantic.info,
                accentContainer: context.semantic.infoContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: KpiMetricCard(
                label: 'Fee Balance',
                value: AcademyFormat.formatInr(pendingFee),
                caption: student?.feeStatusEnum.label ?? 'Pending',
                icon: Icons.payments_rounded,
                accent: pendingFee > 0
                    ? context.semantic.warning
                    : context.semantic.success,
                accentContainer: pendingFee > 0
                    ? context.semantic.warningContainer
                    : context.semantic.successContainer,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onGoToHomework,
                child: const Text('Homework'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: onGoToResults,
                child: const Text('Results'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: onGoToFees,
                child: const Text('Fees'),
              ),
            ),
          ],
        ),
        if (latestUpdate != null) ...[
          const SizedBox(height: 16),
          Text('Latest Exam Alert', style: context.text.titleMedium),
          const SizedBox(height: 8),
          AcademyCard(
            onTap: onGoToUpdates,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusPill(
                  text: latestUpdate.categoryEnum.label,
                  color: latestUpdate.important
                      ? context.semantic.danger
                      : context.semantic.goldAccent,
                  containerColor: latestUpdate.important
                      ? context.semantic.dangerContainer
                      : context.semantic.goldContainer,
                ),
                const SizedBox(height: 6),
                Text(latestUpdate.title, style: context.text.titleMedium),
                const SizedBox(height: 4),
                Text(latestUpdate.message, style: context.text.bodySmall),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        AcademyCard(
          onTap: onGoToProfile,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(Icons.person_rounded, color: context.semantic.goldAccent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Registered Contact Profile',
                        style: context.text.titleSmall),
                    Text(
                      'Student: ${profile.studentPhone} • Parent: ${profile.parentPhone}',
                      style: context.text.bodySmall,
                    ),
                    Text(
                      profile.address,
                      style: context.text.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StudentAttendanceTab extends StatefulWidget {
  const _StudentAttendanceTab({
    required this.student,
    required this.attendance,
  });

  final StudentRecord? student;
  final List<AttendanceRecord> attendance;

  @override
  State<_StudentAttendanceTab> createState() => _StudentAttendanceTabState();
}

class _StudentAttendanceTabState extends State<_StudentAttendanceTab> {
  int _monthOffset = 0;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monthDate = DateTime(now.year, now.month + _monthOffset, 1);
    final monthTitle = DateFormat('MMMM yyyy').format(monthDate);
    final ymPrefix = DateFormat('yyyy-MM').format(monthDate);
    final daysInMonth = DateTime(monthDate.year, monthDate.month + 1, 0).day;
    final firstWeekdayIndex = monthDate.weekday % 7; // Sunday = 0

    final byDate = <String, AttendanceRecord>{
      for (final r in widget.attendance) r.date: r,
    };
    final totalCells = firstWeekdayIndex + daysInMonth;
    final rows = (totalCells + 6) ~/ 7;
    final sorted = widget.attendance.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Attendance Calendar', style: context.text.headlineLarge),
        const SizedBox(height: 4),
        Text(
          '${widget.student?.attendancePresent ?? 0} present out of ${widget.student?.attendanceTotal ?? 0} sessions (${widget.student?.attendancePercent ?? 0}%)',
          style: context.text.bodySmall,
        ),
        const SizedBox(height: 12),
        AcademyCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => setState(() => _monthOffset--),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Text(monthTitle, style: context.text.titleMedium),
                  IconButton(
                    onPressed: () => setState(() => _monthOffset++),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              Row(
                children: const ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                    .map(
                      (d) => Expanded(
                        child: Text(
                          d,
                          textAlign: TextAlign.center,
                          style: context.text.labelSmall,
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 6),
              for (var r = 0; r < rows; r++)
                Row(
                  children: List.generate(7, (c) {
                    final day = r * 7 + c - firstWeekdayIndex + 1;
                    if (day < 1 || day > daysInMonth) {
                      return const Expanded(child: SizedBox(height: 36));
                    }
                    final iso = '$ymPrefix-${day.toString().padLeft(2, '0')}';
                    final rec = byDate[iso];
                    final bg = switch (rec?.statusEnum) {
                      AttendanceStatus.present =>
                        context.semantic.successContainer,
                      AttendanceStatus.absent =>
                        context.semantic.dangerContainer,
                      AttendanceStatus.late =>
                        context.semantic.warningContainer,
                      null => Colors.transparent,
                    };
                    final fg = switch (rec?.statusEnum) {
                      AttendanceStatus.present => context.semantic.success,
                      AttendanceStatus.absent => context.semantic.danger,
                      AttendanceStatus.late => context.semantic.warning,
                      null => context.colors.onSurface,
                    };
                    return Expanded(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          margin: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: bg,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$day',
                            style: context.text.labelMedium?.copyWith(
                              color: fg,
                              fontWeight: rec != null
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (sorted.isEmpty)
          const EmptyStateView(
            title: 'No attendance marked yet',
            subtitle:
                'Your daily presence, late marks, and absences will appear here in real time.',
            icon: Icons.calendar_month_rounded,
          )
        else
          ...sorted.map((rec) {
            final (color, bg) = switch (rec.statusEnum) {
              AttendanceStatus.present => (
                  context.semantic.success,
                  context.semantic.successContainer,
                ),
              AttendanceStatus.absent => (
                  context.semantic.danger,
                  context.semantic.dangerContainer,
                ),
              AttendanceStatus.late => (
                  context.semantic.warning,
                  context.semantic.warningContainer,
                ),
            };
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AcademyCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AcademyFormat.formatDisplayDate(rec.date),
                            style: context.text.titleSmall,
                          ),
                          Text(
                            rec.subject.isNotEmpty
                                ? rec.subject
                                : 'Class Session',
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    StatusPill(
                      text: rec.statusEnum.label,
                      color: color,
                      containerColor: bg,
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _StudentStudyTab extends StatelessWidget {
  const _StudentStudyTab({
    required this.subTab,
    required this.onSubTabChange,
    required this.homeworkList,
    required this.submissions,
    required this.results,
    required this.onSubmitPdf,
    required this.onOpenHwAttachment,
    required this.onOpenOwnPdf,
  });

  final int subTab;
  final ValueChanged<int> onSubTabChange;
  final List<HomeworkAssignment> homeworkList;
  final List<HomeworkSubmission> submissions;
  final List<TestResult> results;
  final ValueChanged<HomeworkAssignment> onSubmitPdf;
  final ValueChanged<HomeworkAssignment> onOpenHwAttachment;
  final ValueChanged<HomeworkSubmission> onOpenOwnPdf;

  @override
  Widget build(BuildContext context) {
    final ordered = results.toList()
      ..sort((a, b) => a.examDate.compareTo(b.examDate));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Homework & Results', style: context.text.headlineLarge),
        const SizedBox(height: 10),
        Row(
          children: [
            FilterChip(
              selected: subTab == 0,
              label: Text('Homework (${homeworkList.length})'),
              onSelected: (_) => onSubTabChange(0),
            ),
            const SizedBox(width: 8),
            FilterChip(
              selected: subTab == 1,
              label: Text('Test Results (${results.length})'),
              onSelected: (_) => onSubTabChange(1),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (subTab == 0) ...[
          if (homeworkList.isEmpty)
            const EmptyStateView(
              title: 'No homework assigned yet',
              subtitle:
                  'Worksheets, photos, and PDF homework from your teachers will appear here.',
              icon: Icons.assignment_rounded,
            )
          else
            ...homeworkList.map((hw) {
              final mySub = submissions
                  .where((s) => s.homeworkId == hw.id)
                  .firstOrNull;
              final isRequired =
                  hw.submissionTypeEnum == SubmissionType.homePdfRequired;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AcademyCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(hw.title, style: context.text.titleMedium),
                                Text(
                                  '${hw.subject} • Due ${AcademyFormat.formatDisplayDate(hw.dueDate)}',
                                  style: context.text.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          StatusPill(
                            text: hw.submissionTypeEnum.label,
                            color: isRequired
                                ? context.semantic.danger
                                : context.semantic.info,
                            containerColor: isRequired
                                ? context.semantic.dangerContainer
                                : context.semantic.infoContainer,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(hw.instructions, style: context.text.bodySmall),
                      if (hw.hasEmbeddedAttachment) ...[
                        const SizedBox(height: 8),
                        AttachmentPreviewChip(
                          fileName: hw.attachmentName,
                          mimeType: hw.attachmentMimeType,
                          sizeLabel: AcademyFormat.formatFileSize(
                            hw.attachmentSizeBytes,
                          ),
                          onTap: () => onOpenHwAttachment(hw),
                        ),
                      ],
                      if (hw.externalLinkUrl.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: () => launchUrl(
                            Uri.parse(hw.externalLinkUrl),
                            mode: LaunchMode.externalApplication,
                          ),
                          child: const Text('Open Teacher Resource Link'),
                        ),
                      ],
                      if (mySub != null) ...[
                        const SizedBox(height: 10),
                        Builder(builder: (context) {
                          final (stColor, stBg) = switch (mySub.statusEnum) {
                            SubmissionStatus.reviewed => (
                                context.semantic.success,
                                context.semantic.successContainer,
                              ),
                            SubmissionStatus.needsRevision => (
                                context.semantic.danger,
                                context.semantic.dangerContainer,
                              ),
                            SubmissionStatus.submitted => (
                                context.semantic.warning,
                                context.semantic.warningContainer,
                              ),
                          };
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: stBg.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Your PDF Submission',
                                        style: context.text.labelMedium),
                                    StatusPill(
                                      text: mySub.statusEnum.label,
                                      color: stColor,
                                      containerColor: stBg,
                                    ),
                                  ],
                                ),
                                if (mySub.hasEmbeddedPdf)
                                  TextButton.icon(
                                    onPressed: () => onOpenOwnPdf(mySub),
                                    icon: const Icon(
                                      Icons.description_rounded,
                                      size: 16,
                                    ),
                                    label: Text(mySub.fileName),
                                  ),
                                if (mySub.teacherFeedback.isNotEmpty)
                                  Text(
                                    'Teacher feedback: ${mySub.teacherFeedback}',
                                    style: context.text.bodySmall,
                                  ),
                              ],
                            ),
                          );
                        }),
                      ],
                      if (hw.submissionTypeEnum !=
                          SubmissionType.notebookOnly) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => onSubmitPdf(hw),
                            icon: const Icon(Icons.upload_file_rounded, size: 18),
                            label: Text(
                              mySub == null
                                  ? 'Upload PDF Homework'
                                  : 'Resubmit Updated PDF',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ] else ...[
          if (ordered.isEmpty)
            const EmptyStateView(
              title: 'No test results yet',
              subtitle:
                  'Your unit test and board mock scores with progress graphs will show up here.',
              icon: Icons.auto_graph_rounded,
            )
          else ...[
            AcademyCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Performance Trend', style: context.text.titleMedium),
                  const SizedBox(height: 10),
                  ScoreTrendLineChart(
                    points: ordered
                        .skip(ordered.length > 6 ? ordered.length - 6 : 0)
                        .map(
                          (r) => ScoreTrendPoint(
                            r.subject.length > 5
                                ? r.subject.substring(0, 5)
                                : r.subject,
                            r.percentage,
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ...ordered.reversed.map((res) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AcademyCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(res.testTitle, style: context.text.titleMedium),
                            Text(
                              '${res.subject} • ${AcademyFormat.formatDisplayDate(res.examDate)}',
                              style: context.text.bodySmall,
                            ),
                            if (res.remarks.isNotEmpty)
                              Text(
                                'Faculty remark: ${res.remarks}',
                                style: context.text.bodySmall,
                              ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${res.marksObtained.toInt()}/${res.maxMarks.toInt()}',
                            style: context.text.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          StatusPill(
                            text: '${res.percentage.toInt()}% • ${res.gradeLabel}',
                            color: context.semantic.success,
                            containerColor: context.semantic.successContainer,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      ],
    );
  }
}

class _StudentFeesTab extends StatelessWidget {
  const _StudentFeesTab({
    required this.student,
    required this.payments,
  });

  final StudentRecord? student;
  final List<FeePayment> payments;

  @override
  Widget build(BuildContext context) {
    final total = student?.totalAnnualFee ?? 0;
    final paid = student?.paidFee ?? 0;
    final pending = student?.pendingFee ?? 0;
    final status = student?.feeStatusEnum ?? FeeStatus.pending;
    final (stColor, stBg) = switch (status) {
      FeeStatus.paid => (
          context.semantic.success,
          context.semantic.successContainer,
        ),
      FeeStatus.partial => (
          context.semantic.warning,
          context.semantic.warningContainer,
        ),
      FeeStatus.pending => (
          context.semantic.danger,
          context.semantic.dangerContainer,
        ),
    };
    final sorted = payments.toList()
      ..sort(
        (a, b) => (b.paidAt?.seconds ?? 0).compareTo(a.paidAt?.seconds ?? 0),
      );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Fees & Receipts', style: context.text.headlineLarge),
        const SizedBox(height: 12),
        AcademyCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Annual Tuition Ledger',
                      style: context.text.titleMedium),
                  StatusPill(
                    text: status.label,
                    color: stColor,
                    containerColor: stBg,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FeeCollectionProgressBar(collected: paid, total: total),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Paid', style: context.text.bodySmall),
                      Text(
                        AcademyFormat.formatInr(paid),
                        style: context.text.titleMedium
                            ?.copyWith(color: context.semantic.success),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Balance Due', style: context.text.bodySmall),
                      Text(
                        AcademyFormat.formatInr(pending),
                        style: context.text.titleMedium
                            ?.copyWith(color: context.semantic.danger),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('Payment Receipts', style: context.text.titleMedium),
        const SizedBox(height: 10),
        if (sorted.isEmpty)
          const EmptyStateView(
            title: 'No payment receipts yet',
            subtitle:
                'Once the academy records your tuition installment, your official receipt appears here.',
            icon: Icons.receipt_long_rounded,
          )
        else
          ...sorted.map((p) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AcademyCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.installmentLabel,
                              style: context.text.titleSmall),
                          Text(
                            '${p.receiptNumber} • ${p.paymentModeEnum.label} • ${AcademyFormat.formatTimestamp(p.paidAt)}',
                            style: context.text.bodySmall,
                          ),
                          if (p.notes.isNotEmpty)
                            Text(p.notes, style: context.text.bodySmall),
                        ],
                      ),
                    ),
                    Text(
                      AcademyFormat.formatInr(p.amountInr),
                      style: context.text.titleMedium?.copyWith(
                        color: context.semantic.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _StudentUpdatesAndProfileTab extends StatefulWidget {
  const _StudentUpdatesAndProfileTab({
    required this.subTab,
    required this.onSubTabChange,
    required this.profile,
    required this.batches,
    required this.updates,
    required this.profileBusy,
    required this.onToggleAlerts,
    required this.onSaveProfile,
    required this.onOpenAbout,
    required this.onSignOut,
  });

  final int subTab;
  final ValueChanged<int> onSubTabChange;
  final UserProfile profile;
  final List<AcademyBatch> batches;
  final List<ExamUpdate> updates;
  final bool profileBusy;
  final ValueChanged<bool> onToggleAlerts;
  final void Function({
    required String fullName,
    required String studentPhone,
    required String parentPhone,
    required String address,
    required AcademicBoard board,
    required int grade,
    required AcademicStream stream,
    required AcademyBranch branch,
    required String rollNumber,
    required String batchId,
  }) onSaveProfile;
  final VoidCallback onOpenAbout;
  final VoidCallback onSignOut;

  @override
  State<_StudentUpdatesAndProfileTab> createState() =>
      _StudentUpdatesAndProfileTabState();
}

class _StudentUpdatesAndProfileTabState
    extends State<_StudentUpdatesAndProfileTab> {
  late TextEditingController _fullName;
  late TextEditingController _studentPhone;
  late TextEditingController _parentPhone;
  late TextEditingController _address;
  late TextEditingController _rollNumber;
  late AcademyBranch _branch;
  late AcademicBoard _board;
  late int _grade;
  late AcademicStream _stream;
  String? _error;

  @override
  void initState() {
    super.initState();
    _syncFromProfile();
  }

  @override
  void didUpdateWidget(covariant _StudentUpdatesAndProfileTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile.updatedAt != widget.profile.updatedAt) {
      _fullName.text = widget.profile.displayName;
      _studentPhone.text = widget.profile.studentPhone;
      _parentPhone.text = widget.profile.parentPhone;
      _address.text = widget.profile.address;
      _rollNumber.text = widget.profile.rollNumber;
      _branch = widget.profile.branchEnum;
      _board = widget.profile.boardEnum;
      _grade = widget.profile.gradeInt;
      _stream = widget.profile.streamEnum;
    }
  }

  void _syncFromProfile() {
    _fullName = TextEditingController(text: widget.profile.displayName);
    _studentPhone = TextEditingController(text: widget.profile.studentPhone);
    _parentPhone = TextEditingController(text: widget.profile.parentPhone);
    _address = TextEditingController(text: widget.profile.address);
    _rollNumber = TextEditingController(text: widget.profile.rollNumber);
    _branch = widget.profile.branchEnum;
    _board = widget.profile.boardEnum;
    _grade = widget.profile.gradeInt;
    _stream = widget.profile.streamEnum;
  }

  @override
  void dispose() {
    _fullName.dispose();
    _studentPhone.dispose();
    _parentPhone.dispose();
    _address.dispose();
    _rollNumber.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeCtrl = context.watch<ThemeController>();
    final isDark = themeCtrl.isDark(context);
    final streams = AcademicStream.availableForGrade(_grade);
    if (!streams.contains(_stream)) _stream = streams.first;
    final matchedBatch = widget.batches
        .where((b) =>
            b.branchEnum == _branch &&
            b.boardEnum == _board &&
            b.gradeInt == _grade &&
            b.streamEnum == _stream)
        .firstOrNull;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Updates & Profile', style: context.text.headlineLarge),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'About Anadkat Academy',
                  onPressed: widget.onOpenAbout,
                  icon: const Icon(Icons.info_rounded),
                ),
                const ThemeModeIconButton(),
                IconButton(
                  tooltip: 'Sign out',
                  onPressed: widget.onSignOut,
                  icon: const Icon(Icons.logout_rounded),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            FilterChip(
              selected: widget.subTab == 0,
              label: const Text('Exam Updates'),
              onSelected: (_) => widget.onSubTabChange(0),
            ),
            const SizedBox(width: 8),
            FilterChip(
              selected: widget.subTab == 1,
              label: const Text('My Profile'),
              onSelected: (_) => widget.onSubTabChange(1),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (widget.subTab == 0) ...[
          AcademyCard(
            child: SwitchListTile(
              title: Text('Device Exam Notifications',
                  style: context.text.titleSmall),
              subtitle: Text(
                'Get instant alerts for new exam dates, results, and homework.',
                style: context.text.bodySmall,
              ),
              value: widget.profile.alertsEnabled,
              onChanged: widget.onToggleAlerts,
            ),
          ),
          const SizedBox(height: 12),
          if (widget.updates.isEmpty)
            const EmptyStateView(
              title: "You're all caught up",
              subtitle:
                  'Exam schedules, timetable updates, and result alerts will appear live here.',
              icon: Icons.notifications_active_rounded,
            )
          else
            ...widget.updates.map((upd) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AcademyCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          StatusPill(
                            text: upd.categoryEnum.label,
                            color: upd.important
                                ? context.semantic.danger
                                : context.semantic.info,
                            containerColor: upd.important
                                ? context.semantic.dangerContainer
                                : context.semantic.infoContainer,
                          ),
                          Text(
                            AcademyFormat.formatTimestamp(upd.createdAt),
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(upd.title, style: context.text.titleMedium),
                      const SizedBox(height: 4),
                      Text(upd.message, style: context.text.bodySmall),
                      if (upd.examDate.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Exam / Due Date: ${AcademyFormat.formatDisplayDate(upd.examDate)}',
                          style: context.text.labelSmall?.copyWith(
                            color: context.semantic.goldAccent,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ] else ...[
          AcademyCard(
            child: SwitchListTile(
              title: Text('Dark Mode', style: context.text.titleSmall),
              subtitle: Text(
                isDark
                    ? 'Deep petrol teal night theme active'
                    : 'Bright sage & white day theme active',
                style: context.text.bodySmall,
              ),
              value: isDark,
              onChanged: themeCtrl.setDark,
            ),
          ),
          const SizedBox(height: 12),
          AcademyCard(
            onTap: widget.onOpenAbout,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(
                  Icons.info_rounded,
                  size: 22,
                  color: context.semantic.goldAccent,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "About MIT Sir's Anadkat Academy",
                        style: context.text.titleSmall,
                      ),
                      Text(
                        'Founded 2010 • Timings, boards, campus address & contact',
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: context.colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AcademyCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Student Details (All Required)',
                    style: context.text.titleMedium),
                const SizedBox(height: 12),
                TextField(
                  controller: _fullName,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) => setState(() => _error = null),
                  decoration: const InputDecoration(
                    labelText: 'Full Name *',
                    prefixIcon: Icon(Icons.person_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _studentPhone,
                  keyboardType: TextInputType.phone,
                  onChanged: (_) => setState(() => _error = null),
                  decoration: const InputDecoration(
                    labelText: 'Student Mobile Number *',
                    prefixIcon: Icon(Icons.phone_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _parentPhone,
                  keyboardType: TextInputType.phone,
                  onChanged: (_) => setState(() => _error = null),
                  decoration: const InputDecoration(
                    labelText: 'Parent Mobile Number *',
                    prefixIcon: Icon(Icons.phone_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _address,
                  minLines: 2,
                  maxLines: 4,
                  onChanged: (_) => setState(() => _error = null),
                  decoration: const InputDecoration(
                    labelText: 'Full Residential Address *',
                    prefixIcon: Icon(Icons.home_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _rollNumber,
                  decoration: const InputDecoration(labelText: 'Roll Number'),
                ),
                const SizedBox(height: 12),
                Text('Branch *', style: context.text.labelLarge),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: AcademyBranch.values
                        .map(
                          (br) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              selected: _branch == br,
                              label: Text(br.shortLabel),
                              onSelected: (_) => setState(() => _branch = br),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: AcademicBoard.values
                        .map(
                          (b) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              selected: _board == b,
                              label: Text(b.shortLabel),
                              onSelected: (_) => setState(() => _board = b),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(7, (i) => i + 6)
                        .map(
                          (g) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              selected: _grade == g,
                              label: Text('${g}th'),
                              onSelected: (_) => setState(() => _grade = g),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: streams
                        .map(
                          (s) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: FilterChip(
                              selected: _stream == s,
                              label: Text(s.label),
                              onSelected: (_) => setState(() => _stream = s),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                if (matchedBatch != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Batch: ${matchedBatch.name}',
                    style: context.text.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.semantic.goldAccent,
                    ),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  ErrorNoticeCard(message: _error!),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: widget.profileBusy
                        ? null
                        : () {
                            if (_fullName.text.trim().length < 2) {
                              setState(() => _error = 'Enter your full name.');
                              return;
                            }
                            if (!AcademyFormat.isValidPhone(
                                _studentPhone.text)) {
                              setState(() => _error =
                                  'Enter valid 10-digit student mobile.');
                              return;
                            }
                            if (!AcademyFormat.isValidPhone(
                                _parentPhone.text)) {
                              setState(() => _error =
                                  'Enter valid 10-digit parent mobile.');
                              return;
                            }
                            if (_address.text.trim().length < 10) {
                              setState(() => _error =
                                  'Enter full residential address.');
                              return;
                            }
                            setState(() => _error = null);
                            widget.onSaveProfile(
                              fullName: _fullName.text,
                              studentPhone: _studentPhone.text,
                              parentPhone: _parentPhone.text,
                              address: _address.text,
                              board: _board,
                              grade: _grade,
                              stream: _stream,
                              branch: _branch,
                              rollNumber: _rollNumber.text,
                              batchId: matchedBatch?.id ?? '',
                            );
                          },
                    child: widget.profileBusy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save Profile Changes'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SubmitHomeworkPdfDialog extends StatefulWidget {
  const _SubmitHomeworkPdfDialog({
    required this.homework,
    required this.student,
    required this.controller,
  });

  final HomeworkAssignment homework;
  final StudentRecord student;
  final StudentController controller;

  @override
  State<_SubmitHomeworkPdfDialog> createState() =>
      _SubmitHomeworkPdfDialogState();
}

class _SubmitHomeworkPdfDialogState extends State<_SubmitHomeworkPdfDialog> {
  final _externalLink = TextEditingController();
  final _note = TextEditingController();
  PreparedUploadFile? _preparedPdf;
  bool _processing = false;
  String? _error;

  @override
  void dispose() {
    _externalLink.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
      );
      if (file == null) return;
      setState(() {
        _processing = true;
        _error = null;
      });
      final bytes = await file.readAsBytes();
      final prepared = MediaFileHelper.preparePdfBytes(
        bytes: bytes,
        originalName: file.name,
      );
      if (mounted) setState(() => _preparedPdf = prepared);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final busy = widget.controller.busy;
        return AlertDialog(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Submit Homework PDF', style: context.text.headlineSmall),
              Text(widget.homework.title, style: context.text.bodySmall),
            ],
          ),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select your completed homework as a PDF file (max 2 MB for direct upload, or paste a Google Drive PDF link for larger scans).',
                    style: context.text.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _processing ? null : _pickPdf,
                      icon: const Icon(Icons.description_rounded, size: 18),
                      label: Text(
                        _preparedPdf == null
                            ? 'Choose PDF from Device'
                            : 'Change PDF File',
                      ),
                    ),
                  ),
                  if (_processing) ...[
                    const SizedBox(height: 10),
                    const Row(
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 8),
                        Text('Validating PDF...'),
                      ],
                    ),
                  ] else if (_preparedPdf != null) ...[
                    const SizedBox(height: 10),
                    AttachmentPreviewChip(
                      fileName: _preparedPdf!.fileName,
                      mimeType: _preparedPdf!.mimeType,
                      sizeLabel: AcademyFormat.formatFileSize(
                        _preparedPdf!.sizeBytes,
                      ),
                      subtitle: 'Tap to remove',
                      onTap: () => setState(() => _preparedPdf = null),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: _externalLink,
                    onChanged: (_) => setState(() => _error = null),
                    decoration: const InputDecoration(
                      labelText: 'Or Paste Drive PDF Link',
                      prefixIcon: Icon(Icons.attach_file_rounded),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _note,
                    minLines: 2,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Note for Teacher (Optional)',
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    ErrorNoticeCard(message: _error!),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: (busy || _processing)
                  ? null
                  : () {
                      if (_preparedPdf == null &&
                          _externalLink.text.trim().isEmpty) {
                        setState(() => _error =
                            'Please select a PDF file or provide a Drive PDF link.');
                        return;
                      }
                      widget.controller.submitPdfHomework(
                        homework: widget.homework,
                        student: widget.student,
                        pdfFile: _preparedPdf,
                        externalLinkUrl: _externalLink.text,
                        studentNote: _note.text,
                        onSuccess: () {
                          if (context.mounted) Navigator.of(context).pop();
                        },
                      );
                    },
              child: busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Submit PDF'),
            ),
          ],
        );
      },
    );
  }
}

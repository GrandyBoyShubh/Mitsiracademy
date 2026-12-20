import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/academy_models.dart';
import '../providers/academy_providers.dart';
import '../theme/academy_colors.dart';
import '../theme/academy_theme.dart';
import '../utils/media_file_helper.dart';
import '../widgets/academy_components.dart';
import 'about_academy_screen.dart';
import 'teacher_dialogs.dart';

enum _TeacherTab {
  analytics('Analytics', Icons.analytics_rounded),
  attendance('Attendance', Icons.event_available_rounded),
  fees('Fees & List', Icons.groups_rounded),
  hub('HW & Exams', Icons.assignment_rounded);

  const _TeacherTab(this.label, this.icon);
  final String label;
  final IconData icon;
}

class TeacherPortal extends StatefulWidget {
  const TeacherPortal({
    super.key,
    required this.profile,
    required this.isMainAdmin,
    required this.controller,
    required this.onSignOut,
  });

  final UserProfile profile;
  final bool isMainAdmin;
  final TeacherController controller;
  final VoidCallback onSignOut;

  @override
  State<TeacherPortal> createState() => _TeacherPortalState();
}

class _TeacherPortalState extends State<TeacherPortal> {
  _TeacherTab _activeTab = _TeacherTab.analytics;
  int _hubSubTab = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerMessage);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerMessage);
    super.dispose();
  }

  void _onControllerMessage() {
    final msg = widget.controller.message;
    if (msg != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      widget.controller.clearMessage();
    }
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        return LayoutBuilder(
          builder: (context, constraints) {
            final useRail = constraints.maxWidth >= 700;
            final body = Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: switch (_activeTab) {
                  _TeacherTab.analytics => _TeacherAnalyticsTab(
                      profile: widget.profile,
                      isMainAdmin: widget.isMainAdmin,
                      controller: ctrl,
                      onEnrollStudent: () => showAddStudentDialog(context, ctrl),
                      onOpenStudent: (s) => showStudentDetailAndFeeDialog(
                        context,
                        controller: ctrl,
                        studentId: s.id,
                      ),
                      onOpenAbout: () => showAboutAcademyScreen(context),
                      onSignOut: widget.onSignOut,
                    ),
                  _TeacherTab.attendance => _TeacherAttendanceTab(
                      controller: ctrl,
                    ),
                  _TeacherTab.fees => _TeacherFeesAndStudentsTab(
                      controller: ctrl,
                      onSelectStudent: (s) => showStudentDetailAndFeeDialog(
                        context,
                        controller: ctrl,
                        studentId: s.id,
                      ),
                      onAddStudent: () => showAddStudentDialog(context, ctrl),
                    ),
                  _TeacherTab.hub => _TeacherHubTab(
                      subTab: _hubSubTab,
                      onSubTabChange: (i) => setState(() => _hubSubTab = i),
                      controller: ctrl,
                      onCreateHomework: () => showCreateHomeworkDialog(
                        context,
                        controller: ctrl,
                        authorName: widget.profile.displayName,
                      ),
                      onReviewHomework: (hw) => showReviewSubmissionsDialog(
                        context,
                        controller: ctrl,
                        homework: hw,
                      ),
                      onOpenHomeworkAttachment: _openHomeworkAttachment,
                      onPublishResults: () => showPublishTestResultsDialog(
                        context,
                        controller: ctrl,
                        authorName: widget.profile.displayName,
                      ),
                      onPostUpdate: () => showPostExamUpdateDialog(
                        context,
                        controller: ctrl,
                        authorName: widget.profile.displayName,
                      ),
                    ),
                },
              ),
            );

            return Scaffold(
              body: SafeArea(
                child: useRail
                    ? Row(
                        children: [
                          NavigationRail(
                            selectedIndex: _activeTab.index,
                            onDestinationSelected: (i) => setState(
                              () => _activeTab = _TeacherTab.values[i],
                            ),
                            labelType: NavigationRailLabelType.all,
                            destinations: _TeacherTab.values
                                .map(
                                  (t) => NavigationRailDestination(
                                    icon: Icon(t.icon),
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
                      onDestinationSelected: (i) => setState(
                        () => _activeTab = _TeacherTab.values[i],
                      ),
                      destinations: _TeacherTab.values
                          .map(
                            (t) => NavigationDestination(
                              icon: Icon(t.icon),
                              label: t.label,
                            ),
                          )
                          .toList(),
                    ),
              floatingActionButton: switch (_activeTab) {
                _TeacherTab.fees => FloatingActionButton(
                    key: const Key('fab_add_student'),
                    onPressed: () => showAddStudentDialog(context, ctrl),
                    child: const Icon(Icons.add_rounded),
                  ),
                _TeacherTab.hub => FloatingActionButton(
                    key: const Key('fab_teacher_hub'),
                    onPressed: () {
                      if (_hubSubTab == 0) {
                        showCreateHomeworkDialog(
                          context,
                          controller: ctrl,
                          authorName: widget.profile.displayName,
                        );
                      } else if (_hubSubTab == 1) {
                        showPublishTestResultsDialog(
                          context,
                          controller: ctrl,
                          authorName: widget.profile.displayName,
                        );
                      } else {
                        showPostExamUpdateDialog(
                          context,
                          controller: ctrl,
                          authorName: widget.profile.displayName,
                        );
                      }
                    },
                    child: const Icon(Icons.add_rounded),
                  ),
                _ => null,
              },
            );
          },
        );
      },
    );
  }
}

class _TeacherAnalyticsTab extends StatefulWidget {
  const _TeacherAnalyticsTab({
    required this.profile,
    required this.isMainAdmin,
    required this.controller,
    required this.onEnrollStudent,
    required this.onOpenStudent,
    required this.onOpenAbout,
    required this.onSignOut,
  });

  final UserProfile profile;
  final bool isMainAdmin;
  final TeacherController controller;
  final VoidCallback onEnrollStudent;
  final ValueChanged<StudentRecord> onOpenStudent;
  final VoidCallback onOpenAbout;
  final VoidCallback onSignOut;

  @override
  State<_TeacherAnalyticsTab> createState() => _TeacherAnalyticsTabState();
}

class _TeacherAnalyticsTabState extends State<_TeacherAnalyticsTab> {
  AcademyBranch? _branchFilter;
  AcademicBoard? _boardFilter;

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final teacherRequests = ctrl.teacherRequestsState.valueOrNull ?? const [];
    final batches = ctrl.batchesState.valueOrNull ?? const [];
    final students = ctrl.studentsState.valueOrNull ?? const [];
    final results = ctrl.resultsState.valueOrNull ?? const [];
    final submissions = ctrl.submissionsState.valueOrNull ?? const [];
    final loading = ctrl.studentsState.isLoading;
    final errorMsg = ctrl.studentsState.errorOrNull;

    final branchStudents = _branchFilter == null
        ? students
        : students.where((s) => s.branchEnum == _branchFilter).toList();
    final branchStudentIds = branchStudents.map((s) => s.id).toSet();
    final filteredStudents = _boardFilter == null
        ? branchStudents
        : branchStudents.where((s) => s.boardEnum == _boardFilter).toList();
    final filteredResults = results.where((res) {
      final branchOk = _branchFilter == null ||
          branchStudentIds.contains(res.studentId) ||
          res.batchId.endsWith('_${_branchFilter!.raw.toLowerCase()}');
      final boardOk = _boardFilter == null || res.boardEnum == _boardFilter;
      return branchOk && boardOk;
    }).toList();

    final totalExpected =
        filteredStudents.fold<int>(0, (acc, s) => acc + s.totalAnnualFee);
    final totalPaid =
        filteredStudents.fold<int>(0, (acc, s) => acc + s.paidFee);
    final totalPending =
        (totalExpected - totalPaid) < 0 ? 0 : totalExpected - totalPaid;
    final pendingReviews = submissions
        .where((s) => s.statusEnum == SubmissionStatus.submitted)
        .length;
    final avgScore = filteredResults.isEmpty
        ? 0
        : (filteredResults.map((r) => r.percentage).reduce((a, b) => a + b) /
                filteredResults.length)
            .round();

    final boardChartData = AcademicBoard.values.map((board) {
      final bResults =
          filteredResults.where((r) => r.boardEnum == board).toList();
      final bStudents =
          branchStudents.where((s) => s.boardEnum == board).toList();
      double metric = 0;
      if (bResults.isNotEmpty) {
        metric = bResults.map((r) => r.percentage).reduce((a, b) => a + b) /
            bResults.length;
      } else if (bStudents.isNotEmpty) {
        metric = bStudents
                .map((s) => s.attendancePercent.toDouble())
                .reduce((a, b) => a + b) /
            bStudents.length;
      }
      final color = switch (board) {
        AcademicBoard.cbse => context.semantic.info,
        AcademicBoard.icseIsc => context.semantic.goldAccent,
        AcademicBoard.gseb => context.semantic.success,
        AcademicBoard.ib => context.colors.primary,
      };
      return BarChartDatum(label: board.shortLabel, value: metric, color: color);
    }).toList();

    final attentionStudents = filteredStudents
        .where((s) =>
            (s.attendanceTotal > 0 && s.attendancePercent < 75) ||
            s.pendingFee > 0)
        .take(5)
        .toList();

    final hasBranchBatches = AcademyBranch.values.every(
      (br) => batches.any((b) => b.id.endsWith('_${br.raw.toLowerCase()}')),
    );

    final otherTeachers =
        teacherRequests.where((t) => t.uid != widget.profile.uid).toList();
    final pendingTeachers = otherTeachers
        .where((t) => t.roleStatusEnum == RoleStatus.pending)
        .toList();
    final approvedTeachers = otherTeachers
        .where((t) => t.roleStatusEnum == RoleStatus.approved)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AcademyHeroBanner(
          eyebrow: widget.isMainAdmin
              ? 'Main Admin • Faculty Portal'
              : 'Admin / Faculty Portal',
          title:
              'Welcome, ${widget.profile.displayName.isNotEmpty ? widget.profile.displayName : 'Faculty'}',
          subtitle:
              '${batches.length} batches • ${students.length} students across Grades 6–12',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'About Anadkat Academy',
                onPressed: widget.onOpenAbout,
                icon: const Icon(Icons.info_rounded, color: Colors.white),
              ),
              const ThemeModeIconButton(color: Colors.white),
              IconButton(
                tooltip: 'Sign out',
                onPressed: widget.onSignOut,
                icon: const Icon(Icons.logout_rounded, color: Colors.white),
              ),
            ],
          ),
        ),
        if (widget.isMainAdmin) ...[
          const SizedBox(height: 14),
          _MainAdminApprovalCard(
            pendingTeachers: pendingTeachers,
            approvedTeachers: approvedTeachers,
            busy: ctrl.busy,
            onApprove: (t) => ctrl.updateTeacherStatus(
              t.uid,
              t.displayName.isNotEmpty ? t.displayName : 'Teacher',
              RoleStatus.approved,
            ),
            onReject: (t) => ctrl.updateTeacherStatus(
              t.uid,
              t.displayName.isNotEmpty ? t.displayName : 'Teacher',
              RoleStatus.rejected,
            ),
          ),
        ],
        if (errorMsg != null) ...[
          const SizedBox(height: 14),
          ErrorNoticeCard(message: errorMsg),
        ],
        if (loading) ...[
          const SizedBox(height: 14),
          const LoadingCenter(),
        ],
        if (!hasBranchBatches && !loading) ...[
          const SizedBox(height: 14),
          AcademyCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  batches.isEmpty
                      ? 'Initialize Academy Batches'
                      : 'Load Branch-Specific Batches',
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Load 57 separate Grades 6–12 batches across GGC, Gota & New Ranip (CBSE, ICSE/ISC, GSEB incl. 11th & 12th, and IB).',
                  style: context.text.bodySmall,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: ctrl.busy ? null : ctrl.seedDefaultBatches,
                  icon: const Icon(Icons.school_rounded, size: 18),
                  label: const Text('Load Branch Batches (GGC • Gota • New Ranip)'),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  selected: _branchFilter == null,
                  label: const Text('All Branches'),
                  onSelected: (_) => setState(() => _branchFilter = null),
                ),
              ),
              ...AcademyBranch.values.map(
                (b) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: _branchFilter == b,
                    label: Text(b.shortLabel),
                    onSelected: (_) => setState(() => _branchFilter = b),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  selected: _boardFilter == null,
                  label: const Text('All Boards'),
                  onSelected: (_) => setState(() => _boardFilter = null),
                ),
              ),
              ...AcademicBoard.values.map(
                (b) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: _boardFilter == b,
                    label: Text(b.shortLabel),
                    onSelected: (_) => setState(() => _boardFilter = b),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: KpiMetricCard(
                label: 'Students',
                value: '${filteredStudents.length}',
                caption: 'Avg Score $avgScore%',
                icon: Icons.groups_rounded,
                accent: context.semantic.info,
                accentContainer: context.semantic.infoContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: KpiMetricCard(
                label: 'HW Reviews',
                value: '$pendingReviews',
                caption: 'Pending PDF check',
                icon: Icons.pending_actions_rounded,
                accent: context.semantic.goldAccent,
                accentContainer: context.semantic.goldContainer,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: KpiMetricCard(
                label: 'Collected',
                value: AcademyFormat.formatInr(totalPaid),
                caption: 'Annual tuition',
                icon: Icons.check_circle_rounded,
                accent: context.semantic.success,
                accentContainer: context.semantic.successContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: KpiMetricCard(
                label: 'Pending Dues',
                value: AcademyFormat.formatInr(totalPending),
                caption: 'Balance to collect',
                icon: Icons.payments_rounded,
                accent: context.semantic.danger,
                accentContainer: context.semantic.dangerContainer,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AcademyCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tuition Fee Collection Progress',
                  style: context.text.titleMedium),
              const SizedBox(height: 10),
              FeeCollectionProgressBar(
                  collected: totalPaid, total: totalExpected),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${AcademyFormat.formatInr(totalPaid)} collected',
                    style: context.text.bodySmall
                        ?.copyWith(color: context.semantic.success),
                  ),
                  Text(
                    'Target ${AcademyFormat.formatInr(totalExpected)}',
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AcademyCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Board-wise Performance', style: context.text.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Shows average test score % (or attendance % before tests are published).',
                style: context.text.bodySmall,
              ),
              const SizedBox(height: 12),
              BarComparisonChart(data: boardChartData),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (students.isEmpty && !loading)
          EmptyStateView(
            title: 'No students enrolled yet',
            subtitle:
                'Enroll students from Fees & List or wait for students to register.',
            icon: Icons.groups_rounded,
            actionLabel: 'Enroll First Student',
            onAction: widget.onEnrollStudent,
          )
        else if (attentionStudents.isNotEmpty) ...[
          Text('Needs Attention', style: context.text.titleMedium),
          const SizedBox(height: 10),
          ...attentionStudents.map((student) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AcademyCard(
                onTap: () => widget.onOpenStudent(student),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: context.semantic.warningContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        color: context.semantic.warning,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(student.fullName,
                              style: context.text.titleSmall),
                          Text(
                            '${student.branchEnum.shortLabel} • ${student.boardEnum.shortLabel} ${student.gradeInt}th • Att ${student.attendancePercent}% • Due ${AcademyFormat.formatInr(student.pendingFee)}',
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _MainAdminApprovalCard extends StatelessWidget {
  const _MainAdminApprovalCard({
    required this.pendingTeachers,
    required this.approvedTeachers,
    required this.busy,
    required this.onApprove,
    required this.onReject,
  });

  final List<UserProfile> pendingTeachers;
  final List<UserProfile> approvedTeachers;
  final bool busy;
  final ValueChanged<UserProfile> onApprove;
  final ValueChanged<UserProfile> onReject;

  @override
  Widget build(BuildContext context) {
    return AcademyCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: context.semantic.goldContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.admin_panel_settings_rounded,
                  size: 20,
                  color: context.semantic.goldAccent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Teacher Access Requests',
                        style: context.text.titleMedium),
                    Text(
                      '${pendingTeachers.length} pending • ${approvedTeachers.length} approved faculty',
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              if (pendingTeachers.isNotEmpty)
                StatusPill(
                  text: '${pendingTeachers.length} NEW',
                  color: context.semantic.warning,
                  containerColor: context.semantic.warningContainer,
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (pendingTeachers.isEmpty && approvedTeachers.isEmpty)
            Text(
              'No faculty access requests yet. Any new teacher who signs in will be held here until you approve them.',
              style: context.text.bodySmall,
            ),
          ...pendingTeachers.map((teacher) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    context.semantic.warningContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    teacher.displayName.isNotEmpty
                        ? teacher.displayName
                        : 'Faculty Applicant',
                    style: context.text.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (teacher.email.isNotEmpty)
                    Text(
                      AcademyFormat.formatAccountLabel(teacher.email),
                      style: context.text.bodySmall,
                    ),
                  if (teacher.subjects.isNotEmpty)
                    Text('Subjects: ${teacher.subjects}',
                        style: context.text.bodySmall),
                  Text(
                    'Branch: ${teacher.branchEnum.shortLabel}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.semantic.goldAccent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: context.semantic.success,
                          ),
                          onPressed: busy ? null : () => onApprove(teacher),
                          icon: const Icon(Icons.check_circle_rounded, size: 18),
                          label: const Text('Approve'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: context.semantic.danger,
                          ),
                          onPressed: busy ? null : () => onReject(teacher),
                          icon: const Icon(Icons.close_rounded, size: 18),
                          label: const Text('Decline'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          if (approvedTeachers.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Approved Faculty', style: context.text.labelLarge),
            const SizedBox(height: 8),
            ...approvedTeachers.map((teacher) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color:
                      context.colors.surfaceContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            teacher.displayName.isNotEmpty
                                ? teacher.displayName
                                : 'Faculty Member',
                            style: context.text.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          if (teacher.email.isNotEmpty)
                            Text(
                              AcademyFormat.formatAccountLabel(teacher.email),
                              style: context.text.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.semantic.danger,
                      ),
                      onPressed: busy ? null : () => onReject(teacher),
                      child: const Text('Revoke'),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _TeacherAttendanceTab extends StatefulWidget {
  const _TeacherAttendanceTab({required this.controller});
  final TeacherController controller;

  @override
  State<_TeacherAttendanceTab> createState() => _TeacherAttendanceTabState();
}

class _TeacherAttendanceTabState extends State<_TeacherAttendanceTab> {
  AcademyBranch? _selectedBranch;
  AcademicBoard? _selectedBoard;
  String _dateIso = AcademyFormat.todayIso();
  final _subjectCtrl = TextEditingController(text: 'General Session');
  final Map<String, AttendanceStatus> _draftMarks = {};

  @override
  void dispose() {
    _subjectCtrl.dispose();
    super.dispose();
  }

  String _batchKey(List<AcademyBatch> batches) {
    if (_selectedBranch != null && _selectedBoard != null) {
      return batches
              .where((b) =>
                  b.branchEnum == _selectedBranch &&
                  b.boardEnum == _selectedBoard)
              .firstOrNull
              ?.id ??
          '${_selectedBoard!.raw}_${_selectedBranch!.raw.toLowerCase()}';
    }
    if (_selectedBranch != null) {
      return 'branch_${_selectedBranch!.raw.toLowerCase()}';
    }
    if (_selectedBoard != null) {
      return batches
              .where((b) => b.boardEnum == _selectedBoard)
              .firstOrNull
              ?.id ??
          'board_${_selectedBoard!.raw}';
    }
    return 'all_batches';
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final batches = ctrl.batchesState.valueOrNull ?? const [];
    final students = ctrl.studentsState.valueOrNull ?? const [];
    final attendance = ctrl.attendanceState.valueOrNull ?? const [];

    final filtered = students.where((s) {
      final branchOk =
          _selectedBranch == null || s.branchEnum == _selectedBranch;
      final boardOk = _selectedBoard == null || s.boardEnum == _selectedBoard;
      return branchOk && boardOk;
    }).toList();

    for (final s in filtered) {
      final saved = attendance
          .where((a) => a.studentId == s.id && a.date == _dateIso)
          .firstOrNull;
      if (saved != null && !_draftMarks.containsKey('${s.id}_$_dateIso')) {
        _draftMarks['${s.id}_$_dateIso'] = saved.statusEnum;
      }
    }

    AttendanceStatus statusFor(String id) =>
        _draftMarks['${id}_$_dateIso'] ?? AttendanceStatus.present;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Attendance Tracker', style: context.text.headlineLarge),
        const SizedBox(height: 4),
        Text(
          'Tap P / A / L for each student and save.',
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
                    onPressed: () => setState(
                      () => _dateIso = AcademyFormat.shiftIsoDate(_dateIso, -1),
                    ),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Column(
                    children: [
                      Text(
                        AcademyFormat.formatDisplayDate(_dateIso),
                        style: context.text.titleMedium,
                      ),
                      Text(_dateIso, style: context.text.labelSmall),
                    ],
                  ),
                  IconButton(
                    onPressed: () => setState(
                      () => _dateIso = AcademyFormat.shiftIsoDate(_dateIso, 1),
                    ),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _subjectCtrl,
                decoration:
                    const InputDecoration(labelText: 'Lecture / Subject'),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        selected: _selectedBranch == null,
                        label: const Text('All Branches'),
                        onSelected: (_) =>
                            setState(() => _selectedBranch = null),
                      ),
                    ),
                    ...AcademyBranch.values.map(
                      (br) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          selected: _selectedBranch == br,
                          label: Text(br.shortLabel),
                          onSelected: (_) =>
                              setState(() => _selectedBranch = br),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: FilterChip(
                        selected: _selectedBoard == null,
                        label: const Text('All Boards'),
                        onSelected: (_) =>
                            setState(() => _selectedBoard = null),
                      ),
                    ),
                    ...AcademicBoard.values.map(
                      (b) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          selected: _selectedBoard == b,
                          label: Text(b.shortLabel),
                          onSelected: (_) =>
                              setState(() => _selectedBoard = b),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() {
                        for (final s in filtered) {
                          _draftMarks['${s.id}_$_dateIso'] =
                              AttendanceStatus.present;
                        }
                      }),
                      child: const Text('Mark All Present'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: (ctrl.busy || filtered.isEmpty)
                          ? null
                          : () {
                              final marks = filtered
                                  .map((s) => (s, statusFor(s.id)))
                                  .toList();
                              ctrl.saveAttendance(
                                batchId: _batchKey(batches),
                                date: _dateIso,
                                subject: _subjectCtrl.text,
                                marks: marks,
                              );
                            },
                      child: Text('Save (${filtered.length})'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const EmptyStateView(
            title: 'No students in this filter',
            subtitle: 'Enroll students or switch the board filter above.',
            icon: Icons.event_available_rounded,
          )
        else
          ...filtered.map((student) {
            final current = statusFor(student.id);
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
                          Text(student.fullName,
                              style: context.text.titleSmall),
                          Text(
                            '${student.branchEnum.shortLabel} • ${student.boardEnum.shortLabel} ${student.gradeInt}th • Overall ${student.attendancePercent}%',
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      children: AttendanceStatus.values.map((st) {
                        final selected = current == st;
                        final activeColor = switch (st) {
                          AttendanceStatus.present => context.semantic.success,
                          AttendanceStatus.absent => context.semantic.danger,
                          AttendanceStatus.late => context.semantic.warning,
                        };
                        return Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Material(
                            color: selected
                                ? activeColor
                                : context.colors.surfaceContainer,
                            borderRadius: BorderRadius.circular(10),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => setState(
                                () => _draftMarks['${student.id}_$_dateIso'] =
                                    st,
                              ),
                              child: SizedBox(
                                width: 40,
                                height: 40,
                                child: Center(
                                  child: Text(
                                    st.shortLabel,
                                    style: context.text.labelLarge?.copyWith(
                                      color: selected
                                          ? Colors.white
                                          : context.colors.onSurfaceVariant,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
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

class _TeacherFeesAndStudentsTab extends StatefulWidget {
  const _TeacherFeesAndStudentsTab({
    required this.controller,
    required this.onSelectStudent,
    required this.onAddStudent,
  });

  final TeacherController controller;
  final ValueChanged<StudentRecord> onSelectStudent;
  final VoidCallback onAddStudent;

  @override
  State<_TeacherFeesAndStudentsTab> createState() =>
      _TeacherFeesAndStudentsTabState();
}

class _TeacherFeesAndStudentsTabState
    extends State<_TeacherFeesAndStudentsTab> {
  final _search = TextEditingController();
  AcademyBranch? _branchFilter;
  FeeStatus? _feeFilter;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final students = widget.controller.studentsState.valueOrNull ?? const [];
    final branchScoped = _branchFilter == null
        ? students
        : students.where((s) => s.branchEnum == _branchFilter).toList();
    final q = _search.text.trim().toLowerCase();
    final filtered = branchScoped.where((s) {
      final matchesQuery = q.isEmpty ||
          s.fullName.toLowerCase().contains(q) ||
          s.studentPhone.contains(q) ||
          s.parentPhone.contains(q) ||
          s.rollNumber.toLowerCase().contains(q) ||
          s.branchEnum.shortLabel.toLowerCase().contains(q);
      final matchesFee = _feeFilter == null || s.feeStatusEnum == _feeFilter;
      return matchesQuery && matchesFee;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: [
        Text('Students & Fees', style: context.text.headlineLarge),
        const SizedBox(height: 4),
        Text(
          'Tap any student to view mobile, parent phone, address & record payments.',
          style: context.text.bodySmall,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Search name, roll no., phone, branch',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  selected: _branchFilter == null,
                  label: const Text('All Branches'),
                  onSelected: (_) => setState(() => _branchFilter = null),
                ),
              ),
              ...AcademyBranch.values.map(
                (br) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: _branchFilter == br,
                    label: Text(br.shortLabel),
                    onSelected: (_) => setState(() => _branchFilter = br),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  selected: _feeFilter == null,
                  label: Text('All (${branchScoped.length})'),
                  onSelected: (_) => setState(() => _feeFilter = null),
                ),
              ),
              ...FeeStatus.values.map((st) {
                final count =
                    branchScoped.where((s) => s.feeStatusEnum == st).length;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: _feeFilter == st,
                    label: Text('${st.label} ($count)'),
                    onSelected: (_) => setState(() => _feeFilter = st),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          EmptyStateView(
            title: 'No matching students',
            subtitle: 'Enroll a student or clear your search filter.',
            icon: Icons.groups_rounded,
            actionLabel: 'Enroll Student',
            onAction: widget.onAddStudent,
          )
        else
          ...filtered.map((student) {
            final (pillColor, pillBg) = switch (student.feeStatusEnum) {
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
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AcademyCard(
                onTap: () => widget.onSelectStudent(student),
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
                              Text(student.fullName,
                                  style: context.text.titleMedium),
                              Text(
                                AcademyFormat.batchDisplayLabel(
                                      board: student.boardEnum,
                                      grade: student.gradeInt,
                                      stream: student.streamEnum,
                                      branch: student.branchEnum,
                                    ) +
                                    (student.rollNumber.isNotEmpty
                                        ? ' • #${student.rollNumber}'
                                        : ''),
                                style: context.text.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        StatusPill(
                          text: student.feeStatusEnum.label,
                          color: pillColor,
                          containerColor: pillBg,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Student: ${student.studentPhone} • Parent: ${student.parentPhone}',
                      style: context.text.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Paid ${AcademyFormat.formatInr(student.paidFee)}',
                          style: context.text.labelMedium
                              ?.copyWith(color: context.semantic.success),
                        ),
                        Text(
                          'Due ${AcademyFormat.formatInr(student.pendingFee)}',
                          style: context.text.labelMedium?.copyWith(
                            color: student.pendingFee > 0
                                ? context.semantic.danger
                                : context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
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

class _TeacherHubTab extends StatelessWidget {
  const _TeacherHubTab({
    required this.subTab,
    required this.onSubTabChange,
    required this.controller,
    required this.onCreateHomework,
    required this.onReviewHomework,
    required this.onOpenHomeworkAttachment,
    required this.onPublishResults,
    required this.onPostUpdate,
  });

  final int subTab;
  final ValueChanged<int> onSubTabChange;
  final TeacherController controller;
  final VoidCallback onCreateHomework;
  final ValueChanged<HomeworkAssignment> onReviewHomework;
  final ValueChanged<HomeworkAssignment> onOpenHomeworkAttachment;
  final VoidCallback onPublishResults;
  final VoidCallback onPostUpdate;

  @override
  Widget build(BuildContext context) {
    final homeworkList =
        (controller.homeworkState.valueOrNull ?? const []).toList()
          ..sort((a, b) =>
              (b.createdAt?.seconds ?? 0).compareTo(a.createdAt?.seconds ?? 0));
    final submissions = controller.submissionsState.valueOrNull ?? const [];
    final results = (controller.resultsState.valueOrNull ?? const []).toList()
      ..sort((a, b) => b.examDate.compareTo(a.examDate));
    final updates = (controller.updatesState.valueOrNull ?? const []).toList()
      ..sort((a, b) =>
          (b.createdAt?.seconds ?? 0).compareTo(a.createdAt?.seconds ?? 0));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: [
        Text('Homework & Exam Hub', style: context.text.headlineLarge),
        const SizedBox(height: 10),
        Row(
          children: ['Homework', 'Tests', 'Updates']
              .asMap()
              .entries
              .map(
                (e) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: subTab == e.key,
                    label: Text(e.value),
                    onSelected: (_) => onSubTabChange(e.key),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
        if (subTab == 0) ...[
          if (homeworkList.isEmpty)
            EmptyStateView(
              title: 'No homework posted yet',
              subtitle:
                  'Upload worksheet photos or PDFs and ask students to submit PDFs from home.',
              icon: Icons.assignment_rounded,
              actionLabel: 'Send Homework',
              onAction: onCreateHomework,
            )
          else
            ...homeworkList.map((hw) {
              final hwSubs =
                  submissions.where((s) => s.homeworkId == hw.id).length;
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
                                  '${hw.subject} • ${AcademyFormat.batchDisplayLabel(board: hw.boardEnum, grade: hw.gradeInt, stream: hw.streamEnum)} • Due ${AcademyFormat.formatDisplayDate(hw.dueDate)}',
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
                          onTap: () => onOpenHomeworkAttachment(hw),
                        ),
                      ],
                      if (hw.externalLinkUrl.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: () => launchUrl(
                            Uri.parse(hw.externalLinkUrl),
                            mode: LaunchMode.externalApplication,
                          ),
                          child: const Text('Open Attached Link'),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$hwSubs PDF submission(s)',
                            style: context.text.labelMedium
                                ?.copyWith(color: context.semantic.goldAccent),
                          ),
                          FilledButton(
                            onPressed: () => onReviewHomework(hw),
                            child: const Text('Review PDFs'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ] else if (subTab == 1) ...[
          if (results.isEmpty)
            EmptyStateView(
              title: 'No test results published',
              subtitle:
                  'Enter student marks to calculate grades and populate analytics charts.',
              icon: Icons.analytics_rounded,
              actionLabel: 'Publish Marks',
              onAction: onPublishResults,
            )
          else
            ...results.map((res) {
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
                              '${res.testTitle} • ${res.studentName}',
                              style: context.text.titleSmall,
                            ),
                            Text(
                              '${res.subject} • ${AcademyFormat.formatDisplayDate(res.examDate)}',
                              style: context.text.bodySmall,
                            ),
                            if (res.remarks.isNotEmpty)
                              Text('Remark: ${res.remarks}',
                                  style: context.text.bodySmall),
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
        ] else ...[
          if (updates.isEmpty)
            EmptyStateView(
              title: 'No exam updates sent yet',
              subtitle:
                  'Broadcast exam schedules or timetable changes to push instant alerts to students.',
              icon: Icons.campaign_rounded,
              actionLabel: 'Post Update',
              onAction: onPostUpdate,
            )
          else
            ...updates.map((upd) {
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
                      const SizedBox(height: 6),
                      Text(
                        'Target: ${upd.targetBoard} • ${upd.targetGradeInt == 0 ? 'All Classes' : 'Class ${upd.targetGradeInt}'}',
                        style: context.text.labelSmall,
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ],
    );
  }
}

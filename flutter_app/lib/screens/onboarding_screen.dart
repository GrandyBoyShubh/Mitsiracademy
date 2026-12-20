import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/academy_models.dart';
import '../theme/academy_colors.dart';
import '../theme/academy_theme.dart';
import '../widgets/academy_components.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.defaultDisplayName,
    this.isMainAdmin = false,
    required this.batches,
    required this.busy,
    this.errorMessage,
    required this.onSaveTeacher,
    required this.onSaveStudent,
    required this.onSignOut,
  });

  final String defaultDisplayName;
  final bool isMainAdmin;
  final List<AcademyBatch> batches;
  final bool busy;
  final String? errorMessage;
  final void Function(
    String name,
    String phone,
    String subjects,
    AcademyBranch branch,
  ) onSaveTeacher;
  final void Function({
    required String fullName,
    required String studentPhone,
    required String parentPhone,
    required String parentName,
    required String address,
    required AcademicBoard board,
    required int grade,
    required AcademicStream stream,
    required AcademyBranch branch,
    required String rollNumber,
    required String batchId,
  }) onSaveStudent;
  final VoidCallback onSignOut;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  UserRole _role = UserRole.student;
  AcademyBranch _branch = AcademyBranch.ggc;
  AcademicBoard _board = AcademicBoard.cbse;
  int _grade = 10;
  AcademicStream _stream = AcademicStream.foundation;

  late final TextEditingController _fullName;
  final _teacherPhone = TextEditingController();
  final _teacherSubjects =
      TextEditingController(text: 'Mathematics, Physics, Science');
  final _studentPhone = TextEditingController();
  final _parentPhone = TextEditingController();
  final _parentName = TextEditingController();
  final _address = TextEditingController();
  final _rollNumber = TextEditingController();

  String? _validationError;

  @override
  void initState() {
    super.initState();
    _fullName = TextEditingController(text: widget.defaultDisplayName);
  }

  @override
  void dispose() {
    _fullName.dispose();
    _teacherPhone.dispose();
    _teacherSubjects.dispose();
    _studentPhone.dispose();
    _parentPhone.dispose();
    _parentName.dispose();
    _address.dispose();
    _rollNumber.dispose();
    super.dispose();
  }

  AcademyBatch? _matchingBatch() {
    for (final b in widget.batches) {
      if (b.branchEnum == _branch &&
          b.boardEnum == _board &&
          b.gradeInt == _grade &&
          b.streamEnum == _stream) {
        return b;
      }
    }
    return null;
  }

  void _submit() {
    final name = _fullName.text.trim();
    if (name.length < 2) {
      setState(() => _validationError = 'Please enter your full name.');
      return;
    }
    if (_role == UserRole.teacher) {
      setState(() => _validationError = null);
      widget.onSaveTeacher(
        name,
        _teacherPhone.text.trim(),
        _teacherSubjects.text.trim(),
        _branch,
      );
      return;
    }

    if (!AcademyFormat.isValidPhone(_studentPhone.text)) {
      setState(
        () => _validationError =
            'Please enter a valid 10-digit student mobile number.',
      );
      return;
    }
    if (!AcademyFormat.isValidPhone(_parentPhone.text)) {
      setState(
        () => _validationError =
            'Please enter a valid 10-digit parent mobile number.',
      );
      return;
    }
    if (_address.text.trim().length < 10) {
      setState(
        () => _validationError = 'Please enter your complete residential address.',
      );
      return;
    }
    setState(() => _validationError = null);
    widget.onSaveStudent(
      fullName: name,
      studentPhone: _studentPhone.text,
      parentPhone: _parentPhone.text,
      parentName: _parentName.text,
      address: _address.text,
      board: _board,
      grade: _grade,
      stream: _stream,
      branch: _branch,
      rollNumber: _rollNumber.text,
      batchId: _matchingBatch()?.id ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final streams = AcademicStream.availableForGrade(_grade);
    if (!streams.contains(_stream)) {
      _stream = streams.first;
    }
    final match = _matchingBatch();
    final shownError = _validationError ?? widget.errorMessage;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AcademyHeroBanner(
                    eyebrow: 'Welcome to Anadkat Academy',
                    title: 'Complete Your Profile',
                    subtitle:
                        'Select your portal to unlock role-specific academic tools.',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const ThemeModeIconButton(color: Colors.white),
                        IconButton(
                          tooltip: 'Sign out',
                          onPressed: widget.onSignOut,
                          icon: const Icon(
                            Icons.logout_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Choose Your Portal', style: context.text.titleMedium),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _RoleSelectionCard(
                          key: const Key('role_student_card'),
                          title: 'Student / Parent',
                          subtitle: 'Attendance, homework PDF & results',
                          icon: Icons.school_rounded,
                          selected: _role == UserRole.student,
                          onTap: () => setState(() {
                            _role = UserRole.student;
                            _validationError = null;
                          }),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _RoleSelectionCard(
                          key: const Key('role_teacher_card'),
                          title: 'Admin / Teacher',
                          subtitle: 'Analytics, attendance, fees & HW',
                          icon: Icons.supervisor_account_rounded,
                          selected: _role == UserRole.teacher,
                          onTap: () => setState(() {
                            _role = UserRole.teacher;
                            _validationError = null;
                          }),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  AcademyCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _role == UserRole.student
                              ? 'Mandatory Student Information'
                              : 'Faculty Profile Details',
                          style: context.text.titleMedium,
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _fullName,
                          textCapitalization: TextCapitalization.words,
                          onChanged: (_) =>
                              setState(() => _validationError = null),
                          decoration: const InputDecoration(
                            labelText: 'Full Name *',
                            prefixIcon: Icon(Icons.person_rounded),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text('Branch *', style: context.text.labelLarge),
                        const SizedBox(height: 6),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: AcademyBranch.values.map((b) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  selected: _branch == b,
                                  label: Text(b.shortLabel),
                                  onSelected: (_) =>
                                      setState(() => _branch = b),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_branch.label} • ${_branch.badgeLabel}',
                          style: context.text.bodySmall,
                        ),
                        const SizedBox(height: 14),

                        if (_role == UserRole.teacher) ...[
                          TextField(
                            controller: _teacherPhone,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'Mobile Number',
                              prefixIcon: Icon(Icons.phone_rounded),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _teacherSubjects,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Subjects Taught',
                              hintText: 'e.g. Maths, Physics, Accountancy',
                            ),
                          ),
                          if (!widget.isMainAdmin) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: context.semantic.warningContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.shield_rounded,
                                    size: 18,
                                    color: context.semantic.warning,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Teacher Dashboard access requires approval from the Main Admin (${AcademyFormat.mainAdminEmail}).',
                                      style: context.text.bodySmall?.copyWith(
                                        color: context.colors.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ] else ...[
                          TextField(
                            controller: _studentPhone,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9+ ]'),
                              ),
                            ],
                            onChanged: (_) =>
                                setState(() => _validationError = null),
                            decoration: const InputDecoration(
                              labelText: 'Student Mobile Number *',
                              hintText: '10-digit mobile number',
                              prefixIcon: Icon(Icons.phone_rounded),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _parentPhone,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9+ ]'),
                              ),
                            ],
                            onChanged: (_) =>
                                setState(() => _validationError = null),
                            decoration: const InputDecoration(
                              labelText: 'Parent Mobile Number *',
                              hintText: '10-digit parent mobile number',
                              prefixIcon: Icon(Icons.phone_rounded),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _parentName,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Parent / Guardian Name',
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _address,
                            minLines: 2,
                            maxLines: 4,
                            textCapitalization: TextCapitalization.sentences,
                            onChanged: (_) =>
                                setState(() => _validationError = null),
                            decoration: const InputDecoration(
                              labelText: 'Full Residential Address *',
                              hintText:
                                  'Flat/House No., Society, Area, Ahmedabad - PIN',
                              prefixIcon: Icon(Icons.home_rounded),
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _rollNumber,
                            decoration: const InputDecoration(
                              labelText: 'Academy Roll Number (if assigned)',
                              prefixIcon: Icon(Icons.badge_rounded),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text('Board *', style: context.text.labelLarge),
                          const SizedBox(height: 6),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: AcademicBoard.values.map((b) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    selected: _board == b,
                                    label: Text(b.label),
                                    onSelected: (_) =>
                                        setState(() => _board = b),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Class / Grade (6th to 12th) *',
                            style: context.text.labelLarge,
                          ),
                          const SizedBox(height: 6),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: List.generate(7, (idx) => idx + 6)
                                  .map((g) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    selected: _grade == g,
                                    label: Text('${g}th'),
                                    onSelected: (_) =>
                                        setState(() => _grade = g),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text('Stream *', style: context.text.labelLarge),
                          const SizedBox(height: 6),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: streams.map((s) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    selected: _stream == s,
                                    label: Text(s.label),
                                    onSelected: (_) =>
                                        setState(() => _stream = s),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: match != null
                                  ? context.semantic.goldContainer
                                  : context.colors.surfaceContainer
                                      .withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              match != null
                                  ? 'Auto-matched batch: ${match.name}'
                                  : 'Planned batch: ${AcademyFormat.batchDisplayLabel(board: _board, grade: _grade, stream: _stream, branch: _branch)}',
                              style: context.text.bodySmall?.copyWith(
                                color: match != null
                                    ? context.semantic.goldAccent
                                    : context.colors.onSurfaceVariant,
                                fontWeight: match != null
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ],

                        if (shownError != null) ...[
                          const SizedBox(height: 14),
                          ErrorNoticeCard(message: shownError),
                        ],
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: FilledButton(
                            key: const Key('complete_onboarding_button'),
                            onPressed: widget.busy ? null : _submit,
                            child: widget.busy
                                ? SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: context.colors.onPrimary,
                                    ),
                                  )
                                : Text(
                                    _role == UserRole.teacher
                                        ? (widget.isMainAdmin
                                            ? 'Enter Admin / Teacher Portal'
                                            : 'Submit Teacher Access Request')
                                        : 'Complete Registration & Enter Portal',
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleSelectionCard extends StatelessWidget {
  const _RoleSelectionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor =
        selected ? context.semantic.goldAccent : context.semantic.cardBorder;
    final bgColor = selected
        ? context.semantic.goldContainer.withValues(alpha: 0.65)
        : context.colors.surface;
    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: borderColor, width: selected ? 2 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: selected
                          ? context.semantic.goldAccent
                          : context.colors.surfaceContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      size: 20,
                      color: selected
                          ? Colors.white
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (selected)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 20,
                      color: context.semantic.goldAccent,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: context.text.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: context.text.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

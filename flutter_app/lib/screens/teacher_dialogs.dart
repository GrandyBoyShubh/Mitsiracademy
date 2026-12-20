import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/academy_models.dart';
import '../providers/academy_providers.dart';
import '../theme/academy_colors.dart';
import '../utils/media_file_helper.dart';
import '../widgets/academy_components.dart';

Future<void> showAddStudentDialog(
  BuildContext context,
  TeacherController controller,
) {
  return showDialog<void>(
    context: context,
    builder: (_) => _AddStudentDialog(controller: controller),
  );
}

class _AddStudentDialog extends StatefulWidget {
  const _AddStudentDialog({required this.controller});
  final TeacherController controller;

  @override
  State<_AddStudentDialog> createState() => _AddStudentDialogState();
}

class _AddStudentDialogState extends State<_AddStudentDialog> {
  final _name = TextEditingController();
  final _roll = TextEditingController();
  final _studentPhone = TextEditingController();
  final _parentPhone = TextEditingController();
  final _parentName = TextEditingController();
  final _address = TextEditingController();
  final _fee = TextEditingController(text: '36000');

  AcademyBranch _branch = AcademyBranch.ggc;
  AcademicBoard _board = AcademicBoard.cbse;
  int _grade = 10;
  AcademicStream _stream = AcademicStream.foundation;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _roll.dispose();
    _studentPhone.dispose();
    _parentPhone.dispose();
    _parentName.dispose();
    _address.dispose();
    _fee.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final streams = AcademicStream.availableForGrade(_grade);
    if (!streams.contains(_stream)) _stream = streams.first;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final batches = widget.controller.batchesState.valueOrNull ?? const [];
        final matchedBatch = batches
            .where((b) =>
                b.branchEnum == _branch &&
                b.boardEnum == _board &&
                b.gradeInt == _grade &&
                b.streamEnum == _stream)
            .firstOrNull;
        final busy = widget.controller.busy;

        return AlertDialog(
          title: Text('Enroll New Student', style: context.text.headlineSmall),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => setState(() => _error = null),
                    decoration: const InputDecoration(labelText: 'Full Name *'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _roll,
                    decoration: const InputDecoration(labelText: 'Roll Number'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _studentPhone,
                    keyboardType: TextInputType.phone,
                    onChanged: (_) => setState(() => _error = null),
                    decoration:
                        const InputDecoration(labelText: 'Student Mobile *'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _parentPhone,
                    keyboardType: TextInputType.phone,
                    onChanged: (_) => setState(() => _error = null),
                    decoration:
                        const InputDecoration(labelText: 'Parent Mobile *'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _parentName,
                    decoration: const InputDecoration(labelText: 'Parent Name'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _address,
                    minLines: 2,
                    maxLines: 3,
                    onChanged: (_) => setState(() => _error = null),
                    decoration:
                        const InputDecoration(labelText: 'Full Address *'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _fee,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration:
                        const InputDecoration(labelText: 'Annual Fee (₹)'),
                  ),
                  const SizedBox(height: 12),
                  Text('Branch *', style: context.text.labelMedium),
                  const SizedBox(height: 4),
                  _ChipRow<AcademyBranch>(
                    items: AcademyBranch.values,
                    selected: _branch,
                    labelBuilder: (b) => b.shortLabel,
                    onSelected: (b) => setState(() => _branch = b),
                  ),
                  const SizedBox(height: 8),
                  Text('Board', style: context.text.labelMedium),
                  const SizedBox(height: 4),
                  _ChipRow<AcademicBoard>(
                    items: AcademicBoard.values,
                    selected: _board,
                    labelBuilder: (b) => b.shortLabel,
                    onSelected: (b) => setState(() => _board = b),
                  ),
                  const SizedBox(height: 8),
                  Text('Class / Grade', style: context.text.labelMedium),
                  const SizedBox(height: 4),
                  _ChipRow<int>(
                    items: const [6, 7, 8, 9, 10, 11, 12],
                    selected: _grade,
                    labelBuilder: (g) => '${g}th',
                    onSelected: (g) => setState(() => _grade = g),
                  ),
                  const SizedBox(height: 8),
                  Text('Stream', style: context.text.labelMedium),
                  const SizedBox(height: 4),
                  _ChipRow<AcademicStream>(
                    items: streams,
                    selected: _stream,
                    labelBuilder: (s) => s.label,
                    onSelected: (s) => setState(() => _stream = s),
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
              onPressed: busy
                  ? null
                  : () {
                      if (_name.text.trim().length < 2) {
                        setState(() => _error = 'Enter student full name.');
                        return;
                      }
                      if (!AcademyFormat.isValidPhone(_studentPhone.text)) {
                        setState(() =>
                            _error = 'Valid 10-digit student mobile required.');
                        return;
                      }
                      if (!AcademyFormat.isValidPhone(_parentPhone.text)) {
                        setState(() =>
                            _error = 'Valid 10-digit parent mobile required.');
                        return;
                      }
                      if (_address.text.trim().length < 10) {
                        setState(
                            () => _error = 'Enter full residential address.');
                        return;
                      }
                      widget.controller.addStudent(
                        fullName: _name.text,
                        rollNumber: _roll.text,
                        board: _board,
                        grade: _grade,
                        stream: _stream,
                        branch: _branch,
                        batchId: matchedBatch?.id ?? '',
                        studentPhone: _studentPhone.text,
                        parentName: _parentName.text,
                        parentPhone: _parentPhone.text,
                        address: _address.text,
                        totalAnnualFee: int.tryParse(_fee.text) ?? 0,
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
                  : const Text('Enroll'),
            ),
          ],
        );
      },
    );
  }
}

Future<void> showStudentDetailAndFeeDialog(
  BuildContext context, {
  required TeacherController controller,
  required String studentId,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _StudentDetailAndFeeDialog(
      controller: controller,
      studentId: studentId,
    ),
  );
}

class _StudentDetailAndFeeDialog extends StatefulWidget {
  const _StudentDetailAndFeeDialog({
    required this.controller,
    required this.studentId,
  });

  final TeacherController controller;
  final String studentId;

  @override
  State<_StudentDetailAndFeeDialog> createState() =>
      _StudentDetailAndFeeDialogState();
}

class _StudentDetailAndFeeDialogState
    extends State<_StudentDetailAndFeeDialog> {
  final _amount = TextEditingController();
  late final TextEditingController _installmentLabel;
  final _notes = TextEditingController();
  late final TextEditingController _annualFee;
  PaymentMode _mode = PaymentMode.upi;
  String? _error;

  @override
  void initState() {
    super.initState();
    final payments = (widget.controller.feePaymentsState.valueOrNull ?? const [])
        .where((p) => p.studentId == widget.studentId)
        .toList();
    final student = (widget.controller.studentsState.valueOrNull ?? const [])
        .where((s) => s.id == widget.studentId)
        .firstOrNull;
    _installmentLabel =
        TextEditingController(text: 'Installment ${payments.length + 1}');
    _annualFee = TextEditingController(
      text: (student?.totalAnnualFee ?? 0).toString(),
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    _installmentLabel.dispose();
    _notes.dispose();
    _annualFee.dispose();
    super.dispose();
  }

  Future<void> _callNumber(String phone) async {
    try {
      await launchUrl(
        Uri.parse('tel:$phone'),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Dialer unavailable')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final student = (widget.controller.studentsState.valueOrNull ?? const [])
            .where((s) => s.id == widget.studentId)
            .firstOrNull;
        if (student == null) {
          return AlertDialog(
            content: const Text('Student record not found.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        }
        final payments =
            (widget.controller.feePaymentsState.valueOrNull ?? const [])
                .where((p) => p.studentId == student.id)
                .toList();
        final busy = widget.controller.busy;

        return AlertDialog(
          title: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(student.fullName, style: context.text.headlineSmall),
                    Text(
                      AcademyFormat.batchDisplayLabel(
                            board: student.boardEnum,
                            grade: student.gradeInt,
                            stream: student.streamEnum,
                            branch: student.branchEnum,
                          ) +
                          (student.rollNumber.isNotEmpty
                              ? ' • Roll ${student.rollNumber}'
                              : ''),
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainer
                          .withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Student Contact Profile',
                            style: context.text.labelLarge),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Student Mobile',
                                      style: context.text.bodySmall),
                                  Text(student.studentPhone,
                                      style: context.text.titleSmall),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _callNumber(student.studentPhone),
                              icon: Icon(Icons.call_rounded,
                                  color: context.semantic.success),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    student.parentName.isNotEmpty
                                        ? 'Parent (${student.parentName})'
                                        : 'Parent Mobile',
                                    style: context.text.bodySmall,
                                  ),
                                  Text(student.parentPhone,
                                      style: context.text.titleSmall),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _callNumber(student.parentPhone),
                              icon: Icon(Icons.call_rounded,
                                  color: context.semantic.goldAccent),
                            ),
                          ],
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.home_rounded,
                                size: 18,
                                color: context.colors.onSurfaceVariant),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Text(student.address,
                                    style: context.text.bodySmall)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Paid', style: context.text.bodySmall),
                            Text(
                              AcademyFormat.formatInr(student.paidFee),
                              style: context.text.titleMedium
                                  ?.copyWith(color: context.semantic.success),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Pending', style: context.text.bodySmall),
                            Text(
                              AcademyFormat.formatInr(student.pendingFee),
                              style: context.text.titleMedium
                                  ?.copyWith(color: context.semantic.danger),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _annualFee,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Total Annual Fee (₹)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: busy
                            ? null
                            : () => widget.controller.updateAnnualFee(
                                  student.id,
                                  int.tryParse(_annualFee.text) ?? 0,
                                ),
                        child: const Text('Set'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 12),
                  Text('Record New Payment',
                      style: context.text.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _amount,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() => _error = null),
                    decoration: const InputDecoration(
                      labelText: 'Amount Paid (₹) *',
                      prefixIcon: Icon(Icons.payments_rounded),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _installmentLabel,
                    decoration: const InputDecoration(
                      labelText: 'Installment / Term Label *',
                    ),
                  ),
                  const SizedBox(height: 8),
                  _ChipRow<PaymentMode>(
                    items: PaymentMode.values,
                    selected: _mode,
                    labelBuilder: (m) => m.label,
                    onSelected: (m) => setState(() => _mode = m),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _notes,
                    decoration:
                        const InputDecoration(labelText: 'Notes (Optional)'),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    ErrorNoticeCard(message: _error!),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: busy
                          ? null
                          : () {
                              final amt = int.tryParse(_amount.text) ?? 0;
                              if (amt <= 0) {
                                setState(() => _error =
                                    'Enter a valid payment amount greater than ₹0.');
                                return;
                              }
                              if (_installmentLabel.text.trim().isEmpty) {
                                setState(() =>
                                    _error = 'Enter an installment label.');
                                return;
                              }
                              setState(() => _error = null);
                              widget.controller.recordPayment(
                                student: student,
                                amountInr: amt,
                                paymentMode: _mode,
                                installmentLabel: _installmentLabel.text,
                                notes: _notes.text,
                                onSuccess: () {
                                  _amount.clear();
                                  _notes.clear();
                                },
                              );
                            },
                      child: const Text('Record Payment & Generate Receipt'),
                    ),
                  ),
                  if (payments.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Divider(),
                    const SizedBox(height: 10),
                    Text('Receipt History (${payments.length})',
                        style: context.text.labelLarge),
                    const SizedBox(height: 8),
                    ...payments.map((p) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.installmentLabel,
                                    style: context.text.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: context.colors.onSurface,
                                    ),
                                  ),
                                  Text(
                                    '${p.receiptNumber} • ${p.paymentModeEnum.label} • ${AcademyFormat.formatTimestamp(p.paidAt)}',
                                    style: context.text.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              AcademyFormat.formatInr(p.amountInr),
                              style: context.text.titleSmall?.copyWith(
                                color: context.semantic.success,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }
}

Future<void> showCreateHomeworkDialog(
  BuildContext context, {
  required TeacherController controller,
  required String authorName,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _CreateHomeworkDialog(
      controller: controller,
      authorName: authorName,
    ),
  );
}

class _CreateHomeworkDialog extends StatefulWidget {
  const _CreateHomeworkDialog({
    required this.controller,
    required this.authorName,
  });

  final TeacherController controller;
  final String authorName;

  @override
  State<_CreateHomeworkDialog> createState() => _CreateHomeworkDialogState();
}

class _CreateHomeworkDialogState extends State<_CreateHomeworkDialog> {
  final _title = TextEditingController();
  final _subject = TextEditingController(text: 'Mathematics');
  final _instructions = TextEditingController();
  final _dueDate = TextEditingController(text: AcademyFormat.todayIso());
  final _externalLink = TextEditingController();

  AcademyBranch _branch = AcademyBranch.ggc;
  AcademicBoard _board = AcademicBoard.cbse;
  int _grade = 10;
  AcademicStream _stream = AcademicStream.foundation;
  SubmissionType _submissionType = SubmissionType.homePdfRequired;

  PreparedUploadFile? _preparedFile;
  bool _processing = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _subject.dispose();
    _instructions.dispose();
    _dueDate.dispose();
    _externalLink.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;
      setState(() {
        _processing = true;
        _error = null;
      });
      final bytes = await picked.readAsBytes();
      final prepared = await MediaFileHelper.prepareImageBytes(
        rawBytes: bytes,
        originalName: picked.name,
      );
      if (mounted) {
        setState(() => _preparedFile = prepared);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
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
      if (mounted) setState(() => _preparedFile = prepared);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final streams = AcademicStream.availableForGrade(_grade);
    if (!streams.contains(_stream)) _stream = streams.first;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final batches = widget.controller.batchesState.valueOrNull ?? const [];
        final matchedBatch = batches
            .where((b) =>
                b.branchEnum == _branch &&
                b.boardEnum == _board &&
                b.gradeInt == _grade &&
                b.streamEnum == _stream)
            .firstOrNull;
        final busy = widget.controller.busy;

        return AlertDialog(
          title:
              Text('Send Homework & Media', style: context.text.headlineSmall),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _title,
                    onChanged: (_) => setState(() => _error = null),
                    decoration:
                        const InputDecoration(labelText: 'Homework Title *'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _subject,
                    onChanged: (_) => setState(() => _error = null),
                    decoration: const InputDecoration(labelText: 'Subject *'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _instructions,
                    minLines: 2,
                    maxLines: 4,
                    onChanged: (_) => setState(() => _error = null),
                    decoration:
                        const InputDecoration(labelText: 'Instructions *'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _dueDate,
                    onChanged: (_) => setState(() => _error = null),
                    decoration: const InputDecoration(
                      labelText: 'Due Date (YYYY-MM-DD) *',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Branch / Board / Grade / Stream',
                      style: context.text.labelMedium),
                  const SizedBox(height: 4),
                  _ChipRow<AcademyBranch>(
                    items: AcademyBranch.values,
                    selected: _branch,
                    labelBuilder: (b) => b.shortLabel,
                    onSelected: (b) => setState(() => _branch = b),
                  ),
                  _ChipRow<AcademicBoard>(
                    items: AcademicBoard.values,
                    selected: _board,
                    labelBuilder: (b) => b.shortLabel,
                    onSelected: (b) => setState(() => _board = b),
                  ),
                  _ChipRow<int>(
                    items: const [6, 7, 8, 9, 10, 11, 12],
                    selected: _grade,
                    labelBuilder: (g) => '${g}th',
                    onSelected: (g) => setState(() => _grade = g),
                  ),
                  _ChipRow<AcademicStream>(
                    items: streams,
                    selected: _stream,
                    labelBuilder: (s) => s.label,
                    onSelected: (s) => setState(() => _stream = s),
                  ),
                  const SizedBox(height: 8),
                  Text('Student Submission Rule',
                      style: context.text.labelMedium),
                  const SizedBox(height: 4),
                  _ChipRow<SubmissionType>(
                    items: SubmissionType.values,
                    selected: _submissionType,
                    labelBuilder: (t) => t.label,
                    onSelected: (t) => setState(() => _submissionType = t),
                  ),
                  const SizedBox(height: 10),
                  Text('Attach Worksheet Photo or PDF (Max 2 MB)',
                      style: context.text.labelMedium),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _processing ? null : _pickPhoto,
                          icon: const Icon(Icons.image_rounded, size: 18),
                          label: const Text('Photo'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _processing ? null : _pickPdf,
                          icon: const Icon(Icons.description_rounded, size: 18),
                          label: const Text('PDF'),
                        ),
                      ),
                    ],
                  ),
                  if (_processing) ...[
                    const SizedBox(height: 8),
                    const Row(
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 8),
                        Text('Preparing attachment...'),
                      ],
                    ),
                  ] else if (_preparedFile != null) ...[
                    const SizedBox(height: 8),
                    AttachmentPreviewChip(
                      fileName: _preparedFile!.fileName,
                      mimeType: _preparedFile!.mimeType,
                      sizeLabel: AcademyFormat.formatFileSize(
                        _preparedFile!.sizeBytes,
                      ),
                      subtitle: 'Tap to remove',
                      onTap: () => setState(() => _preparedFile = null),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(
                    controller: _externalLink,
                    decoration: const InputDecoration(
                      labelText: 'Optional Drive / External PDF Link',
                      prefixIcon: Icon(Icons.attach_file_rounded),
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
                      if (_title.text.trim().length < 2) {
                        setState(() => _error = 'Enter homework title.');
                        return;
                      }
                      if (_instructions.text.trim().isEmpty) {
                        setState(() => _error = 'Enter homework instructions.');
                        return;
                      }
                      if (!AcademyFormat.isValidIsoDate(_dueDate.text.trim())) {
                        setState(() => _error = 'Due date must be YYYY-MM-DD.');
                        return;
                      }
                      widget.controller.createHomework(
                        title: _title.text,
                        instructions: _instructions.text,
                        subject: _subject.text,
                        batchId: matchedBatch?.id ?? '',
                        board: _board,
                        grade: _grade,
                        stream: _stream,
                        dueDate: _dueDate.text.trim(),
                        submissionType: _submissionType,
                        attachment: _preparedFile,
                        externalLinkUrl: _externalLink.text,
                        authorName: widget.authorName,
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
                  : const Text('Send Homework'),
            ),
          ],
        );
      },
    );
  }
}

Future<void> showReviewSubmissionsDialog(
  BuildContext context, {
  required TeacherController controller,
  required HomeworkAssignment homework,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _ReviewSubmissionsDialog(
      controller: controller,
      homework: homework,
    ),
  );
}

class _ReviewSubmissionsDialog extends StatefulWidget {
  const _ReviewSubmissionsDialog({
    required this.controller,
    required this.homework,
  });

  final TeacherController controller;
  final HomeworkAssignment homework;

  @override
  State<_ReviewSubmissionsDialog> createState() =>
      _ReviewSubmissionsDialogState();
}

class _ReviewSubmissionsDialogState extends State<_ReviewSubmissionsDialog> {
  final Map<String, TextEditingController> _feedbackControllers = {};

  @override
  void dispose() {
    for (final c in _feedbackControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(HomeworkSubmission sub) =>
      _feedbackControllers.putIfAbsent(
        sub.id,
        () => TextEditingController(text: sub.teacherFeedback),
      );

  Future<void> _openPdf(HomeworkSubmission sub) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Downloading ${sub.fileName}...')),
    );
    try {
      final chunks = await widget.controller.loadSubmissionChunks(sub.id);
      final bytes = MediaFileHelper.decodeChunksToBytes(chunks);
      await MediaFileHelper.openBytesWithSystemViewer(
        bytes: bytes,
        fileName: sub.fileName,
        mimeType: sub.mimeType,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to open PDF submission')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final subs = (widget.controller.submissionsState.valueOrNull ?? const [])
            .where((s) => s.homeworkId == widget.homework.id)
            .toList();
        final busy = widget.controller.busy;

        return AlertDialog(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PDF Submissions', style: context.text.headlineSmall),
              Text(widget.homework.title, style: context.text.bodySmall),
            ],
          ),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: subs.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'No student PDF submissions received yet for this homework.',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: subs.map((sub) {
                        final (statusColor, statusBg) = switch (sub.statusEnum) {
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
                        final fbCtrl = _controllerFor(sub);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border:
                                Border.all(color: context.semantic.cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(sub.studentName,
                                            style: context.text.titleSmall),
                                        Text(
                                          'Submitted ${AcademyFormat.formatTimestamp(sub.submittedAt)}',
                                          style: context.text.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusPill(
                                    text: sub.statusEnum.label,
                                    color: statusColor,
                                    containerColor: statusBg,
                                  ),
                                ],
                              ),
                              if (sub.studentNote.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text('Note: ${sub.studentNote}',
                                    style: context.text.bodySmall),
                              ],
                              if (sub.hasEmbeddedPdf) ...[
                                const SizedBox(height: 8),
                                AttachmentPreviewChip(
                                  fileName: sub.fileName,
                                  mimeType: sub.mimeType,
                                  sizeLabel: AcademyFormat.formatFileSize(
                                    sub.fileSizeBytes,
                                  ),
                                  onTap: () => _openPdf(sub),
                                ),
                              ],
                              if (sub.externalLinkUrl.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                OutlinedButton(
                                  onPressed: () => launchUrl(
                                    Uri.parse(sub.externalLinkUrl),
                                    mode: LaunchMode.externalApplication,
                                  ),
                                  child: const Text('Open External PDF Link'),
                                ),
                              ],
                              const SizedBox(height: 8),
                              TextField(
                                controller: fbCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Teacher Feedback',
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: FilledButton(
                                      style: FilledButton.styleFrom(
                                        backgroundColor:
                                            context.semantic.success,
                                      ),
                                      onPressed: busy
                                          ? null
                                          : () => widget.controller
                                              .reviewSubmission(
                                                submissionId: sub.id,
                                                status:
                                                    SubmissionStatus.reviewed,
                                                feedback: fbCtrl.text,
                                              ),
                                      child: const Text('Reviewed'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: busy
                                          ? null
                                          : () => widget.controller
                                              .reviewSubmission(
                                                submissionId: sub.id,
                                                status: SubmissionStatus
                                                    .needsRevision,
                                                feedback: fbCtrl.text,
                                              ),
                                      child: const Text('Revise'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}

Future<void> showPublishTestResultsDialog(
  BuildContext context, {
  required TeacherController controller,
  required String authorName,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _PublishTestResultsDialog(
      controller: controller,
      authorName: authorName,
    ),
  );
}

class _PublishTestResultsDialog extends StatefulWidget {
  const _PublishTestResultsDialog({
    required this.controller,
    required this.authorName,
  });

  final TeacherController controller;
  final String authorName;

  @override
  State<_PublishTestResultsDialog> createState() =>
      _PublishTestResultsDialogState();
}

class _PublishTestResultsDialogState extends State<_PublishTestResultsDialog> {
  final _title = TextEditingController();
  final _subject = TextEditingController(text: 'Mathematics');
  final _maxMarks = TextEditingController(text: '50');
  final _examDate = TextEditingController(text: AcademyFormat.todayIso());
  final Map<String, TextEditingController> _marksCtrls = {};
  final Map<String, TextEditingController> _remarksCtrls = {};

  AcademyBranch _branch = AcademyBranch.ggc;
  AcademicBoard _board = AcademicBoard.cbse;
  int _grade = 10;
  AcademicStream _stream = AcademicStream.foundation;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _subject.dispose();
    _maxMarks.dispose();
    _examDate.dispose();
    for (final c in _marksCtrls.values) {
      c.dispose();
    }
    for (final c in _remarksCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _marksFor(String id) =>
      _marksCtrls.putIfAbsent(id, TextEditingController.new);

  TextEditingController _remarkFor(String id) =>
      _remarksCtrls.putIfAbsent(id, TextEditingController.new);

  @override
  Widget build(BuildContext context) {
    final streams = AcademicStream.availableForGrade(_grade);
    if (!streams.contains(_stream)) _stream = streams.first;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final students =
            widget.controller.studentsState.valueOrNull ?? const [];
        final batches = widget.controller.batchesState.valueOrNull ?? const [];
        var filtered = students
            .where((s) =>
                s.branchEnum == _branch &&
                s.boardEnum == _board &&
                s.gradeInt == _grade &&
                s.streamEnum == _stream)
            .toList();
        if (filtered.isEmpty) {
          filtered = students.where((s) => s.branchEnum == _branch).toList();
        }
        if (filtered.isEmpty) filtered = students;
        final matchedBatch = batches
            .where((b) =>
                b.branchEnum == _branch &&
                b.boardEnum == _board &&
                b.gradeInt == _grade &&
                b.streamEnum == _stream)
            .firstOrNull;
        final busy = widget.controller.busy;

        return AlertDialog(
          title:
              Text('Publish Test Results', style: context.text.headlineSmall),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _title,
                    onChanged: (_) => setState(() => _error = null),
                    decoration: const InputDecoration(
                      labelText: 'Test Name *',
                      hintText: 'e.g. Unit Test 2',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _subject,
                          decoration:
                              const InputDecoration(labelText: 'Subject'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 88,
                        child: TextField(
                          controller: _maxMarks,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(labelText: 'Max'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _examDate,
                    decoration: const InputDecoration(
                      labelText: 'Exam Date (YYYY-MM-DD)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  _ChipRow<AcademyBranch>(
                    items: AcademyBranch.values,
                    selected: _branch,
                    labelBuilder: (b) => b.shortLabel,
                    onSelected: (b) => setState(() => _branch = b),
                  ),
                  _ChipRow<AcademicBoard>(
                    items: AcademicBoard.values,
                    selected: _board,
                    labelBuilder: (b) => b.shortLabel,
                    onSelected: (b) => setState(() => _board = b),
                  ),
                  _ChipRow<int>(
                    items: const [6, 7, 8, 9, 10, 11, 12],
                    selected: _grade,
                    labelBuilder: (g) => '${g}th',
                    onSelected: (g) => setState(() => _grade = g),
                  ),
                  const SizedBox(height: 10),
                  const Divider(),
                  const SizedBox(height: 10),
                  Text('Enter Marks (Leave blank to skip)',
                      style: context.text.labelMedium),
                  const SizedBox(height: 8),
                  if (filtered.isEmpty)
                    Text('No students enrolled yet.',
                        style: context.text.bodySmall)
                  else
                    ...filtered.map((s) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(s.fullName,
                                      style: context.text.bodyMedium),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 80,
                                  child: TextField(
                                    controller: _marksFor(s.id),
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    decoration:
                                        const InputDecoration(hintText: '0'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _remarkFor(s.id),
                              decoration: const InputDecoration(
                                hintText: 'Optional remark',
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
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
              onPressed: busy
                  ? null
                  : () {
                      final maxVal = double.tryParse(_maxMarks.text) ?? 0;
                      final entries = <(StudentRecord, double, String)>[];
                      for (final s in filtered) {
                        final raw = _marksFor(s.id).text.trim();
                        final score = double.tryParse(raw);
                        if (raw.isNotEmpty && score != null) {
                          entries.add((
                            s,
                            score.clamp(0.0, maxVal),
                            _remarkFor(s.id).text,
                          ));
                        }
                      }
                      if (_title.text.trim().length < 2) {
                        setState(() => _error = 'Enter test name.');
                        return;
                      }
                      if (maxVal <= 0) {
                        setState(() => _error = 'Enter max marks > 0.');
                        return;
                      }
                      if (!AcademyFormat.isValidIsoDate(
                          _examDate.text.trim())) {
                        setState(() => _error = 'Date must be YYYY-MM-DD.');
                        return;
                      }
                      if (entries.isEmpty) {
                        setState(() =>
                            _error = 'Enter marks for at least one student.');
                        return;
                      }
                      widget.controller.publishResults(
                        testTitle: _title.text,
                        subject: _subject.text,
                        batchId: matchedBatch?.id ?? '',
                        board: _board,
                        grade: _grade,
                        stream: _stream,
                        maxMarks: maxVal,
                        examDate: _examDate.text.trim(),
                        entries: entries,
                        authorName: widget.authorName,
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
                  : const Text('Publish'),
            ),
          ],
        );
      },
    );
  }
}

Future<void> showPostExamUpdateDialog(
  BuildContext context, {
  required TeacherController controller,
  required String authorName,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _PostExamUpdateDialog(
      controller: controller,
      authorName: authorName,
    ),
  );
}

class _PostExamUpdateDialog extends StatefulWidget {
  const _PostExamUpdateDialog({
    required this.controller,
    required this.authorName,
  });

  final TeacherController controller;
  final String authorName;

  @override
  State<_PostExamUpdateDialog> createState() => _PostExamUpdateDialogState();
}

class _PostExamUpdateDialogState extends State<_PostExamUpdateDialog> {
  final _title = TextEditingController();
  final _message = TextEditingController();
  final _examDate = TextEditingController(text: AcademyFormat.todayIso());

  UpdateCategory _category = UpdateCategory.examSchedule;
  String _targetBoard = 'ALL';
  int _targetGrade = 0;
  bool _important = true;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _message.dispose();
    _examDate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final busy = widget.controller.busy;
        return AlertDialog(
          title:
              Text('Broadcast Exam Update', style: context.text.headlineSmall),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _title,
                    onChanged: (_) => setState(() => _error = null),
                    decoration: const InputDecoration(labelText: 'Headline *'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _message,
                    minLines: 3,
                    maxLines: 5,
                    onChanged: (_) => setState(() => _error = null),
                    decoration: const InputDecoration(
                      labelText: 'Announcement Message *',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('Category', style: context.text.labelMedium),
                  _ChipRow<UpdateCategory>(
                    items: const [
                      UpdateCategory.examSchedule,
                      UpdateCategory.timetableChange,
                      UpdateCategory.resultPublished,
                      UpdateCategory.general,
                    ],
                    selected: _category,
                    labelBuilder: (c) => c.label,
                    onSelected: (c) => setState(() => _category = c),
                  ),
                  const SizedBox(height: 8),
                  Text('Target Board', style: context.text.labelMedium),
                  _ChipRow<String>(
                    items: ['ALL', ...AcademicBoard.values.map((b) => b.raw)],
                    selected: _targetBoard,
                    labelBuilder: (b) => b == 'ALL'
                        ? 'All Boards'
                        : AcademicBoard.fromRaw(b).shortLabel,
                    onSelected: (b) => setState(() => _targetBoard = b),
                  ),
                  const SizedBox(height: 8),
                  Text('Target Class', style: context.text.labelMedium),
                  _ChipRow<int>(
                    items: const [0, 6, 7, 8, 9, 10, 11, 12],
                    selected: _targetGrade,
                    labelBuilder: (g) => g == 0 ? 'All' : '${g}th',
                    onSelected: (g) => setState(() => _targetGrade = g),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _examDate,
                    decoration: const InputDecoration(
                      labelText: 'Exam Date (Optional YYYY-MM-DD)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mark as Important Alert'),
                    value: _important,
                    onChanged: (v) => setState(() => _important = v),
                  ),
                  if (_error != null) ErrorNoticeCard(message: _error!),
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
              onPressed: busy
                  ? null
                  : () {
                      if (_title.text.trim().length < 2) {
                        setState(() => _error = 'Enter update headline.');
                        return;
                      }
                      if (_message.text.trim().length < 2) {
                        setState(() => _error = 'Enter announcement details.');
                        return;
                      }
                      widget.controller.postUpdate(
                        title: _title.text,
                        messageText: _message.text,
                        category: _category,
                        targetBoard: _targetBoard,
                        targetGrade: _targetGrade,
                        targetStream: 'ALL',
                        batchId: '',
                        examDate: _examDate.text.trim(),
                        authorName: widget.authorName,
                        important: _important,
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
                  : const Text('Broadcast'),
            ),
          ],
        );
      },
    );
  }
}

class _ChipRow<T> extends StatelessWidget {
  const _ChipRow({
    required this.items,
    required this.selected,
    required this.labelBuilder,
    required this.onSelected,
  });

  final List<T> items;
  final T selected;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items.map((item) {
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: FilterChip(
              selected: item == selected,
              label: Text(labelBuilder(item)),
              onSelected: (_) => onSelected(item),
            ),
          );
        }).toList(),
      ),
    );
  }
}

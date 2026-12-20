import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/academy_repository.dart';
import '../data/firestore_error_handler.dart';
import '../models/academy_models.dart';
import '../utils/media_file_helper.dart';

sealed class AsyncState<T> {
  const AsyncState();
}

class AsyncLoading<T> extends AsyncState<T> {
  const AsyncLoading();
}

class AsyncData<T> extends AsyncState<T> {
  const AsyncData(this.data);
  final T data;
}

class AsyncError<T> extends AsyncState<T> {
  const AsyncError(this.message);
  final String message;
}

extension AsyncStateX<T> on AsyncState<T> {
  T? get valueOrNull => this is AsyncData<T> ? (this as AsyncData<T>).data : null;
  String? get errorOrNull =>
      this is AsyncError<T> ? (this as AsyncError<T>).message : null;
  bool get isLoading => this is AsyncLoading<T>;
}

class ProfileController extends ChangeNotifier {
  ProfileController({required this.uid, required this.repository}) {
    _subs.add(
      repository.observeUserProfile(uid).listen(
        (profile) {
          profileState = AsyncData(profile);
          notifyListeners();
        },
        onError: (Object err) {
          profileState = AsyncError(
            extractFirestoreErrorMessage(err, 'Failed to load profile.'),
          );
          notifyListeners();
        },
      ),
    );
    _subs.add(
      repository.observeBatches().listen(
        (batches) {
          batchesState = AsyncData(batches);
          notifyListeners();
        },
        onError: (Object err) {
          batchesState = AsyncError(
            extractFirestoreErrorMessage(err, 'Failed to load batches.'),
          );
          notifyListeners();
        },
      ),
    );
  }

  final String uid;
  final AcademyRepository repository;
  final List<StreamSubscription<dynamic>> _subs = [];

  AsyncState<UserProfile?> profileState = const AsyncLoading();
  AsyncState<List<AcademyBatch>> batchesState = const AsyncLoading();
  bool busy = false;
  String? feedback;

  void clearFeedback() {
    if (feedback != null) {
      feedback = null;
      notifyListeners();
    }
  }

  Future<void> saveTeacher({
    required String fullName,
    required String phone,
    required String subjects,
    AcademyBranch branch = AcademyBranch.ggc,
    required bool isUpdate,
    VoidCallback? onDone,
  }) async {
    busy = true;
    notifyListeners();
    try {
      await repository.saveTeacherProfile(
        fullName: fullName,
        phone: phone,
        subjects: subjects,
        branch: branch,
        isUpdate: isUpdate,
      );
      feedback = isUpdate ? 'Profile updated.' : 'Request submitted.';
      onDone?.call();
    } catch (e) {
      feedback = extractFirestoreErrorMessage(
        e,
        'Could not save teacher profile.',
      );
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> saveStudent({
    required String fullName,
    required String studentPhone,
    required String parentPhone,
    required String parentName,
    required String address,
    required AcademicBoard board,
    required int grade,
    required AcademicStream stream,
    AcademyBranch branch = AcademyBranch.ggc,
    required String rollNumber,
    required String batchId,
    required bool isUpdate,
    VoidCallback? onDone,
  }) async {
    busy = true;
    notifyListeners();
    try {
      await repository.saveStudentProfileAndEnrollment(
        fullName: fullName,
        studentPhone: studentPhone,
        parentPhone: parentPhone,
        parentName: parentName,
        address: address,
        board: board,
        grade: grade,
        stream: stream,
        branch: branch,
        rollNumber: rollNumber,
        batchId: batchId,
        isUpdate: isUpdate,
      );
      feedback = isUpdate ? 'Student profile saved.' : 'Registration complete!';
      onDone?.call();
    } catch (e) {
      feedback = extractFirestoreErrorMessage(
        e,
        'Could not save student profile.',
      );
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> toggleAlerts(bool enabled) async {
    try {
      await repository.updateAlertsEnabled(enabled);
    } catch (e) {
      feedback = extractFirestoreErrorMessage(
        e,
        'Failed to update notification setting.',
      );
      notifyListeners();
    }
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}

class TeacherController extends ChangeNotifier {
  TeacherController({required this.repository, this.isMainAdmin = false}) {
    if (isMainAdmin) {
      _subs.add(
        repository.observeTeacherRequests().listen(
          (v) {
            teacherRequestsState = AsyncData(v);
            notifyListeners();
          },
          onError: (Object e) {
            teacherRequestsState = AsyncError(
              extractFirestoreErrorMessage(
                e,
                'Failed to load teacher access requests.',
              ),
            );
            notifyListeners();
          },
        ),
      );
    } else {
      teacherRequestsState = const AsyncData([]);
    }
    _bind(
      repository.observeBatches(),
      (v) => batchesState = v,
      'Failed to load batches.',
    );
    _bind(
      repository.observeAllStudents(),
      (v) => studentsState = v,
      'Failed to load students.',
    );
    _bind(
      repository.observeAllAttendance(),
      (v) => attendanceState = v,
      'Failed to load attendance.',
    );
    _bind(
      repository.observeAllFeePayments(),
      (v) => feePaymentsState = v,
      'Failed to load fee receipts.',
    );
    _bind(
      repository.observeHomework(),
      (v) => homeworkState = v,
      'Failed to load homework.',
    );
    _bind(
      repository.observeAllSubmissions(),
      (v) => submissionsState = v,
      'Failed to load submissions.',
    );
    _bind(
      repository.observeAllTestResults(),
      (v) => resultsState = v,
      'Failed to load test results.',
    );
    _bind(
      repository.observeExamUpdates(),
      (v) => updatesState = v,
      'Failed to load exam updates.',
    );
  }

  final AcademyRepository repository;
  final bool isMainAdmin;
  final List<StreamSubscription<dynamic>> _subs = [];

  AsyncState<List<UserProfile>> teacherRequestsState = const AsyncLoading();
  AsyncState<List<AcademyBatch>> batchesState = const AsyncLoading();
  AsyncState<List<StudentRecord>> studentsState = const AsyncLoading();
  AsyncState<List<AttendanceRecord>> attendanceState = const AsyncLoading();
  AsyncState<List<FeePayment>> feePaymentsState = const AsyncLoading();
  AsyncState<List<HomeworkAssignment>> homeworkState = const AsyncLoading();
  AsyncState<List<HomeworkSubmission>> submissionsState = const AsyncLoading();
  AsyncState<List<TestResult>> resultsState = const AsyncLoading();
  AsyncState<List<ExamUpdate>> updatesState = const AsyncLoading();

  bool busy = false;
  String? message;

  void _bind<T>(
    Stream<T> stream,
    void Function(AsyncState<T>) assign,
    String fallback,
  ) {
    _subs.add(
      stream.listen(
        (v) {
          assign(AsyncData(v));
          notifyListeners();
        },
        onError: (Object e) {
          assign(AsyncError(extractFirestoreErrorMessage(e, fallback)));
          notifyListeners();
        },
      ),
    );
  }

  void clearMessage() {
    if (message != null) {
      message = null;
      notifyListeners();
    }
  }

  Future<void> _runBusy(Future<String> Function() action, String fallback) async {
    busy = true;
    notifyListeners();
    try {
      message = await action();
    } catch (e) {
      message = extractFirestoreErrorMessage(e, fallback);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> updateTeacherStatus(
    String targetUid,
    String teacherName,
    RoleStatus status,
  ) async {
    if (!isMainAdmin) return;
    await _runBusy(() async {
      await repository.updateTeacherRoleStatus(targetUid, status);
      final label = switch (status) {
        RoleStatus.approved => 'approved',
        RoleStatus.rejected => 'declined',
        RoleStatus.pending => 'moved to pending',
      };
      return '$teacherName $label.';
    }, 'Could not update teacher access.');
  }

  Future<void> seedDefaultBatches() => _runBusy(() async {
        final count = await repository.seedAcademyBatches();
        return 'Loaded $count branch-specific batches across GGC, Gota & New Ranip.';
      }, 'Could not load batches.');

  Future<void> addStudent({
    required String fullName,
    required String rollNumber,
    required AcademicBoard board,
    required int grade,
    required AcademicStream stream,
    AcademyBranch branch = AcademyBranch.ggc,
    required String batchId,
    required String studentPhone,
    required String parentName,
    required String parentPhone,
    required String address,
    required int totalAnnualFee,
    required VoidCallback onSuccess,
  }) =>
      _runBusy(() async {
        await repository.addStudentByTeacher(
          fullName: fullName,
          rollNumber: rollNumber,
          board: board,
          grade: grade,
          stream: stream,
          branch: branch,
          batchId: batchId,
          studentPhone: studentPhone,
          parentName: parentName,
          parentPhone: parentPhone,
          address: address,
          totalAnnualFee: totalAnnualFee,
        );
        onSuccess();
        return 'Student enrolled.';
      }, 'Could not enroll student.');

  Future<void> saveAttendance({
    required String batchId,
    required String date,
    required String subject,
    required List<(StudentRecord, AttendanceStatus)> marks,
  }) =>
      _runBusy(() async {
        await repository.saveAttendanceMarks(
          batchId: batchId,
          date: date,
          subject: subject,
          marks: marks,
        );
        return 'Attendance saved for ${marks.length} students.';
      }, 'Failed to save attendance.');

  Future<void> recordPayment({
    required StudentRecord student,
    required int amountInr,
    required PaymentMode paymentMode,
    required String installmentLabel,
    required String notes,
    VoidCallback? onSuccess,
  }) =>
      _runBusy(() async {
        final receipt = await repository.recordFeePayment(
          student: student,
          amountInr: amountInr,
          paymentMode: paymentMode,
          installmentLabel: installmentLabel,
          notes: notes,
        );
        onSuccess?.call();
        return 'Payment recorded • Receipt $receipt';
      }, 'Failed to record fee payment.');

  Future<void> updateAnnualFee(String studentId, int totalFee) =>
      _runBusy(() async {
        await repository.updateStudentAnnualFee(studentId, totalFee);
        return 'Annual fee updated.';
      }, 'Failed to update annual fee.');

  Future<void> createHomework({
    required String title,
    required String instructions,
    required String subject,
    required String batchId,
    required AcademicBoard board,
    required int grade,
    required AcademicStream stream,
    required String dueDate,
    required SubmissionType submissionType,
    required PreparedUploadFile? attachment,
    required String externalLinkUrl,
    required String authorName,
    required VoidCallback onSuccess,
  }) =>
      _runBusy(() async {
        await repository.createHomework(
          title: title,
          instructions: instructions,
          subject: subject,
          batchId: batchId,
          board: board,
          grade: grade,
          stream: stream,
          dueDate: dueDate,
          submissionType: submissionType,
          attachment: attachment,
          externalLinkUrl: externalLinkUrl,
          authorName: authorName,
        );
        onSuccess();
        return 'Homework sent & students notified!';
      }, 'Failed to send homework.');

  Future<void> reviewSubmission({
    required String submissionId,
    required SubmissionStatus status,
    required String feedback,
  }) =>
      _runBusy(() async {
        await repository.reviewSubmission(
          submissionId: submissionId,
          status: status,
          feedback: feedback,
        );
        return 'Submission marked ${status.label}.';
      }, 'Failed to save review.');

  Future<void> publishResults({
    required String testTitle,
    required String subject,
    required String batchId,
    required AcademicBoard board,
    required int grade,
    required AcademicStream stream,
    required double maxMarks,
    required String examDate,
    required List<(StudentRecord, double, String)> entries,
    required String authorName,
    required VoidCallback onSuccess,
  }) =>
      _runBusy(() async {
        await repository.publishTestResults(
          testTitle: testTitle,
          subject: subject,
          batchId: batchId,
          board: board,
          grade: grade,
          stream: stream,
          maxMarks: maxMarks,
          examDate: examDate,
          entries: entries,
          authorName: authorName,
        );
        onSuccess();
        return 'Results published for ${entries.length} students.';
      }, 'Failed to publish results.');

  Future<void> postUpdate({
    required String title,
    required String messageText,
    required UpdateCategory category,
    required String targetBoard,
    required int targetGrade,
    required String targetStream,
    required String batchId,
    required String examDate,
    required String authorName,
    required bool important,
    required VoidCallback onSuccess,
  }) =>
      _runBusy(() async {
        await repository.postExamUpdate(
          title: title,
          message: messageText,
          category: category,
          targetBoard: targetBoard,
          targetGrade: targetGrade,
          targetStream: targetStream,
          batchId: batchId,
          examDate: examDate,
          authorName: authorName,
          important: important,
        );
        onSuccess();
        return 'Exam update broadcast live!';
      }, 'Failed to post update.');

  Future<List<String>> loadHomeworkChunks(String homeworkId) =>
      repository.downloadHomeworkChunks(homeworkId);

  Future<List<String>> loadSubmissionChunks(String submissionId) =>
      repository.downloadSubmissionChunks(
        submissionId: submissionId,
        isTeacher: true,
      );

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}

class StudentController extends ChangeNotifier {
  StudentController({required this.uid, required this.repository}) {
    _bind(
      repository.observeBatches(),
      (v) => batchesState = v,
      'Failed to load batches.',
    );
    _bind(
      repository.observeOwnStudentRecord(uid),
      (v) => studentRecordState = v,
      'Failed to load student record.',
    );
    _bind(
      repository.observeOwnAttendance(uid),
      (v) => attendanceState = v,
      'Failed to load attendance.',
    );
    _bind(
      repository.observeOwnFeePayments(uid),
      (v) => feePaymentsState = v,
      'Failed to load receipts.',
    );
    _bind(
      repository.observeHomework(),
      (v) => homeworkState = v,
      'Failed to load homework.',
    );
    _bind(
      repository.observeOwnSubmissions(uid),
      (v) => submissionsState = v,
      'Failed to load submissions.',
    );
    _bind(
      repository.observeOwnTestResults(uid),
      (v) => resultsState = v,
      'Failed to load test results.',
    );
    _bind(
      repository.observeExamUpdates(),
      (v) => updatesState = v,
      'Failed to load exam updates.',
    );
  }

  final String uid;
  final AcademyRepository repository;
  final List<StreamSubscription<dynamic>> _subs = [];

  AsyncState<List<AcademyBatch>> batchesState = const AsyncLoading();
  AsyncState<List<StudentRecord>> studentRecordState = const AsyncLoading();
  AsyncState<List<AttendanceRecord>> attendanceState = const AsyncLoading();
  AsyncState<List<FeePayment>> feePaymentsState = const AsyncLoading();
  AsyncState<List<HomeworkAssignment>> homeworkState = const AsyncLoading();
  AsyncState<List<HomeworkSubmission>> submissionsState = const AsyncLoading();
  AsyncState<List<TestResult>> resultsState = const AsyncLoading();
  AsyncState<List<ExamUpdate>> updatesState = const AsyncLoading();

  bool busy = false;
  String? message;

  void _bind<T>(
    Stream<T> stream,
    void Function(AsyncState<T>) assign,
    String fallback,
  ) {
    _subs.add(
      stream.listen(
        (v) {
          assign(AsyncData(v));
          notifyListeners();
        },
        onError: (Object e) {
          assign(AsyncError(extractFirestoreErrorMessage(e, fallback)));
          notifyListeners();
        },
      ),
    );
  }

  void clearMessage() {
    if (message != null) {
      message = null;
      notifyListeners();
    }
  }

  Future<void> submitPdfHomework({
    required HomeworkAssignment homework,
    required StudentRecord student,
    required PreparedUploadFile? pdfFile,
    required String externalLinkUrl,
    required String studentNote,
    required VoidCallback onSuccess,
  }) async {
    busy = true;
    notifyListeners();
    try {
      await repository.submitHomeworkPdf(
        homework: homework,
        student: student,
        pdfFile: pdfFile,
        externalLinkUrl: externalLinkUrl,
        studentNote: studentNote,
      );
      message = 'Homework PDF submitted!';
      onSuccess();
    } catch (e) {
      message = extractFirestoreErrorMessage(
        e,
        'Could not submit homework PDF.',
      );
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<List<String>> loadHomeworkChunks(String homeworkId) =>
      repository.downloadHomeworkChunks(homeworkId);

  Future<List<String>> loadOwnSubmissionChunks(String submissionId) =>
      repository.downloadSubmissionChunks(
        submissionId: submissionId,
        isTeacher: false,
      );

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// --- Enums ---

enum UserRole {
  teacher('TEACHER', 'Admin / Teacher'),
  student('STUDENT', 'Student / Parent');

  const UserRole(this.raw, this.label);
  final String raw;
  final String label;

  static UserRole fromRaw(String? raw) => UserRole.values.firstWhere(
        (e) => e.raw == raw,
        orElse: () => UserRole.student,
      );
}

enum RoleStatus {
  approved('APPROVED', 'Approved'),
  pending('PENDING', 'Pending Approval'),
  rejected('REJECTED', 'Rejected');

  const RoleStatus(this.raw, this.label);
  final String raw;
  final String label;

  static RoleStatus fromRaw(String? raw) => RoleStatus.values.firstWhere(
        (e) => e.raw == raw,
        orElse: () => RoleStatus.pending,
      );
}

enum AcademicBoard {
  cbse('CBSE', 'CBSE', 'CBSE'),
  icseIsc('ICSE_ISC', 'ICSE / ISC', 'ICSE/ISC'),
  gseb('GSEB', 'GSEB', 'GSEB'),
  ib('IB', 'IB', 'IB');

  const AcademicBoard(this.raw, this.label, this.shortLabel);
  final String raw;
  final String label;
  final String shortLabel;

  static AcademicBoard fromRaw(String? raw) => AcademicBoard.values.firstWhere(
        (e) => e.raw == raw,
        orElse: () => AcademicBoard.cbse,
      );
}

enum AcademyBranch {
  ggc(
    raw: 'GGC',
    label: 'GGC (Godrej Garden City)',
    shortLabel: 'GGC',
    badgeLabel: 'Main Hub',
    address:
        'F-39 to F-44, City Square Mall (Above Sales India), Godrej Garden City, Jagatpur, Chandkheda, Ahmedabad, Gujarat – 382470',
    phone: '+91 94289 88464',
    telUri: 'tel:+919428988464',
    timings:
        'Mon–Sat: 11:00 AM – 1:30 PM & 3:00 PM – 8:30 PM • Sun: 11:00 AM – 1:00 PM',
    mapsUrl:
        'https://www.google.com/maps/search/?api=1&query=City+Square+Mall,+Godrej+Garden+City,+Jagatpur,+Chandkheda,+Ahmedabad+382470',
  ),
  gota(
    raw: 'GOTA',
    label: 'Gota Branch',
    shortLabel: 'Gota',
    badgeLabel: 'New S.G. Road',
    address:
        'C-202, Shukan Gold, Near Vandemataram City, New S.G. Road, Gota, Ahmedabad, Gujarat',
    phone: '+91 90336 52262',
    telUri: 'tel:+919033652262',
    timings: 'Mon–Sat: 8:00 AM – 8:00 PM',
    mapsUrl:
        'https://www.google.com/maps/search/?api=1&query=Shukan+Gold,+Near+Vandemataram+City,+New+SG+Road,+Gota,+Ahmedabad',
  ),
  newRanip(
    raw: 'NEW_RANIP',
    label: 'New Ranip Branch',
    shortLabel: 'New Ranip',
    badgeLabel: 'Ahmedabad',
    address: 'New Ranip, Ahmedabad, Gujarat',
    phone: '+91 94289 88464',
    telUri: 'tel:+919428988464',
    timings: 'Call +91 94289 88464 for New Ranip batch timings',
    mapsUrl:
        'https://www.google.com/maps/search/?api=1&query=New+Ranip,+Ahmedabad,+Gujarat',
  );

  const AcademyBranch({
    required this.raw,
    required this.label,
    required this.shortLabel,
    required this.badgeLabel,
    required this.address,
    required this.phone,
    required this.telUri,
    required this.timings,
    required this.mapsUrl,
  });

  final String raw;
  final String label;
  final String shortLabel;
  final String badgeLabel;
  final String address;
  final String phone;
  final String telUri;
  final String timings;
  final String mapsUrl;

  static AcademyBranch fromRaw(String? raw) => AcademyBranch.values.firstWhere(
        (e) => e.raw == raw,
        orElse: () => AcademyBranch.ggc,
      );
}

enum AcademicStream {
  foundation('FOUNDATION', 'Foundation'),
  science('SCIENCE', 'Science'),
  commerce('COMMERCE', 'Commerce'),
  humanities('HUMANITIES', 'Humanities');

  const AcademicStream(this.raw, this.label);
  final String raw;
  final String label;

  static AcademicStream fromRaw(String? raw) =>
      AcademicStream.values.firstWhere(
        (e) => e.raw == raw,
        orElse: () => AcademicStream.foundation,
      );

  static List<AcademicStream> availableForGrade(int grade) =>
      (grade >= 6 && grade <= 10)
          ? const [AcademicStream.foundation]
          : const [
              AcademicStream.science,
              AcademicStream.commerce,
              AcademicStream.humanities,
            ];
}

enum AttendanceStatus {
  present('PRESENT', 'P', 'Present'),
  absent('ABSENT', 'A', 'Absent'),
  late('LATE', 'L', 'Late');

  const AttendanceStatus(this.raw, this.shortLabel, this.label);
  final String raw;
  final String shortLabel;
  final String label;

  static AttendanceStatus fromRaw(String? raw) =>
      AttendanceStatus.values.firstWhere(
        (e) => e.raw == raw,
        orElse: () => AttendanceStatus.present,
      );
}

enum FeeStatus {
  paid('PAID', 'Paid'),
  partial('PARTIAL', 'Partial'),
  pending('PENDING', 'Pending');

  const FeeStatus(this.raw, this.label);
  final String raw;
  final String label;

  static FeeStatus fromRaw(String? raw) => FeeStatus.values.firstWhere(
        (e) => e.raw == raw,
        orElse: () => FeeStatus.pending,
      );
}

enum PaymentMode {
  upi('UPI', 'UPI'),
  cash('CASH', 'Cash'),
  bankTransfer('BANK_TRANSFER', 'Bank Transfer'),
  cheque('CHEQUE', 'Cheque');

  const PaymentMode(this.raw, this.label);
  final String raw;
  final String label;

  static PaymentMode fromRaw(String? raw) => PaymentMode.values.firstWhere(
        (e) => e.raw == raw,
        orElse: () => PaymentMode.upi,
      );
}

enum SubmissionType {
  homePdfRequired('HOME_PDF_REQUIRED', 'PDF Required'),
  optionalPdf('OPTIONAL_PDF', 'Optional PDF'),
  notebookOnly('NOTEBOOK_ONLY', 'Notebook Check');

  const SubmissionType(this.raw, this.label);
  final String raw;
  final String label;

  static SubmissionType fromRaw(String? raw) =>
      SubmissionType.values.firstWhere(
        (e) => e.raw == raw,
        orElse: () => SubmissionType.notebookOnly,
      );
}

enum SubmissionStatus {
  submitted('SUBMITTED', 'Submitted'),
  reviewed('REVIEWED', 'Reviewed'),
  needsRevision('NEEDS_REVISION', 'Needs Revision');

  const SubmissionStatus(this.raw, this.label);
  final String raw;
  final String label;

  static SubmissionStatus fromRaw(String? raw) =>
      SubmissionStatus.values.firstWhere(
        (e) => e.raw == raw,
        orElse: () => SubmissionStatus.submitted,
      );
}

enum UpdateCategory {
  examSchedule('EXAM_SCHEDULE', 'Exam Schedule'),
  resultPublished('RESULT_PUBLISHED', 'Result Published'),
  timetableChange('TIMETABLE_CHANGE', 'Timetable'),
  homeworkPosted('HOMEWORK_POSTED', 'Homework'),
  general('GENERAL', 'Notice');

  const UpdateCategory(this.raw, this.label);
  final String raw;
  final String label;

  static UpdateCategory fromRaw(String? raw) =>
      UpdateCategory.values.firstWhere(
        (e) => e.raw == raw,
        orElse: () => UpdateCategory.general,
      );
}

// --- Parsing helpers ---

int _asInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return fallback;
}

double _asDouble(dynamic value, [double fallback = 0.0]) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return fallback;
}

String _asString(dynamic value, [String fallback = '']) =>
    value is String ? value : fallback;

bool _asBool(dynamic value, [bool fallback = false]) =>
    value is bool ? value : fallback;

Timestamp? _asTimestamp(dynamic value) => value is Timestamp ? value : null;

// --- Models ---

class UserProfile {
  const UserProfile({
    this.id = '',
    this.uid = '',
    this.role = 'STUDENT',
    this.roleStatus = 'PENDING',
    this.displayName = '',
    this.email = '',
    this.studentPhone = '',
    this.parentPhone = '',
    this.address = '',
    this.board = 'CBSE',
    this.grade = 10,
    this.stream = 'FOUNDATION',
    this.branch = 'GGC',
    this.rollNumber = '',
    this.subjects = '',
    this.profileComplete = false,
    this.alertsEnabled = true,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String uid;
  final String role;
  final String roleStatus;
  final String displayName;
  final String email;
  final String studentPhone;
  final String parentPhone;
  final String address;
  final String board;
  final int grade;
  final String stream;
  final String branch;
  final String rollNumber;
  final String subjects;
  final bool profileComplete;
  final bool alertsEnabled;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  UserRole get roleEnum => UserRole.fromRaw(role);
  RoleStatus get roleStatusEnum => RoleStatus.fromRaw(roleStatus);
  AcademicBoard get boardEnum => AcademicBoard.fromRaw(board);
  AcademicStream get streamEnum => AcademicStream.fromRaw(stream);
  AcademyBranch get branchEnum => AcademyBranch.fromRaw(branch);
  int get gradeInt => grade.clamp(6, 12);

  factory UserProfile.fromMap(String id, Map<String, dynamic> data) {
    return UserProfile(
      id: id,
      uid: _asString(data['uid']),
      role: _asString(data['role'], 'STUDENT'),
      roleStatus: _asString(data['roleStatus'], 'PENDING'),
      displayName: _asString(data['displayName']),
      email: _asString(data['email']),
      studentPhone: _asString(data['studentPhone']),
      parentPhone: _asString(data['parentPhone']),
      address: _asString(data['address']),
      board: _asString(data['board'], 'CBSE'),
      grade: _asInt(data['grade'], 10),
      stream: _asString(data['stream'], 'FOUNDATION'),
      branch: _asString(data['branch'], 'GGC'),
      rollNumber: _asString(data['rollNumber']),
      subjects: _asString(data['subjects']),
      profileComplete: _asBool(data['profileComplete']),
      alertsEnabled: _asBool(data['alertsEnabled'], true),
      createdAt: _asTimestamp(data['createdAt']),
      updatedAt: _asTimestamp(data['updatedAt']),
    );
  }
}

class AcademyBatch {
  const AcademyBatch({
    this.id = '',
    this.name = '',
    this.board = 'CBSE',
    this.grade = 10,
    this.stream = 'FOUNDATION',
    this.branch = 'GGC',
    this.schedule = '',
    this.subjects = '',
    this.teacherUid = '',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String board;
  final int grade;
  final String stream;
  final String branch;
  final String schedule;
  final String subjects;
  final String teacherUid;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  AcademicBoard get boardEnum => AcademicBoard.fromRaw(board);
  AcademicStream get streamEnum => AcademicStream.fromRaw(stream);
  AcademyBranch get branchEnum => AcademyBranch.fromRaw(branch);
  int get gradeInt => grade.clamp(6, 12);

  factory AcademyBatch.fromMap(String id, Map<String, dynamic> data) {
    return AcademyBatch(
      id: id,
      name: _asString(data['name']),
      board: _asString(data['board'], 'CBSE'),
      grade: _asInt(data['grade'], 10),
      stream: _asString(data['stream'], 'FOUNDATION'),
      branch: _asString(data['branch'], 'GGC'),
      schedule: _asString(data['schedule']),
      subjects: _asString(data['subjects']),
      teacherUid: _asString(data['teacherUid']),
      createdAt: _asTimestamp(data['createdAt']),
      updatedAt: _asTimestamp(data['updatedAt']),
    );
  }
}

class StudentRecord {
  const StudentRecord({
    this.id = '',
    this.ownerUid = '',
    this.fullName = '',
    this.rollNumber = '',
    this.board = 'CBSE',
    this.grade = 10,
    this.stream = 'FOUNDATION',
    this.branch = 'GGC',
    this.batchId = '',
    this.studentPhone = '',
    this.parentName = '',
    this.parentPhone = '',
    this.address = '',
    this.totalAnnualFee = 0,
    this.paidFee = 0,
    this.feeStatus = 'PENDING',
    this.attendancePresent = 0,
    this.attendanceTotal = 0,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String ownerUid;
  final String fullName;
  final String rollNumber;
  final String board;
  final int grade;
  final String stream;
  final String branch;
  final String batchId;
  final String studentPhone;
  final String parentName;
  final String parentPhone;
  final String address;
  final int totalAnnualFee;
  final int paidFee;
  final String feeStatus;
  final int attendancePresent;
  final int attendanceTotal;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  AcademicBoard get boardEnum => AcademicBoard.fromRaw(board);
  AcademicStream get streamEnum => AcademicStream.fromRaw(stream);
  AcademyBranch get branchEnum => AcademyBranch.fromRaw(branch);
  FeeStatus get feeStatusEnum => FeeStatus.fromRaw(feeStatus);
  int get gradeInt => grade.clamp(6, 12);
  int get pendingFee => (totalAnnualFee - paidFee) < 0 ? 0 : totalAnnualFee - paidFee;
  int get attendancePercent => attendanceTotal <= 0
      ? 0
      : ((attendancePresent / attendanceTotal) * 100.0).round();

  factory StudentRecord.fromMap(String id, Map<String, dynamic> data) {
    return StudentRecord(
      id: id,
      ownerUid: _asString(data['ownerUid']),
      fullName: _asString(data['fullName']),
      rollNumber: _asString(data['rollNumber']),
      board: _asString(data['board'], 'CBSE'),
      grade: _asInt(data['grade'], 10),
      stream: _asString(data['stream'], 'FOUNDATION'),
      branch: _asString(data['branch'], 'GGC'),
      batchId: _asString(data['batchId']),
      studentPhone: _asString(data['studentPhone']),
      parentName: _asString(data['parentName']),
      parentPhone: _asString(data['parentPhone']),
      address: _asString(data['address']),
      totalAnnualFee: _asInt(data['totalAnnualFee']),
      paidFee: _asInt(data['paidFee']),
      feeStatus: _asString(data['feeStatus'], 'PENDING'),
      attendancePresent: _asInt(data['attendancePresent']),
      attendanceTotal: _asInt(data['attendanceTotal']),
      createdAt: _asTimestamp(data['createdAt']),
      updatedAt: _asTimestamp(data['updatedAt']),
    );
  }
}

class AttendanceRecord {
  const AttendanceRecord({
    this.id = '',
    this.batchId = '',
    this.studentId = '',
    this.studentOwnerUid = '',
    this.studentName = '',
    this.rollNumber = '',
    this.date = '',
    this.status = 'PRESENT',
    this.subject = '',
    this.markedByUid = '',
    this.updatedAt,
  });

  final String id;
  final String batchId;
  final String studentId;
  final String studentOwnerUid;
  final String studentName;
  final String rollNumber;
  final String date;
  final String status;
  final String subject;
  final String markedByUid;
  final Timestamp? updatedAt;

  AttendanceStatus get statusEnum => AttendanceStatus.fromRaw(status);

  factory AttendanceRecord.fromMap(String id, Map<String, dynamic> data) {
    return AttendanceRecord(
      id: id,
      batchId: _asString(data['batchId']),
      studentId: _asString(data['studentId']),
      studentOwnerUid: _asString(data['studentOwnerUid']),
      studentName: _asString(data['studentName']),
      rollNumber: _asString(data['rollNumber']),
      date: _asString(data['date']),
      status: _asString(data['status'], 'PRESENT'),
      subject: _asString(data['subject']),
      markedByUid: _asString(data['markedByUid']),
      updatedAt: _asTimestamp(data['updatedAt']),
    );
  }
}

class FeePayment {
  const FeePayment({
    this.id = '',
    this.studentId = '',
    this.studentOwnerUid = '',
    this.studentName = '',
    this.batchId = '',
    this.amountInr = 0,
    this.paymentMode = 'UPI',
    this.installmentLabel = '',
    this.receiptNumber = '',
    this.notes = '',
    this.recordedByUid = '',
    this.paidAt,
  });

  final String id;
  final String studentId;
  final String studentOwnerUid;
  final String studentName;
  final String batchId;
  final int amountInr;
  final String paymentMode;
  final String installmentLabel;
  final String receiptNumber;
  final String notes;
  final String recordedByUid;
  final Timestamp? paidAt;

  PaymentMode get paymentModeEnum => PaymentMode.fromRaw(paymentMode);

  factory FeePayment.fromMap(String id, Map<String, dynamic> data) {
    return FeePayment(
      id: id,
      studentId: _asString(data['studentId']),
      studentOwnerUid: _asString(data['studentOwnerUid']),
      studentName: _asString(data['studentName']),
      batchId: _asString(data['batchId']),
      amountInr: _asInt(data['amountInr']),
      paymentMode: _asString(data['paymentMode'], 'UPI'),
      installmentLabel: _asString(data['installmentLabel']),
      receiptNumber: _asString(data['receiptNumber']),
      notes: _asString(data['notes']),
      recordedByUid: _asString(data['recordedByUid']),
      paidAt: _asTimestamp(data['paidAt']),
    );
  }
}

class HomeworkAssignment {
  const HomeworkAssignment({
    this.id = '',
    this.title = '',
    this.instructions = '',
    this.subject = '',
    this.batchId = '',
    this.board = 'CBSE',
    this.grade = 10,
    this.stream = 'FOUNDATION',
    this.dueDate = '',
    this.submissionType = 'HOME_PDF_REQUIRED',
    this.attachmentName = '',
    this.attachmentMimeType = '',
    this.attachmentSizeBytes = 0,
    this.attachmentChunkCount = 0,
    this.externalLinkUrl = '',
    this.authorUid = '',
    this.authorName = '',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String instructions;
  final String subject;
  final String batchId;
  final String board;
  final int grade;
  final String stream;
  final String dueDate;
  final String submissionType;
  final String attachmentName;
  final String attachmentMimeType;
  final int attachmentSizeBytes;
  final int attachmentChunkCount;
  final String externalLinkUrl;
  final String authorUid;
  final String authorName;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  AcademicBoard get boardEnum => AcademicBoard.fromRaw(board);
  AcademicStream get streamEnum => AcademicStream.fromRaw(stream);
  SubmissionType get submissionTypeEnum =>
      SubmissionType.fromRaw(submissionType);
  bool get hasEmbeddedAttachment =>
      attachmentChunkCount > 0 && attachmentName.trim().isNotEmpty;
  bool get isImageAttachment => attachmentMimeType.startsWith('image/');
  bool get isPdfAttachment => attachmentMimeType == 'application/pdf';
  int get gradeInt => grade.clamp(6, 12);

  factory HomeworkAssignment.fromMap(String id, Map<String, dynamic> data) {
    return HomeworkAssignment(
      id: id,
      title: _asString(data['title']),
      instructions: _asString(data['instructions']),
      subject: _asString(data['subject']),
      batchId: _asString(data['batchId']),
      board: _asString(data['board'], 'CBSE'),
      grade: _asInt(data['grade'], 10),
      stream: _asString(data['stream'], 'FOUNDATION'),
      dueDate: _asString(data['dueDate']),
      submissionType: _asString(data['submissionType'], 'HOME_PDF_REQUIRED'),
      attachmentName: _asString(data['attachmentName']),
      attachmentMimeType: _asString(data['attachmentMimeType']),
      attachmentSizeBytes: _asInt(data['attachmentSizeBytes']),
      attachmentChunkCount: _asInt(data['attachmentChunkCount']),
      externalLinkUrl: _asString(data['externalLinkUrl']),
      authorUid: _asString(data['authorUid']),
      authorName: _asString(data['authorName']),
      createdAt: _asTimestamp(data['createdAt']),
      updatedAt: _asTimestamp(data['updatedAt']),
    );
  }
}

class HomeworkSubmission {
  const HomeworkSubmission({
    this.id = '',
    this.homeworkId = '',
    this.batchId = '',
    this.studentId = '',
    this.studentOwnerUid = '',
    this.studentName = '',
    this.rollNumber = '',
    this.fileName = '',
    this.mimeType = 'application/pdf',
    this.fileSizeBytes = 0,
    this.chunkCount = 0,
    this.externalLinkUrl = '',
    this.studentNote = '',
    this.status = 'SUBMITTED',
    this.teacherFeedback = '',
    this.submittedAt,
    this.reviewedAt,
    this.updatedAt,
  });

  final String id;
  final String homeworkId;
  final String batchId;
  final String studentId;
  final String studentOwnerUid;
  final String studentName;
  final String rollNumber;
  final String fileName;
  final String mimeType;
  final int fileSizeBytes;
  final int chunkCount;
  final String externalLinkUrl;
  final String studentNote;
  final String status;
  final String teacherFeedback;
  final Timestamp? submittedAt;
  final Timestamp? reviewedAt;
  final Timestamp? updatedAt;

  SubmissionStatus get statusEnum => SubmissionStatus.fromRaw(status);
  bool get hasEmbeddedPdf => chunkCount > 0 && fileName.trim().isNotEmpty;

  factory HomeworkSubmission.fromMap(String id, Map<String, dynamic> data) {
    return HomeworkSubmission(
      id: id,
      homeworkId: _asString(data['homeworkId']),
      batchId: _asString(data['batchId']),
      studentId: _asString(data['studentId']),
      studentOwnerUid: _asString(data['studentOwnerUid']),
      studentName: _asString(data['studentName']),
      rollNumber: _asString(data['rollNumber']),
      fileName: _asString(data['fileName']),
      mimeType: _asString(data['mimeType'], 'application/pdf'),
      fileSizeBytes: _asInt(data['fileSizeBytes']),
      chunkCount: _asInt(data['chunkCount']),
      externalLinkUrl: _asString(data['externalLinkUrl']),
      studentNote: _asString(data['studentNote']),
      status: _asString(data['status'], 'SUBMITTED'),
      teacherFeedback: _asString(data['teacherFeedback']),
      submittedAt: _asTimestamp(data['submittedAt']),
      reviewedAt: _asTimestamp(data['reviewedAt']),
      updatedAt: _asTimestamp(data['updatedAt']),
    );
  }
}

class TestResult {
  const TestResult({
    this.id = '',
    this.testTitle = '',
    this.subject = '',
    this.batchId = '',
    this.board = 'CBSE',
    this.grade = 10,
    this.stream = 'FOUNDATION',
    this.studentId = '',
    this.studentOwnerUid = '',
    this.studentName = '',
    this.marksObtained = 0,
    this.maxMarks = 100,
    this.percentage = 0,
    this.gradeLabel = '',
    this.examDate = '',
    this.remarks = '',
    this.publishedByUid = '',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String testTitle;
  final String subject;
  final String batchId;
  final String board;
  final int grade;
  final String stream;
  final String studentId;
  final String studentOwnerUid;
  final String studentName;
  final double marksObtained;
  final double maxMarks;
  final double percentage;
  final String gradeLabel;
  final String examDate;
  final String remarks;
  final String publishedByUid;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  AcademicBoard get boardEnum => AcademicBoard.fromRaw(board);
  AcademicStream get streamEnum => AcademicStream.fromRaw(stream);
  int get gradeInt => grade.clamp(6, 12);

  factory TestResult.fromMap(String id, Map<String, dynamic> data) {
    return TestResult(
      id: id,
      testTitle: _asString(data['testTitle']),
      subject: _asString(data['subject']),
      batchId: _asString(data['batchId']),
      board: _asString(data['board'], 'CBSE'),
      grade: _asInt(data['grade'], 10),
      stream: _asString(data['stream'], 'FOUNDATION'),
      studentId: _asString(data['studentId']),
      studentOwnerUid: _asString(data['studentOwnerUid']),
      studentName: _asString(data['studentName']),
      marksObtained: _asDouble(data['marksObtained']),
      maxMarks: _asDouble(data['maxMarks'], 100),
      percentage: _asDouble(data['percentage']),
      gradeLabel: _asString(data['gradeLabel']),
      examDate: _asString(data['examDate']),
      remarks: _asString(data['remarks']),
      publishedByUid: _asString(data['publishedByUid']),
      createdAt: _asTimestamp(data['createdAt']),
      updatedAt: _asTimestamp(data['updatedAt']),
    );
  }
}

class ExamUpdate {
  const ExamUpdate({
    this.id = '',
    this.title = '',
    this.message = '',
    this.category = 'GENERAL',
    this.targetBoard = 'ALL',
    this.targetGrade = 0,
    this.targetStream = 'ALL',
    this.batchId = '',
    this.examDate = '',
    this.authorUid = '',
    this.authorName = '',
    this.important = false,
    this.createdAt,
  });

  final String id;
  final String title;
  final String message;
  final String category;
  final String targetBoard;
  final int targetGrade;
  final String targetStream;
  final String batchId;
  final String examDate;
  final String authorUid;
  final String authorName;
  final bool important;
  final Timestamp? createdAt;

  UpdateCategory get categoryEnum => UpdateCategory.fromRaw(category);
  int get targetGradeInt => targetGrade;

  factory ExamUpdate.fromMap(String id, Map<String, dynamic> data) {
    return ExamUpdate(
      id: id,
      title: _asString(data['title']),
      message: _asString(data['message']),
      category: _asString(data['category'], 'GENERAL'),
      targetBoard: _asString(data['targetBoard'], 'ALL'),
      targetGrade: _asInt(data['targetGrade']),
      targetStream: _asString(data['targetStream'], 'ALL'),
      batchId: _asString(data['batchId']),
      examDate: _asString(data['examDate']),
      authorUid: _asString(data['authorUid']),
      authorName: _asString(data['authorName']),
      important: _asBool(data['important']),
      createdAt: _asTimestamp(data['createdAt']),
    );
  }
}

// --- Formatting & Validation Utilities ---

abstract final class AcademyFormat {
  static const String mainAdminEmail = 'akashedit11@gmail.com';
  static const String usernameEmailDomain = 'users.anadkatacademy.app';
  static const String linktreeUrl = 'https://linktr.ee/anadkatacademy';
  static const String youtubeUrl = 'https://www.youtube.com/@TheAnadkat';

  static final RegExp _usernameRegex = RegExp(r'^[a-z0-9._-]{3,24}$');
  static final RegExp _isoDateRegex = RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$');
  static final DateFormat _isoFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayFormat = DateFormat('dd MMM yyyy');
  static final NumberFormat _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String normalizeUsername(String raw) => raw.trim().toLowerCase();

  static bool isValidUsername(String raw) {
    final clean = normalizeUsername(raw);
    return _usernameRegex.hasMatch(clean) &&
        !clean.startsWith('.') &&
        !clean.endsWith('.') &&
        !clean.contains('..');
  }

  static String usernameToAuthEmail(String raw) =>
      '${normalizeUsername(raw)}@$usernameEmailDomain';

  static String formatAccountLabel(String rawEmail) {
    const suffix = '@$usernameEmailDomain';
    if (rawEmail.toLowerCase().endsWith(suffix)) {
      return '@${rawEmail.substring(0, rawEmail.length - suffix.length)}';
    }
    return rawEmail;
  }

  static String todayIso() => _isoFormat.format(DateTime.now());

  static String formatInr(int amount) => _inrFormat.format(amount);

  static String formatDisplayDate(String iso) {
    if (iso.trim().isEmpty) return '';
    try {
      final parsed = _isoFormat.parseStrict(iso);
      return _displayFormat.format(parsed);
    } catch (_) {
      return iso;
    }
  }

  static String formatTimestamp(Timestamp? ts) {
    if (ts == null) return 'Just now';
    return _displayFormat.format(ts.toDate());
  }

  static String formatFileSize(int bytes) {
    if (bytes <= 0) return '0 KB';
    if (bytes < 1024 * 1024) {
      final kb = (bytes / 1024.0).clamp(1.0, double.infinity).round();
      return '$kb KB';
    }
    final mb = bytes / (1024.0 * 1024.0);
    return '${mb.toStringAsFixed(2)} MB';
  }

  static String computeGradeLabel(double percentage) {
    if (percentage >= 90.0) return 'A+';
    if (percentage >= 80.0) return 'A';
    if (percentage >= 70.0) return 'B+';
    if (percentage >= 60.0) return 'B';
    if (percentage >= 50.0) return 'C';
    return 'Needs Focus';
  }

  static String sanitizeId(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    return cleaned.length > 120 ? cleaned.substring(0, 120) : cleaned;
  }

  static String digitsOnly(String raw) =>
      raw.replaceAll(RegExp(r'[^0-9]'), '');

  static bool isValidPhone(String phone) {
    final len = digitsOnly(phone).length;
    return len >= 10 && len <= 15;
  }

  static bool isValidIsoDate(String date) => _isoDateRegex.hasMatch(date);

  static FeeStatus computeFeeStatus(int paidFee, int totalAnnualFee) {
    if (totalAnnualFee > 0 && paidFee >= totalAnnualFee) return FeeStatus.paid;
    if (paidFee > 0) return FeeStatus.partial;
    return FeeStatus.pending;
  }

  static String batchDisplayLabel({
    required AcademicBoard board,
    required int grade,
    required AcademicStream stream,
    AcademyBranch? branch,
  }) {
    final base = (grade >= 6 && grade <= 10)
        ? 'Class $grade • ${board.shortLabel}'
        : 'Class $grade ${stream.label} • ${board.shortLabel}';
    return branch != null ? '$base (${branch.shortLabel})' : base;
  }

  static String shiftIsoDate(String iso, int days) {
    try {
      final parsed = _isoFormat.parseStrict(iso);
      return _isoFormat.format(parsed.add(Duration(days: days)));
    } catch (_) {
      return todayIso();
    }
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_config.dart';
import '../models/academy_models.dart';
import '../utils/media_file_helper.dart';
import 'firestore_error_handler.dart';

class AcademyRepository {
  AcademyRepository({FirebaseFirestore? db, FirebaseAuth? auth})
      : _db = db ??
            FirebaseFirestore.instanceFor(
              app: Firebase.app(),
              databaseId: kFirestoreDatabaseId,
            ),
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  String _requireUserId() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('Please sign in with Google to continue.');
    }
    return uid;
  }

  Stream<List<T>> _observeList<T>(
    Query<Map<String, dynamic>> query, {
    required String path,
    required String ownerUid,
    required T Function(String id, Map<String, dynamic> data) mapper,
  }) {
    return query.snapshots().map((snap) {
      return snap.docs.map((doc) => mapper(doc.id, doc.data())).toList();
    }).handleError((Object error) {
      if (_auth.currentUser?.uid == ownerUid) {
        handleFirestoreError(error, OperationType.list, path);
      }
      throw error;
    });
  }

  // --- User Profile ---

  Stream<UserProfile?> observeUserProfile(String uid) {
    if (uid.isEmpty || _auth.currentUser?.uid != uid) {
      return Stream.value(null);
    }
    final path = 'users/$uid';
    return _db.collection('users').doc(uid).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return UserProfile.fromMap(snap.id, snap.data()!);
    }).handleError((Object error) {
      if (_auth.currentUser?.uid == uid) {
        handleFirestoreError(error, OperationType.get, path);
      }
      throw error;
    });
  }

  Future<void> saveTeacherProfile({
    required String fullName,
    required String phone,
    required String subjects,
    AcademyBranch branch = AcademyBranch.ggc,
    required bool isUpdate,
  }) async {
    var path = 'users/unknown';
    try {
      final uid = _requireUserId();
      path = 'users/$uid';
      final trimmedName = fullName.trim();
      if (trimmedName.length < 2 || trimmedName.length > 100) {
        throw ArgumentError('Full name must be 2 to 100 characters.');
      }
      final docRef = _db.collection('users').doc(uid);
      final data = <String, dynamic>{
        'displayName': trimmedName,
        'email': (_auth.currentUser?.email ?? '').substring(
          0,
          (_auth.currentUser?.email ?? '').length.clamp(0, 150),
        ),
        'subjects': _clip(subjects.trim(), 200),
        'branch': branch.raw,
        'profileComplete': true,
        'alertsEnabled': true,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (phone.trim().isNotEmpty) {
        data['studentPhone'] = _clip(phone.trim(), 20);
      }
      if (isUpdate) {
        await docRef.update(data);
      } else {
        final email = _auth.currentUser?.email ?? '';
        final isAdmin = email.toLowerCase() ==
                AcademyFormat.mainAdminEmail.toLowerCase() &&
            (_auth.currentUser?.emailVerified ?? false);
        data['uid'] = uid;
        data['role'] = UserRole.teacher.raw;
        data['roleStatus'] =
            isAdmin ? RoleStatus.approved.raw : RoleStatus.pending.raw;
        data['createdAt'] = FieldValue.serverTimestamp();
        await docRef.set(data);
      }
    } catch (e) {
      handleFirestoreError(
        e,
        isUpdate ? OperationType.update : OperationType.create,
        path,
      );
      rethrow;
    }
  }

  Future<void> saveStudentProfileAndEnrollment({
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
  }) async {
    var path = 'users/unknown';
    try {
      final uid = _requireUserId();
      path = 'users/$uid';
      final cleanName = fullName.trim();
      final cleanStudentPhone = AcademyFormat.digitsOnly(studentPhone);
      final cleanParentPhone = AcademyFormat.digitsOnly(parentPhone);
      final cleanAddress = address.trim();

      if (cleanName.length < 2 || cleanName.length > 100) {
        throw ArgumentError('Please enter your full name (2–100 characters).');
      }
      if (cleanStudentPhone.length < 10 || cleanStudentPhone.length > 15) {
        throw ArgumentError('Enter a valid 10-digit student mobile number.');
      }
      if (cleanParentPhone.length < 10 || cleanParentPhone.length > 15) {
        throw ArgumentError('Enter a valid 10-digit parent mobile number.');
      }
      if (cleanAddress.length < 10 || cleanAddress.length > 400) {
        throw ArgumentError(
          'Please enter your complete residential address (min 10 characters).',
        );
      }
      if (grade < 6 || grade > 12) {
        throw ArgumentError('Grade must be between 6 and 12.');
      }

      final userRef = _db.collection('users').doc(uid);
      final studentRef = _db.collection('students').doc(uid);
      final batch = _db.batch();

      final userData = <String, dynamic>{
        'displayName': cleanName,
        'email': _clip(_auth.currentUser?.email ?? '', 150),
        'studentPhone': cleanStudentPhone,
        'parentPhone': cleanParentPhone,
        'address': cleanAddress,
        'board': board.raw,
        'grade': grade,
        'stream': stream.raw,
        'branch': branch.raw,
        'rollNumber': _clip(rollNumber.trim(), 30),
        'profileComplete': true,
        'alertsEnabled': true,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (isUpdate) {
        batch.update(userRef, userData);
      } else {
        userData['uid'] = uid;
        userData['role'] = UserRole.student.raw;
        userData['roleStatus'] = RoleStatus.approved.raw;
        userData['createdAt'] = FieldValue.serverTimestamp();
        batch.set(userRef, userData);
      }

      final existingStudent = await studentRef.get();
      final studentData = <String, dynamic>{
        'fullName': cleanName,
        'rollNumber': _clip(rollNumber.trim(), 30),
        'board': board.raw,
        'grade': grade,
        'stream': stream.raw,
        'branch': branch.raw,
        'batchId': _clip(batchId.trim(), 128),
        'studentPhone': cleanStudentPhone,
        'parentName': _clip(parentName.trim(), 100),
        'parentPhone': cleanParentPhone,
        'address': cleanAddress,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (existingStudent.exists) {
        batch.update(studentRef, studentData);
      } else {
        studentData['ownerUid'] = uid;
        studentData['totalAnnualFee'] = 0;
        studentData['paidFee'] = 0;
        studentData['feeStatus'] = FeeStatus.pending.raw;
        studentData['attendancePresent'] = 0;
        studentData['attendanceTotal'] = 0;
        studentData['createdAt'] = FieldValue.serverTimestamp();
        batch.set(studentRef, studentData);
      }
      await batch.commit();
    } catch (e) {
      handleFirestoreError(e, OperationType.write, path);
      rethrow;
    }
  }

  Future<void> updateAlertsEnabled(bool enabled) async {
    var path = 'users/unknown';
    try {
      final uid = _requireUserId();
      path = 'users/$uid';
      await _db.collection('users').doc(uid).update({
        'alertsEnabled': enabled,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      handleFirestoreError(e, OperationType.update, path);
      rethrow;
    }
  }

  Stream<List<UserProfile>> observeTeacherRequests() {
    final uid = _auth.currentUser?.uid ?? '';
    if (uid.isEmpty) return Stream.value(const []);
    return _observeList(
      _db.collection('users').where('role', isEqualTo: UserRole.teacher.raw),
      path: 'users',
      ownerUid: uid,
      mapper: UserProfile.fromMap,
    );
  }

  Future<void> updateTeacherRoleStatus(
    String targetUid,
    RoleStatus status,
  ) async {
    final path = 'users/$targetUid';
    try {
      _requireUserId();
      await _db.collection('users').doc(targetUid).update({
        'roleStatus': status.raw,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      handleFirestoreError(e, OperationType.update, path);
      rethrow;
    }
  }

  // --- Batches ---

  Stream<List<AcademyBatch>> observeBatches() {
    final uid = _auth.currentUser?.uid ?? '';
    if (uid.isEmpty) return Stream.value(const []);
    return _observeList(
      _db.collection('batches'),
      path: 'batches',
      ownerUid: uid,
      mapper: AcademyBatch.fromMap,
    );
  }

  Future<int> seedAcademyBatches() async {
    const path = 'batches';
    try {
      final uid = _requireUserId();
      const templates = [
        ('class_6_cbse', 'Class 6 Foundation • CBSE', AcademicBoard.cbse, 6, AcademicStream.foundation),
        ('class_7_icse', 'Class 7 Foundation • ICSE', AcademicBoard.icseIsc, 7, AcademicStream.foundation),
        ('class_8_gseb', 'Class 8 Foundation • GSEB', AcademicBoard.gseb, 8, AcademicStream.foundation),
        ('class_9_cbse', 'Class 9 Foundation • CBSE', AcademicBoard.cbse, 9, AcademicStream.foundation),
        ('class_10_cbse', 'Class 10 Boards • CBSE', AcademicBoard.cbse, 10, AcademicStream.foundation),
        ('class_10_icse', 'Class 10 Boards • ICSE', AcademicBoard.icseIsc, 10, AcademicStream.foundation),
        ('class_10_gseb', 'Class 10 Boards • GSEB', AcademicBoard.gseb, 10, AcademicStream.foundation),
        ('class_10_ib', 'Class 10 MYP • IB', AcademicBoard.ib, 10, AcademicStream.foundation),
        ('class_11_sci_cbse', 'Class 11 Science • CBSE', AcademicBoard.cbse, 11, AcademicStream.science),
        ('class_11_sci_gseb', 'Class 11 Science • GSEB', AcademicBoard.gseb, 11, AcademicStream.science),
        ('class_11_com_gseb', 'Class 11 Commerce • GSEB', AcademicBoard.gseb, 11, AcademicStream.commerce),
        ('class_11_com_isc', 'Class 11 Commerce • ISC', AcademicBoard.icseIsc, 11, AcademicStream.commerce),
        ('class_11_hum_ib', 'Class 11 Humanities • IB DP', AcademicBoard.ib, 11, AcademicStream.humanities),
        ('class_12_sci_cbse', 'Class 12 Science • CBSE', AcademicBoard.cbse, 12, AcademicStream.science),
        ('class_12_sci_gseb', 'Class 12 Science • GSEB', AcademicBoard.gseb, 12, AcademicStream.science),
        ('class_12_com_cbse', 'Class 12 Commerce • CBSE', AcademicBoard.cbse, 12, AcademicStream.commerce),
        ('class_12_com_gseb', 'Class 12 Commerce • GSEB', AcademicBoard.gseb, 12, AcademicStream.commerce),
        ('class_12_com_isc', 'Class 12 Commerce • ISC', AcademicBoard.icseIsc, 12, AcademicStream.commerce),
        ('class_12_hum_ib', 'Class 12 Humanities • IB DP', AcademicBoard.ib, 12, AcademicStream.humanities),
      ];

      final batch = _db.batch();
      var count = 0;
      for (final branch in AcademyBranch.values) {
        for (final tpl in templates) {
          final (baseId, baseName, board, grade, stream) = tpl;
          final subjects = switch (stream) {
            AcademicStream.foundation =>
              'Maths, Science, English, Social Studies',
            AcademicStream.science => 'Physics, Chemistry, Maths / Biology',
            AcademicStream.commerce =>
              'Accountancy, Economics, Business Studies',
            AcademicStream.humanities =>
              'History, Political Science, Psychology, English',
          };
          final schedule = switch (branch) {
            AcademyBranch.gota => grade <= 9
                ? 'Mon–Fri • 3:30 PM – 5:00 PM'
                : 'Mon–Sat • 5:15 PM – 7:15 PM',
            AcademyBranch.newRanip => grade <= 9
                ? 'Mon–Fri • 4:30 PM – 6:00 PM'
                : 'Mon–Sat • 6:15 PM – 8:15 PM',
            AcademyBranch.ggc => grade <= 9
                ? 'Mon–Fri • 4:00 PM – 5:30 PM'
                : 'Mon–Sat • 5:45 PM – 7:45 PM',
          };
          final docId = '${baseId}_${branch.raw.toLowerCase()}';
          final ref = _db.collection('batches').doc(docId);
          batch.set(ref, {
            'name': '$baseName (${branch.shortLabel})',
            'board': board.raw,
            'grade': grade,
            'stream': stream.raw,
            'branch': branch.raw,
            'schedule': schedule,
            'subjects': subjects,
            'teacherUid': uid,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
          count++;
        }
      }
      await batch.commit();
      return count;
    } catch (e) {
      handleFirestoreError(e, OperationType.write, path);
      rethrow;
    }
  }

  Future<void> createBatch({
    required String name,
    required AcademicBoard board,
    required int grade,
    required AcademicStream stream,
    AcademyBranch branch = AcademyBranch.ggc,
    required String schedule,
    required String subjects,
  }) async {
    const path = 'batches';
    try {
      final uid = _requireUserId();
      if (name.trim().length < 2 || name.trim().length > 80) {
        throw ArgumentError('Batch name must be 2–80 characters.');
      }
      await _db.collection('batches').doc().set({
        'name': name.trim(),
        'board': board.raw,
        'grade': grade.clamp(6, 12),
        'stream': stream.raw,
        'branch': branch.raw,
        'schedule': _clip(schedule.trim(), 100),
        'subjects': _clip(subjects.trim(), 200),
        'teacherUid': uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      handleFirestoreError(e, OperationType.create, path);
      rethrow;
    }
  }

  // --- Students ---

  Stream<List<StudentRecord>> observeAllStudents() {
    final uid = _auth.currentUser?.uid ?? '';
    if (uid.isEmpty) return Stream.value(const []);
    return _observeList(
      _db.collection('students'),
      path: 'students',
      ownerUid: uid,
      mapper: StudentRecord.fromMap,
    );
  }

  Stream<List<StudentRecord>> observeOwnStudentRecord(String ownerUid) {
    if (ownerUid.isEmpty || _auth.currentUser?.uid != ownerUid) {
      return Stream.value(const []);
    }
    return _observeList(
      _db.collection('students').where('ownerUid', isEqualTo: ownerUid),
      path: 'students',
      ownerUid: ownerUid,
      mapper: StudentRecord.fromMap,
    );
  }

  Future<void> addStudentByTeacher({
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
  }) async {
    const path = 'students';
    try {
      _requireUserId();
      final cleanPhone = AcademyFormat.digitsOnly(studentPhone);
      final cleanParent = AcademyFormat.digitsOnly(parentPhone);
      if (fullName.trim().length < 2 || fullName.trim().length > 100) {
        throw ArgumentError('Full name is required.');
      }
      if (cleanPhone.length < 10 || cleanPhone.length > 15) {
        throw ArgumentError('Valid student mobile number is required.');
      }
      if (cleanParent.length < 10 || cleanParent.length > 15) {
        throw ArgumentError('Valid parent mobile number is required.');
      }
      if (address.trim().length < 10 || address.trim().length > 400) {
        throw ArgumentError('Full address is required (min 10 chars).');
      }

      final docRef = _db.collection('students').doc();
      await docRef.set({
        'ownerUid': _clip('enrolled_${docRef.id}', 128),
        'fullName': fullName.trim(),
        'rollNumber': _clip(rollNumber.trim(), 30),
        'board': board.raw,
        'grade': grade.clamp(6, 12),
        'stream': stream.raw,
        'branch': branch.raw,
        'batchId': _clip(batchId.trim(), 128),
        'studentPhone': cleanPhone,
        'parentName': _clip(parentName.trim(), 100),
        'parentPhone': cleanParent,
        'address': _clip(address.trim(), 400),
        'totalAnnualFee': totalAnnualFee.clamp(0, 5000000),
        'paidFee': 0,
        'feeStatus': FeeStatus.pending.raw,
        'attendancePresent': 0,
        'attendanceTotal': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      handleFirestoreError(e, OperationType.create, path);
      rethrow;
    }
  }

  Future<void> updateStudentAnnualFee(
    String studentId,
    int totalAnnualFee,
  ) async {
    final path = 'students/$studentId';
    try {
      _requireUserId();
      final ref = _db.collection('students').doc(studentId);
      final snap = await ref.get();
      final paid = (snap.data()?['paidFee'] as num?)?.toInt() ?? 0;
      final safeTotal = totalAnnualFee.clamp(0, 5000000);
      final status = AcademyFormat.computeFeeStatus(paid, safeTotal);
      await ref.update({
        'totalAnnualFee': safeTotal,
        'feeStatus': status.raw,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      handleFirestoreError(e, OperationType.update, path);
      rethrow;
    }
  }

  // --- Attendance ---

  Stream<List<AttendanceRecord>> observeAllAttendance() {
    final uid = _auth.currentUser?.uid ?? '';
    if (uid.isEmpty) return Stream.value(const []);
    return _observeList(
      _db.collection('attendance'),
      path: 'attendance',
      ownerUid: uid,
      mapper: AttendanceRecord.fromMap,
    );
  }

  Stream<List<AttendanceRecord>> observeOwnAttendance(String ownerUid) {
    if (ownerUid.isEmpty || _auth.currentUser?.uid != ownerUid) {
      return Stream.value(const []);
    }
    return _observeList(
      _db
          .collection('attendance')
          .where('studentOwnerUid', isEqualTo: ownerUid),
      path: 'attendance',
      ownerUid: ownerUid,
      mapper: AttendanceRecord.fromMap,
    );
  }

  Future<void> saveAttendanceMarks({
    required String batchId,
    required String date,
    required String subject,
    required List<(StudentRecord, AttendanceStatus)> marks,
  }) async {
    const path = 'attendance';
    try {
      final uid = _requireUserId();
      if (!AcademyFormat.isValidIsoDate(date)) {
        throw ArgumentError('Invalid date format.');
      }
      if (marks.isEmpty) return;

      final existingSnap = await _db
          .collection('attendance')
          .where('batchId', isEqualTo: batchId)
          .where('date', isEqualTo: date)
          .get();
      final existingByStudent = <String, String>{};
      for (final doc in existingSnap.docs) {
        final sid = (doc.data()['studentId'] as String?) ?? '';
        final st = (doc.data()['status'] as String?) ?? '';
        existingByStudent[sid] = st;
      }

      final batch = _db.batch();
      for (final (student, status) in marks) {
        final recordId =
            AcademyFormat.sanitizeId('${batchId}_${date}_${student.id}');
        final recordRef = _db.collection('attendance').doc(recordId);
        final previousStatus = existingByStudent[student.id];

        final payload = <String, dynamic>{
          'status': status.raw,
          'studentName': _clip(student.fullName, 100),
          'rollNumber': _clip(student.rollNumber, 30),
          'subject': _clip(subject.trim(), 80),
          'markedByUid': uid,
          'updatedAt': FieldValue.serverTimestamp(),
        };
        if (previousStatus == null) {
          payload['batchId'] = _clip(batchId, 128);
          payload['studentId'] = _clip(student.id, 128);
          payload['studentOwnerUid'] = _clip(student.ownerUid, 128);
          payload['date'] = date;
          batch.set(recordRef, payload);
        } else {
          batch.update(recordRef, payload);
        }

        final wasPresent = previousStatus == AttendanceStatus.present.raw ||
            previousStatus == AttendanceStatus.late.raw;
        final isNowPresent = status == AttendanceStatus.present ||
            status == AttendanceStatus.late;
        var presentDelta = 0;
        var totalDelta = 0;
        if (previousStatus == null) {
          totalDelta = 1;
          if (isNowPresent) presentDelta = 1;
        } else if (!wasPresent && isNowPresent) {
          presentDelta = 1;
        } else if (wasPresent && !isNowPresent) {
          presentDelta = -1;
        }
        if (presentDelta != 0 || totalDelta != 0) {
          final studentRef = _db.collection('students').doc(student.id);
          final newPresent = (student.attendancePresent + presentDelta).clamp(0, 2000);
          final newTotal = (student.attendanceTotal + totalDelta).clamp(0, 2000);
          batch.update(studentRef, {
            'attendancePresent': newPresent,
            'attendanceTotal': newTotal,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }
      await batch.commit();
    } catch (e) {
      handleFirestoreError(e, OperationType.write, path);
      rethrow;
    }
  }

  // --- Fee Payments ---

  Stream<List<FeePayment>> observeAllFeePayments() {
    final uid = _auth.currentUser?.uid ?? '';
    if (uid.isEmpty) return Stream.value(const []);
    return _observeList(
      _db.collection('feePayments'),
      path: 'feePayments',
      ownerUid: uid,
      mapper: FeePayment.fromMap,
    );
  }

  Stream<List<FeePayment>> observeOwnFeePayments(String ownerUid) {
    if (ownerUid.isEmpty || _auth.currentUser?.uid != ownerUid) {
      return Stream.value(const []);
    }
    return _observeList(
      _db
          .collection('feePayments')
          .where('studentOwnerUid', isEqualTo: ownerUid),
      path: 'feePayments',
      ownerUid: ownerUid,
      mapper: FeePayment.fromMap,
    );
  }

  Future<String> recordFeePayment({
    required StudentRecord student,
    required int amountInr,
    required PaymentMode paymentMode,
    required String installmentLabel,
    required String notes,
  }) async {
    const path = 'feePayments';
    try {
      final uid = _requireUserId();
      if (amountInr < 1 || amountInr > 5000000) {
        throw ArgumentError('Amount must be greater than ₹0.');
      }
      if (installmentLabel.trim().isEmpty ||
          installmentLabel.trim().length > 80) {
        throw ArgumentError('Installment label is required.');
      }

      final ms = DateTime.now().millisecondsSinceEpoch.toString();
      final receiptNo = 'AA-${ms.substring(ms.length - 6)}';
      final paymentRef = _db.collection('feePayments').doc();
      final studentRef = _db.collection('students').doc(student.id);

      await _db.runTransaction((tx) async {
        final snap = await tx.get(studentRef);
        final data = snap.data() ?? const {};
        final currentPaid = (data['paidFee'] as num?)?.toInt() ?? 0;
        final totalFee =
            (data['totalAnnualFee'] as num?)?.toInt() ?? student.totalAnnualFee;
        final newPaid = (currentPaid + amountInr).clamp(0, 5000000);
        final effectiveTotal = totalFee > newPaid ? totalFee : newPaid;
        final newStatus =
            AcademyFormat.computeFeeStatus(newPaid, effectiveTotal);

        final payMap = <String, dynamic>{
          'studentId': student.id,
          'studentOwnerUid': student.ownerUid,
          'studentName': _clip(student.fullName, 100),
          'batchId': _clip(student.batchId, 128),
          'amountInr': amountInr,
          'paymentMode': paymentMode.raw,
          'installmentLabel': _clip(installmentLabel.trim(), 80),
          'receiptNumber': receiptNo,
          'recordedByUid': uid,
          'paidAt': FieldValue.serverTimestamp(),
        };
        if (notes.trim().isNotEmpty) {
          payMap['notes'] = _clip(notes.trim(), 200);
        }
        tx.set(paymentRef, payMap);
        tx.update(studentRef, {
          'totalAnnualFee': effectiveTotal,
          'paidFee': newPaid,
          'feeStatus': newStatus.raw,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
      return receiptNo;
    } catch (e) {
      handleFirestoreError(e, OperationType.write, path);
      rethrow;
    }
  }

  // --- Homework & Chunked Media / PDF ---

  Stream<List<HomeworkAssignment>> observeHomework() {
    final uid = _auth.currentUser?.uid ?? '';
    if (uid.isEmpty) return Stream.value(const []);
    return _observeList(
      _db.collection('homework'),
      path: 'homework',
      ownerUid: uid,
      mapper: HomeworkAssignment.fromMap,
    );
  }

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
    bool alsoNotifyStudents = true,
  }) async {
    const path = 'homework';
    try {
      final uid = _requireUserId();
      if (title.trim().length < 2 || title.trim().length > 120) {
        throw ArgumentError('Homework title is required.');
      }
      if (instructions.trim().isEmpty) {
        throw ArgumentError('Homework instructions are required.');
      }
      if (subject.trim().isEmpty) {
        throw ArgumentError('Subject is required.');
      }
      if (!AcademyFormat.isValidIsoDate(dueDate)) {
        throw ArgumentError('Use due date format YYYY-MM-DD.');
      }

      final docRef = _db.collection('homework').doc();
      final payload = <String, dynamic>{
        'title': _clip(title.trim(), 120),
        'instructions': _clip(instructions.trim(), 1500),
        'subject': _clip(subject.trim(), 60),
        'batchId': _clip(batchId, 128),
        'board': board.raw,
        'grade': grade.clamp(6, 12),
        'stream': stream.raw,
        'dueDate': dueDate,
        'submissionType': submissionType.raw,
        'attachmentSizeBytes': attachment?.sizeBytes ?? 0,
        'attachmentChunkCount': attachment?.chunks.length ?? 0,
        'authorUid': uid,
        'authorName':
            _clip(authorName.trim().isEmpty ? 'Faculty' : authorName.trim(), 100),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (attachment != null) {
        payload['attachmentName'] = _clip(attachment.fileName, 150);
        payload['attachmentMimeType'] = _clip(attachment.mimeType, 100);
      }
      if (externalLinkUrl.trim().isNotEmpty) {
        payload['externalLinkUrl'] = _clip(externalLinkUrl.trim(), 400);
      }
      await docRef.set(payload);

      if (attachment != null) {
        for (var i = 0; i < attachment.chunks.length; i++) {
          await docRef.collection('chunks').doc('chunk_$i').set({
            'index': i,
            'data': attachment.chunks[i],
            'ownerUid': uid,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      if (alsoNotifyStudents) {
        final pdfNote = submissionType == SubmissionType.homePdfRequired
            ? ' PDF submission from home is required.'
            : '';
        await postExamUpdate(
          title: 'New Homework: ${_clip(title.trim(), 80)}',
          message:
              '${subject.trim()} — Due ${AcademyFormat.formatDisplayDate(dueDate)}.$pdfNote ${_clip(instructions.trim(), 180)}',
          category: UpdateCategory.homeworkPosted,
          targetBoard: board.raw,
          targetGrade: grade,
          targetStream: stream.raw,
          batchId: batchId,
          examDate: dueDate,
          authorName: authorName,
          important: submissionType == SubmissionType.homePdfRequired,
        );
      }
    } catch (e) {
      handleFirestoreError(e, OperationType.create, path);
      rethrow;
    }
  }

  Future<List<String>> downloadHomeworkChunks(String homeworkId) async {
    final path = 'homework/$homeworkId/chunks';
    try {
      _requireUserId();
      final snap = await _db
          .collection('homework')
          .doc(homeworkId)
          .collection('chunks')
          .get();
      final sorted = snap.docs.toList()
        ..sort((a, b) {
          final ia = (a.data()['index'] as num?)?.toInt() ?? 0;
          final ib = (b.data()['index'] as num?)?.toInt() ?? 0;
          return ia.compareTo(ib);
        });
      return sorted
          .map((d) => d.data()['data'])
          .whereType<String>()
          .toList();
    } catch (e) {
      handleFirestoreError(e, OperationType.list, path);
      rethrow;
    }
  }

  // --- Homework Submissions ---

  Stream<List<HomeworkSubmission>> observeAllSubmissions() {
    final uid = _auth.currentUser?.uid ?? '';
    if (uid.isEmpty) return Stream.value(const []);
    return _observeList(
      _db.collection('homeworkSubmissions'),
      path: 'homeworkSubmissions',
      ownerUid: uid,
      mapper: HomeworkSubmission.fromMap,
    );
  }

  Stream<List<HomeworkSubmission>> observeOwnSubmissions(String ownerUid) {
    if (ownerUid.isEmpty || _auth.currentUser?.uid != ownerUid) {
      return Stream.value(const []);
    }
    return _observeList(
      _db
          .collection('homeworkSubmissions')
          .where('studentOwnerUid', isEqualTo: ownerUid),
      path: 'homeworkSubmissions',
      ownerUid: ownerUid,
      mapper: HomeworkSubmission.fromMap,
    );
  }

  Future<void> submitHomeworkPdf({
    required HomeworkAssignment homework,
    required StudentRecord student,
    required PreparedUploadFile? pdfFile,
    required String externalLinkUrl,
    required String studentNote,
  }) async {
    final uid = _requireUserId();
    final subId = AcademyFormat.sanitizeId('${homework.id}_$uid');
    final path = 'homeworkSubmissions/$subId';
    try {
      if (pdfFile == null && externalLinkUrl.trim().isEmpty) {
        throw ArgumentError(
          'Please upload a PDF file or attach a Drive PDF link.',
        );
      }
      if (pdfFile != null && pdfFile.mimeType != 'application/pdf') {
        throw ArgumentError('Only PDF files are allowed for submissions.');
      }

      final docRef = _db.collection('homeworkSubmissions').doc(subId);
      final existing = await docRef.get();

      final payload = <String, dynamic>{
        'fileSizeBytes': pdfFile?.sizeBytes ?? 0,
        'chunkCount': pdfFile?.chunks.length ?? 0,
        'status': SubmissionStatus.submitted.raw,
        'submittedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (pdfFile != null) {
        payload['fileName'] = _clip(pdfFile.fileName, 150);
        payload['mimeType'] = 'application/pdf';
      }
      if (externalLinkUrl.trim().isNotEmpty) {
        payload['externalLinkUrl'] = _clip(externalLinkUrl.trim(), 400);
      }
      if (studentNote.trim().isNotEmpty) {
        payload['studentNote'] = _clip(studentNote.trim(), 400);
      }

      if (existing.exists) {
        await docRef.update(payload);
      } else {
        payload['homeworkId'] = homework.id;
        payload['batchId'] = _clip(homework.batchId, 128);
        payload['studentId'] = student.id;
        payload['studentOwnerUid'] = uid;
        payload['studentName'] = _clip(student.fullName, 100);
        payload['rollNumber'] = _clip(student.rollNumber, 30);
        await docRef.set(payload);
      }

      if (pdfFile != null) {
        final oldChunks = await docRef
            .collection('chunks')
            .where('ownerUid', isEqualTo: uid)
            .get();
        for (final oldDoc in oldChunks.docs) {
          final idx = int.tryParse(oldDoc.id.replaceFirst('chunk_', '')) ?? -1;
          if (idx >= pdfFile.chunks.length) {
            await oldDoc.reference.delete();
          }
        }
        for (var i = 0; i < pdfFile.chunks.length; i++) {
          await docRef.collection('chunks').doc('chunk_$i').set({
            'index': i,
            'data': pdfFile.chunks[i],
            'ownerUid': uid,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }
    } catch (e) {
      handleFirestoreError(e, OperationType.write, path);
      rethrow;
    }
  }

  Future<List<String>> downloadSubmissionChunks({
    required String submissionId,
    required bool isTeacher,
  }) async {
    final path = 'homeworkSubmissions/$submissionId/chunks';
    try {
      final uid = _requireUserId();
      final colRef = _db
          .collection('homeworkSubmissions')
          .doc(submissionId)
          .collection('chunks');
      final query =
          isTeacher ? colRef : colRef.where('ownerUid', isEqualTo: uid);
      final snap = await query.get();
      final sorted = snap.docs.toList()
        ..sort((a, b) {
          final ia = (a.data()['index'] as num?)?.toInt() ?? 0;
          final ib = (b.data()['index'] as num?)?.toInt() ?? 0;
          return ia.compareTo(ib);
        });
      return sorted
          .map((d) => d.data()['data'])
          .whereType<String>()
          .toList();
    } catch (e) {
      handleFirestoreError(e, OperationType.list, path);
      rethrow;
    }
  }

  Future<void> reviewSubmission({
    required String submissionId,
    required SubmissionStatus status,
    required String feedback,
  }) async {
    final path = 'homeworkSubmissions/$submissionId';
    try {
      _requireUserId();
      await _db.collection('homeworkSubmissions').doc(submissionId).update({
        'status': status.raw,
        'teacherFeedback': _clip(feedback.trim(), 500),
        'reviewedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      handleFirestoreError(e, OperationType.update, path);
      rethrow;
    }
  }

  // --- Test Results ---

  Stream<List<TestResult>> observeAllTestResults() {
    final uid = _auth.currentUser?.uid ?? '';
    if (uid.isEmpty) return Stream.value(const []);
    return _observeList(
      _db.collection('testResults'),
      path: 'testResults',
      ownerUid: uid,
      mapper: TestResult.fromMap,
    );
  }

  Stream<List<TestResult>> observeOwnTestResults(String ownerUid) {
    if (ownerUid.isEmpty || _auth.currentUser?.uid != ownerUid) {
      return Stream.value(const []);
    }
    return _observeList(
      _db
          .collection('testResults')
          .where('studentOwnerUid', isEqualTo: ownerUid),
      path: 'testResults',
      ownerUid: ownerUid,
      mapper: TestResult.fromMap,
    );
  }

  Future<void> publishTestResults({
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
  }) async {
    const path = 'testResults';
    try {
      final uid = _requireUserId();
      if (testTitle.trim().length < 2 || testTitle.trim().length > 120) {
        throw ArgumentError('Test title is required.');
      }
      if (maxMarks <= 0) {
        throw ArgumentError('Max marks must be greater than zero.');
      }
      if (!AcademyFormat.isValidIsoDate(examDate)) {
        throw ArgumentError('Invalid exam date.');
      }
      if (entries.isEmpty) {
        throw ArgumentError('Enter marks for at least one student.');
      }

      final batch = _db.batch();
      for (final (student, marks, remarks) in entries) {
        final safeMarks = marks.clamp(0.0, maxMarks);
        final pct = ((safeMarks / maxMarks) * 1000.0).round() / 10.0;
        final gradeLabel = AcademyFormat.computeGradeLabel(pct);
        final docId = AcademyFormat.sanitizeId(
          '${_clip(testTitle, 20)}_${examDate}_${student.id}',
        );
        final ref = _db.collection('testResults').doc(docId);
        final map = <String, dynamic>{
          'testTitle': _clip(testTitle.trim(), 120),
          'subject': _clip(subject.trim(), 60),
          'batchId': _clip(batchId, 128),
          'board': board.raw,
          'grade': grade.clamp(6, 12),
          'stream': stream.raw,
          'studentId': student.id,
          'studentOwnerUid': student.ownerUid,
          'studentName': _clip(student.fullName, 100),
          'marksObtained': safeMarks,
          'maxMarks': maxMarks,
          'percentage': pct,
          'gradeLabel': gradeLabel,
          'examDate': examDate,
          'publishedByUid': uid,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        };
        if (remarks.trim().isNotEmpty) {
          map['remarks'] = _clip(remarks.trim(), 300);
        }
        batch.set(ref, map);
      }
      await batch.commit();

      await postExamUpdate(
        title: 'Results Published: ${_clip(testTitle.trim(), 80)}',
        message:
            '$subject marks for ${AcademyFormat.batchDisplayLabel(board: board, grade: grade, stream: stream)} are now live in your Results tab.',
        category: UpdateCategory.resultPublished,
        targetBoard: board.raw,
        targetGrade: grade,
        targetStream: stream.raw,
        batchId: batchId,
        examDate: examDate,
        authorName: authorName,
        important: true,
      );
    } catch (e) {
      handleFirestoreError(e, OperationType.write, path);
      rethrow;
    }
  }

  // --- Exam Updates ---

  Stream<List<ExamUpdate>> observeExamUpdates() {
    final uid = _auth.currentUser?.uid ?? '';
    if (uid.isEmpty) return Stream.value(const []);
    return _observeList(
      _db.collection('examUpdates'),
      path: 'examUpdates',
      ownerUid: uid,
      mapper: ExamUpdate.fromMap,
    );
  }

  Future<void> postExamUpdate({
    required String title,
    required String message,
    required UpdateCategory category,
    required String targetBoard,
    required int targetGrade,
    required String targetStream,
    required String batchId,
    required String examDate,
    required String authorName,
    required bool important,
  }) async {
    const path = 'examUpdates';
    try {
      final uid = _requireUserId();
      if (title.trim().length < 2 || title.trim().length > 120) {
        throw ArgumentError('Update title is required.');
      }
      if (message.trim().length < 2 || message.trim().length > 1500) {
        throw ArgumentError('Update message is required.');
      }
      final ref = _db.collection('examUpdates').doc();
      final map = <String, dynamic>{
        'title': _clip(title.trim(), 120),
        'message': _clip(message.trim(), 1500),
        'category': category.raw,
        'targetBoard': targetBoard,
        'targetGrade': (targetGrade >= 6 && targetGrade <= 12) ? targetGrade : 0,
        'targetStream': targetStream,
        'authorUid': uid,
        'authorName': _clip(
          authorName.trim().isEmpty ? "MIT Sir's Faculty" : authorName.trim(),
          100,
        ),
        'important': important,
        'createdAt': FieldValue.serverTimestamp(),
      };
      if (batchId.trim().isNotEmpty) map['batchId'] = _clip(batchId.trim(), 128);
      if (examDate.trim().isNotEmpty) map['examDate'] = _clip(examDate.trim(), 20);
      await ref.set(map);
    } catch (e) {
      handleFirestoreError(e, OperationType.create, path);
      rethrow;
    }
  }

  static String _clip(String s, int maxLen) =>
      s.length <= maxLen ? s : s.substring(0, maxLen);
}

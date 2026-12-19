package com.example.data

import android.content.Context
import com.example.R
import com.example.util.PreparedUploadFile
import com.google.firebase.Firebase
import com.google.firebase.auth.auth
import com.google.firebase.firestore.DocumentSnapshot
import com.google.firebase.firestore.FieldValue
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.FirebaseFirestoreException
import com.google.firebase.firestore.Query
import com.google.firebase.firestore.snapshots
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.catch
import kotlinx.coroutines.flow.emitAll
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.tasks.await
import kotlin.math.roundToLong

class AcademyRepository(private val db: FirebaseFirestore) {

    constructor(context: Context) : this(
        FirebaseFirestore.getInstance(
            context.applicationContext.getString(R.string.firestore_database_id)
        )
    )

    private val auth = Firebase.auth

    private fun requireUserId(): String {
        return auth.currentUser?.uid?.takeIf { it.isNotBlank() }
            ?: throw IllegalStateException("Please sign in with Google to continue.")
    }

    private inline fun <reified T> Query.observeList(path: String, ownerUid: String): Flow<List<T>> =
        snapshots()
            .map { snap ->
                snap.toObjects(T::class.java, DocumentSnapshot.ServerTimestampBehavior.ESTIMATE)
            }
            .catch { error ->
                val fsError = generateSequence(error) { it.cause }
                    .filterIsInstance<FirebaseFirestoreException>()
                    .firstOrNull()
                if (fsError == null && error is CancellationException) throw error
                if (auth.currentUser?.uid == ownerUid) {
                    handleFirestoreError(fsError ?: error, OperationType.LIST, path)
                }
                throw error
            }

    // --- User Profile ---

    fun observeUserProfile(uid: String): Flow<UserProfile?> = flow {
        if (uid.isBlank() || auth.currentUser?.uid != uid) {
            emit(null)
            return@flow
        }
        val path = "users/$uid"
        emitAll(
            db.collection("users").document(uid).snapshots()
                .map { snap ->
                    if (snap.exists()) {
                        snap.toObject(UserProfile::class.java, DocumentSnapshot.ServerTimestampBehavior.ESTIMATE)
                    } else null
                }
                .catch { error ->
                    val fsError = generateSequence(error) { it.cause }
                        .filterIsInstance<FirebaseFirestoreException>()
                        .firstOrNull()
                    if (fsError == null && error is CancellationException) throw error
                    if (auth.currentUser?.uid == uid) {
                        handleFirestoreError(fsError ?: error, OperationType.GET, path)
                    }
                    throw error
                }
        )
    }

    suspend fun saveTeacherProfile(
        fullName: String,
        phone: String,
        subjects: String,
        branch: AcademyBranch = AcademyBranch.GGC,
        isUpdate: Boolean
    ): Result<Unit> {
        var path = "users/unknown"
        return try {
            val uid = requireUserId()
            path = "users/$uid"
            val trimmedName = fullName.trim()
            require(trimmedName.length in 2..100) { "Full name must be 2 to 100 characters." }

            val docRef = db.collection("users").document(uid)
            val data = mutableMapOf<String, Any>(
                "displayName" to trimmedName,
                "email" to (auth.currentUser?.email ?: "").take(150),
                "subjects" to subjects.trim().take(200),
                "branch" to branch.name,
                "profileComplete" to true,
                "alertsEnabled" to true,
                "updatedAt" to FieldValue.serverTimestamp()
            )
            if (phone.isNotBlank()) data["studentPhone"] = phone.trim().take(20)

            if (isUpdate) {
                docRef.update(data).await()
            } else {
                val isAdmin = auth.currentUser?.email.equals(AcademyFormat.MAIN_ADMIN_EMAIL, ignoreCase = true) &&
                    (auth.currentUser?.isEmailVerified == true)
                data["uid"] = uid
                data["role"] = UserRole.TEACHER.name
                data["roleStatus"] = if (isAdmin) RoleStatus.APPROVED.name else RoleStatus.PENDING.name
                data["createdAt"] = FieldValue.serverTimestamp()
                docRef.set(data).await()
            }
            Result.success(Unit)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, if (isUpdate) OperationType.UPDATE else OperationType.CREATE, path)
            Result.failure(e)
        }
    }

    suspend fun saveStudentProfileAndEnrollment(
        fullName: String,
        studentPhone: String,
        parentPhone: String,
        parentName: String,
        address: String,
        board: AcademicBoard,
        grade: Int,
        stream: AcademicStream,
        branch: AcademyBranch = AcademyBranch.GGC,
        rollNumber: String,
        batchId: String,
        isUpdate: Boolean
    ): Result<Unit> {
        var path = "users/unknown"
        return try {
            val uid = requireUserId()
            path = "users/$uid"
            val cleanName = fullName.trim()
            val cleanStudentPhone = studentPhone.filter { it.isDigit() }
            val cleanParentPhone = parentPhone.filter { it.isDigit() }
            val cleanAddress = address.trim()

            require(cleanName.length in 2..100) { "Please enter your full name (2–100 characters)." }
            require(cleanStudentPhone.length in 10..15) { "Enter a valid 10-digit student mobile number." }
            require(cleanParentPhone.length in 10..15) { "Enter a valid 10-digit parent mobile number." }
            require(cleanAddress.length in 10..400) { "Please enter your complete residential address (min 10 characters)." }
            require(grade in 6..12) { "Grade must be between 6 and 12." }

            val userRef = db.collection("users").document(uid)
            val studentRef = db.collection("students").document(uid)
            val batch = db.batch()

            val userData = mutableMapOf<String, Any>(
                "displayName" to cleanName,
                "email" to (auth.currentUser?.email ?: "").take(150),
                "studentPhone" to cleanStudentPhone,
                "parentPhone" to cleanParentPhone,
                "address" to cleanAddress,
                "board" to board.name,
                "grade" to grade,
                "stream" to stream.name,
                "branch" to branch.name,
                "rollNumber" to rollNumber.trim().take(30),
                "profileComplete" to true,
                "alertsEnabled" to true,
                "updatedAt" to FieldValue.serverTimestamp()
            )

            if (isUpdate) {
                batch.update(userRef, userData)
            } else {
                userData["uid"] = uid
                userData["role"] = UserRole.STUDENT.name
                userData["roleStatus"] = RoleStatus.APPROVED.name
                userData["createdAt"] = FieldValue.serverTimestamp()
                batch.set(userRef, userData)
            }

            val existingStudent = studentRef.get().await()
            val studentData = mutableMapOf<String, Any>(
                "fullName" to cleanName,
                "rollNumber" to rollNumber.trim().take(30),
                "board" to board.name,
                "grade" to grade,
                "stream" to stream.name,
                "branch" to branch.name,
                "batchId" to batchId.trim().take(128),
                "studentPhone" to cleanStudentPhone,
                "parentName" to parentName.trim().take(100),
                "parentPhone" to cleanParentPhone,
                "address" to cleanAddress,
                "updatedAt" to FieldValue.serverTimestamp()
            )
            if (existingStudent.exists()) {
                batch.update(studentRef, studentData)
            } else {
                studentData["ownerUid"] = uid
                studentData["totalAnnualFee"] = 0L
                studentData["paidFee"] = 0L
                studentData["feeStatus"] = FeeStatus.PENDING.name
                studentData["attendancePresent"] = 0L
                studentData["attendanceTotal"] = 0L
                studentData["createdAt"] = FieldValue.serverTimestamp()
                batch.set(studentRef, studentData)
            }

            batch.commit().await()
            Result.success(Unit)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, OperationType.WRITE, path)
            Result.failure(e)
        }
    }

    suspend fun updateAlertsEnabled(enabled: Boolean): Result<Unit> {
        var path = "users/unknown"
        return try {
            val uid = requireUserId()
            path = "users/$uid"
            db.collection("users").document(uid).update(
                mapOf(
                    "alertsEnabled" to enabled,
                    "updatedAt" to FieldValue.serverTimestamp()
                )
            ).await()
            Result.success(Unit)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, OperationType.UPDATE, path)
            Result.failure(e)
        }
    }

    fun observeTeacherRequests(): Flow<List<UserProfile>> = flow {
        val uid = requireUserId()
        emitAll(
            db.collection("users")
                .whereEqualTo("role", UserRole.TEACHER.name)
                .observeList("users", uid)
        )
    }

    suspend fun updateTeacherRoleStatus(targetUid: String, status: RoleStatus): Result<Unit> {
        val path = "users/$targetUid"
        return try {
            requireUserId()
            db.collection("users").document(targetUid).update(
                mapOf(
                    "roleStatus" to status.name,
                    "updatedAt" to FieldValue.serverTimestamp()
                )
            ).await()
            Result.success(Unit)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, OperationType.UPDATE, path)
            Result.failure(e)
        }
    }

    // --- Batches ---

    fun observeBatches(): Flow<List<AcademyBatch>> = flow {
        val uid = requireUserId()
        emitAll(db.collection("batches").observeList("batches", uid))
    }

    suspend fun seedAcademyBatches(): Result<Int> {
        val path = "batches"
        return try {
            val uid = requireUserId()
            val templates = listOf(
                Triple("class_6_cbse", "Class 6 Foundation • CBSE", Triple(AcademicBoard.CBSE, 6, AcademicStream.FOUNDATION)),
                Triple("class_7_icse", "Class 7 Foundation • ICSE", Triple(AcademicBoard.ICSE_ISC, 7, AcademicStream.FOUNDATION)),
                Triple("class_8_gseb", "Class 8 Foundation • GSEB", Triple(AcademicBoard.GSEB, 8, AcademicStream.FOUNDATION)),
                Triple("class_9_cbse", "Class 9 Foundation • CBSE", Triple(AcademicBoard.CBSE, 9, AcademicStream.FOUNDATION)),
                Triple("class_10_cbse", "Class 10 Boards • CBSE", Triple(AcademicBoard.CBSE, 10, AcademicStream.FOUNDATION)),
                Triple("class_10_icse", "Class 10 Boards • ICSE", Triple(AcademicBoard.ICSE_ISC, 10, AcademicStream.FOUNDATION)),
                Triple("class_10_gseb", "Class 10 Boards • GSEB", Triple(AcademicBoard.GSEB, 10, AcademicStream.FOUNDATION)),
                Triple("class_10_ib", "Class 10 MYP • IB", Triple(AcademicBoard.IB, 10, AcademicStream.FOUNDATION)),
                Triple("class_11_sci_cbse", "Class 11 Science • CBSE", Triple(AcademicBoard.CBSE, 11, AcademicStream.SCIENCE)),
                Triple("class_11_sci_gseb", "Class 11 Science • GSEB", Triple(AcademicBoard.GSEB, 11, AcademicStream.SCIENCE)),
                Triple("class_11_com_gseb", "Class 11 Commerce • GSEB", Triple(AcademicBoard.GSEB, 11, AcademicStream.COMMERCE)),
                Triple("class_11_com_isc", "Class 11 Commerce • ISC", Triple(AcademicBoard.ICSE_ISC, 11, AcademicStream.COMMERCE)),
                Triple("class_11_hum_ib", "Class 11 Humanities • IB DP", Triple(AcademicBoard.IB, 11, AcademicStream.HUMANITIES)),
                Triple("class_12_sci_cbse", "Class 12 Science • CBSE", Triple(AcademicBoard.CBSE, 12, AcademicStream.SCIENCE)),
                Triple("class_12_sci_gseb", "Class 12 Science • GSEB", Triple(AcademicBoard.GSEB, 12, AcademicStream.SCIENCE)),
                Triple("class_12_com_cbse", "Class 12 Commerce • CBSE", Triple(AcademicBoard.CBSE, 12, AcademicStream.COMMERCE)),
                Triple("class_12_com_gseb", "Class 12 Commerce • GSEB", Triple(AcademicBoard.GSEB, 12, AcademicStream.COMMERCE)),
                Triple("class_12_com_isc", "Class 12 Commerce • ISC", Triple(AcademicBoard.ICSE_ISC, 12, AcademicStream.COMMERCE)),
                Triple("class_12_hum_ib", "Class 12 Humanities • IB DP", Triple(AcademicBoard.IB, 12, AcademicStream.HUMANITIES))
            )

            val batch = db.batch()
            var createdCount = 0
            AcademyBranch.entries.forEach { branch ->
                templates.forEach { (baseId, baseName, meta) ->
                    val (board, grade, stream) = meta
                    val subjects = when (stream) {
                        AcademicStream.FOUNDATION -> "Maths, Science, English, Social Studies"
                        AcademicStream.SCIENCE -> "Physics, Chemistry, Maths / Biology"
                        AcademicStream.COMMERCE -> "Accountancy, Economics, Business Studies"
                        AcademicStream.HUMANITIES -> "History, Political Science, Psychology, English"
                    }
                    val schedule = when (branch) {
                        AcademyBranch.GOTA -> if (grade <= 9) "Mon–Fri • 3:30 PM – 5:00 PM" else "Mon–Sat • 5:15 PM – 7:15 PM"
                        AcademyBranch.NEW_RANIP -> if (grade <= 9) "Mon–Fri • 4:30 PM – 6:00 PM" else "Mon–Sat • 6:15 PM – 8:15 PM"
                        AcademyBranch.GGC -> if (grade <= 9) "Mon–Fri • 4:00 PM – 5:30 PM" else "Mon–Sat • 5:45 PM – 7:45 PM"
                    }
                    val docId = "${baseId}_${branch.name.lowercase()}"
                    val ref = db.collection("batches").document(docId)
                    batch.set(
                        ref,
                        mapOf(
                            "name" to "$baseName (${branch.shortLabel})",
                            "board" to board.name,
                            "grade" to grade,
                            "stream" to stream.name,
                            "branch" to branch.name,
                            "schedule" to schedule,
                            "subjects" to subjects,
                            "teacherUid" to uid,
                            "createdAt" to FieldValue.serverTimestamp(),
                            "updatedAt" to FieldValue.serverTimestamp()
                        )
                    )
                    createdCount++
                }
            }
            batch.commit().await()
            Result.success(createdCount)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, OperationType.WRITE, path)
            Result.failure(e)
        }
    }

    suspend fun createBatch(
        name: String,
        board: AcademicBoard,
        grade: Int,
        stream: AcademicStream,
        branch: AcademyBranch = AcademyBranch.GGC,
        schedule: String,
        subjects: String
    ): Result<Unit> {
        val path = "batches"
        return try {
            val uid = requireUserId()
            require(name.trim().length in 2..80) { "Batch name must be 2–80 characters." }
            val ref = db.collection("batches").document()
            ref.set(
                mapOf(
                    "name" to name.trim(),
                    "board" to board.name,
                    "grade" to grade.coerceIn(6, 12),
                    "stream" to stream.name,
                    "branch" to branch.name,
                    "schedule" to schedule.trim().take(100),
                    "subjects" to subjects.trim().take(200),
                    "teacherUid" to uid,
                    "createdAt" to FieldValue.serverTimestamp(),
                    "updatedAt" to FieldValue.serverTimestamp()
                )
            ).await()
            Result.success(Unit)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, OperationType.CREATE, path)
            Result.failure(e)
        }
    }

    // --- Students ---

    fun observeAllStudents(): Flow<List<StudentRecord>> = flow {
        val uid = requireUserId()
        emitAll(db.collection("students").observeList("students", uid))
    }

    fun observeOwnStudentRecord(ownerUid: String): Flow<List<StudentRecord>> = flow {
        if (ownerUid.isBlank() || auth.currentUser?.uid != ownerUid) {
            emit(emptyList())
            return@flow
        }
        emitAll(
            db.collection("students")
                .whereEqualTo("ownerUid", ownerUid)
                .observeList("students", ownerUid)
        )
    }

    suspend fun addStudentByTeacher(
        fullName: String,
        rollNumber: String,
        board: AcademicBoard,
        grade: Int,
        stream: AcademicStream,
        branch: AcademyBranch = AcademyBranch.GGC,
        batchId: String,
        studentPhone: String,
        parentName: String,
        parentPhone: String,
        address: String,
        totalAnnualFee: Long
    ): Result<Unit> {
        val path = "students"
        return try {
            val uid = requireUserId()
            val cleanPhone = studentPhone.filter { it.isDigit() }
            val cleanParent = parentPhone.filter { it.isDigit() }
            require(fullName.trim().length in 2..100) { "Full name is required." }
            require(cleanPhone.length in 10..15) { "Valid student mobile number is required." }
            require(cleanParent.length in 10..15) { "Valid parent mobile number is required." }
            require(address.trim().length in 10..400) { "Full address is required (min 10 chars)." }

            val docRef = db.collection("students").document()
            docRef.set(
                mapOf(
                    "ownerUid" to "enrolled_${docRef.id}".take(128),
                    "fullName" to fullName.trim(),
                    "rollNumber" to rollNumber.trim().take(30),
                    "board" to board.name,
                    "grade" to grade.coerceIn(6, 12),
                    "stream" to stream.name,
                    "branch" to branch.name,
                    "batchId" to batchId.trim().take(128),
                    "studentPhone" to cleanPhone,
                    "parentName" to parentName.trim().take(100),
                    "parentPhone" to cleanParent,
                    "address" to address.trim().take(400),
                    "totalAnnualFee" to totalAnnualFee.coerceIn(0L, 5_000_000L),
                    "paidFee" to 0L,
                    "feeStatus" to FeeStatus.PENDING.name,
                    "attendancePresent" to 0L,
                    "attendanceTotal" to 0L,
                    "createdAt" to FieldValue.serverTimestamp(),
                    "updatedAt" to FieldValue.serverTimestamp()
                )
            ).await()
            Result.success(Unit)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, OperationType.CREATE, path)
            Result.failure(e)
        }
    }

    suspend fun updateStudentAnnualFee(studentId: String, totalAnnualFee: Long): Result<Unit> {
        val path = "students/$studentId"
        return try {
            requireUserId()
            val ref = db.collection("students").document(studentId)
            val snap = ref.get().await()
            val paid = (snap.getLong("paidFee") ?: 0L)
            val safeTotal = totalAnnualFee.coerceIn(0L, 5_000_000L)
            val status = AcademyFormat.computeFeeStatus(paid, safeTotal)
            ref.update(
                mapOf(
                    "totalAnnualFee" to safeTotal,
                    "feeStatus" to status.name,
                    "updatedAt" to FieldValue.serverTimestamp()
                )
            ).await()
            Result.success(Unit)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, OperationType.UPDATE, path)
            Result.failure(e)
        }
    }

    // --- Attendance ---

    fun observeAllAttendance(): Flow<List<AttendanceRecord>> = flow {
        val uid = requireUserId()
        emitAll(db.collection("attendance").observeList("attendance", uid))
    }

    fun observeOwnAttendance(ownerUid: String): Flow<List<AttendanceRecord>> = flow {
        if (ownerUid.isBlank() || auth.currentUser?.uid != ownerUid) {
            emit(emptyList())
            return@flow
        }
        emitAll(
            db.collection("attendance")
                .whereEqualTo("studentOwnerUid", ownerUid)
                .observeList("attendance", ownerUid)
        )
    }

    suspend fun saveAttendanceMarks(
        batchId: String,
        date: String,
        subject: String,
        marks: List<Pair<StudentRecord, AttendanceStatus>>
    ): Result<Unit> {
        val path = "attendance"
        return try {
            val uid = requireUserId()
            require(AcademyFormat.isValidIsoDate(date)) { "Invalid date format." }
            if (marks.isEmpty()) return Result.success(Unit)

            // Read existing records for this batch/date to adjust aggregate counters accurately
            val existingByStudent = db.collection("attendance")
                .whereEqualTo("batchId", batchId)
                .whereEqualTo("date", date)
                .get()
                .await()
                .documents
                .associate { doc -> (doc.getString("studentId") ?: "") to (doc.getString("status") ?: "") }

            val batch = db.batch()
            marks.forEach { (student, status) ->
                val recordId = AcademyFormat.sanitizeId("${batchId}_${date}_${student.id}")
                val recordRef = db.collection("attendance").document(recordId)
                val previousStatus = existingByStudent[student.id]

                val payload = mutableMapOf<String, Any>(
                    "status" to status.name,
                    "studentName" to student.fullName.take(100),
                    "rollNumber" to student.rollNumber.take(30),
                    "subject" to subject.trim().take(80),
                    "markedByUid" to uid,
                    "updatedAt" to FieldValue.serverTimestamp()
                )
                if (previousStatus == null) {
                    payload["batchId"] = batchId.take(128)
                    payload["studentId"] = student.id.take(128)
                    payload["studentOwnerUid"] = student.ownerUid.take(128)
                    payload["date"] = date
                    batch.set(recordRef, payload)
                } else {
                    batch.update(recordRef, payload)
                }

                // Update aggregate counters on the student document
                val studentRef = db.collection("students").document(student.id)
                val wasPresent = previousStatus == AttendanceStatus.PRESENT.name || previousStatus == AttendanceStatus.LATE.name
                val isNowPresent = status == AttendanceStatus.PRESENT || status == AttendanceStatus.LATE
                var presentDelta = 0L
                var totalDelta = 0L
                if (previousStatus == null) {
                    totalDelta = 1L
                    if (isNowPresent) presentDelta = 1L
                } else if (!wasPresent && isNowPresent) {
                    presentDelta = 1L
                } else if (wasPresent && !isNowPresent) {
                    presentDelta = -1L
                }
                if (presentDelta != 0L || totalDelta != 0L) {
                    val newPresent = (student.attendancePresent + presentDelta).coerceAtLeast(0L)
                    val newTotal = (student.attendanceTotal + totalDelta).coerceAtLeast(0L)
                    batch.update(
                        studentRef,
                        mapOf(
                            "attendancePresent" to newPresent,
                            "attendanceTotal" to newTotal,
                            "updatedAt" to FieldValue.serverTimestamp()
                        )
                    )
                }
            }
            batch.commit().await()
            Result.success(Unit)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, OperationType.WRITE, path)
            Result.failure(e)
        }
    }

    // --- Fee Payments ---

    fun observeAllFeePayments(): Flow<List<FeePayment>> = flow {
        val uid = requireUserId()
        emitAll(db.collection("feePayments").observeList("feePayments", uid))
    }

    fun observeOwnFeePayments(ownerUid: String): Flow<List<FeePayment>> = flow {
        if (ownerUid.isBlank() || auth.currentUser?.uid != ownerUid) {
            emit(emptyList())
            return@flow
        }
        emitAll(
            db.collection("feePayments")
                .whereEqualTo("studentOwnerUid", ownerUid)
                .observeList("feePayments", ownerUid)
        )
    }

    suspend fun recordFeePayment(
        student: StudentRecord,
        amountInr: Long,
        paymentMode: PaymentMode,
        installmentLabel: String,
        notes: String
    ): Result<String> {
        val path = "feePayments"
        return try {
            val uid = requireUserId()
            require(amountInr in 1..5_000_000L) { "Amount must be greater than ₹0." }
            require(installmentLabel.trim().length in 1..80) { "Installment label is required." }

            val receiptNo = "AA-${System.currentTimeMillis().toString().takeLast(6)}"
            val paymentRef = db.collection("feePayments").document()
            val studentRef = db.collection("students").document(student.id)

            db.runTransaction { tx ->
                val snap = tx.get(studentRef)
                val currentPaid = snap.getLong("paidFee") ?: 0L
                val totalFee = (snap.getLong("totalAnnualFee") ?: student.totalAnnualFee)
                val newPaid = (currentPaid + amountInr).coerceAtMost(5_000_000L)
                val effectiveTotal = maxOf(totalFee, newPaid)
                val newStatus = AcademyFormat.computeFeeStatus(newPaid, effectiveTotal)

                val payMap = mutableMapOf<String, Any>(
                    "studentId" to student.id,
                    "studentOwnerUid" to student.ownerUid,
                    "studentName" to student.fullName.take(100),
                    "batchId" to student.batchId.take(128),
                    "amountInr" to amountInr,
                    "paymentMode" to paymentMode.name,
                    "installmentLabel" to installmentLabel.trim().take(80),
                    "receiptNumber" to receiptNo,
                    "recordedByUid" to uid,
                    "paidAt" to FieldValue.serverTimestamp()
                )
                if (notes.isNotBlank()) payMap["notes"] = notes.trim().take(200)

                tx.set(paymentRef, payMap)
                tx.update(
                    studentRef,
                    mapOf(
                        "totalAnnualFee" to effectiveTotal,
                        "paidFee" to newPaid,
                        "feeStatus" to newStatus.name,
                        "updatedAt" to FieldValue.serverTimestamp()
                    )
                )
            }.await()
            Result.success(receiptNo)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, OperationType.WRITE, path)
            Result.failure(e)
        }
    }

    // --- Homework & Chunked Media / PDF ---

    fun observeHomework(): Flow<List<HomeworkAssignment>> = flow {
        val uid = requireUserId()
        emitAll(db.collection("homework").observeList("homework", uid))
    }

    suspend fun createHomework(
        title: String,
        instructions: String,
        subject: String,
        batchId: String,
        board: AcademicBoard,
        grade: Int,
        stream: AcademicStream,
        dueDate: String,
        submissionType: SubmissionType,
        attachment: PreparedUploadFile?,
        externalLinkUrl: String,
        authorName: String,
        alsoNotifyStudents: Boolean = true
    ): Result<Unit> {
        val path = "homework"
        return try {
            val uid = requireUserId()
            require(title.trim().length in 2..120) { "Homework title is required." }
            require(instructions.trim().isNotEmpty()) { "Homework instructions are required." }
            require(subject.trim().isNotEmpty()) { "Subject is required." }
            require(AcademyFormat.isValidIsoDate(dueDate)) { "Use due date format YYYY-MM-DD." }

            val docRef = db.collection("homework").document()
            val payload = mutableMapOf<String, Any>(
                "title" to title.trim().take(120),
                "instructions" to instructions.trim().take(1500),
                "subject" to subject.trim().take(60),
                "batchId" to batchId.take(128),
                "board" to board.name,
                "grade" to grade.coerceIn(6, 12),
                "stream" to stream.name,
                "dueDate" to dueDate,
                "submissionType" to submissionType.name,
                "attachmentSizeBytes" to (attachment?.sizeBytes ?: 0L),
                "attachmentChunkCount" to (attachment?.chunks?.size?.toLong() ?: 0L),
                "authorUid" to uid,
                "authorName" to authorName.ifBlank { "Faculty" }.take(100),
                "createdAt" to FieldValue.serverTimestamp(),
                "updatedAt" to FieldValue.serverTimestamp()
            )
            if (attachment != null) {
                payload["attachmentName"] = attachment.fileName.take(150)
                payload["attachmentMimeType"] = attachment.mimeType.take(100)
            }
            if (externalLinkUrl.isNotBlank()) {
                payload["externalLinkUrl"] = externalLinkUrl.trim().take(400)
            }
            docRef.set(payload).await()

            attachment?.chunks?.forEachIndexed { idx, chunkData ->
                docRef.collection("chunks").document("chunk_$idx").set(
                    mapOf(
                        "index" to idx,
                        "data" to chunkData,
                        "ownerUid" to uid,
                        "createdAt" to FieldValue.serverTimestamp()
                    )
                ).await()
            }

            if (alsoNotifyStudents) {
                val pdfNote = if (submissionType == SubmissionType.HOME_PDF_REQUIRED) {
                    " PDF submission from home is required."
                } else ""
                postExamUpdate(
                    title = "New Homework: ${title.trim().take(80)}",
                    message = "${subject.trim()} — Due ${AcademyFormat.formatDisplayDate(dueDate)}.$pdfNote ${instructions.trim().take(180)}",
                    category = UpdateCategory.HOMEWORK_POSTED,
                    targetBoard = board.name,
                    targetGrade = grade,
                    targetStream = stream.name,
                    batchId = batchId,
                    examDate = dueDate,
                    authorName = authorName,
                    important = submissionType == SubmissionType.HOME_PDF_REQUIRED
                )
            }
            Result.success(Unit)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, OperationType.CREATE, path)
            Result.failure(e)
        }
    }

    suspend fun downloadHomeworkChunks(homeworkId: String): Result<List<String>> {
        val path = "homework/$homeworkId/chunks"
        return try {
            requireUserId()
            val snap = db.collection("homework").document(homeworkId).collection("chunks").get().await()
            val chunks = snap.documents
                .sortedBy { (it.getLong("index") ?: 0L) }
                .mapNotNull { it.getString("data") }
            Result.success(chunks)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, OperationType.LIST, path)
            Result.failure(e)
        }
    }

    // --- Homework Submissions (Student PDF) ---

    fun observeAllSubmissions(): Flow<List<HomeworkSubmission>> = flow {
        val uid = requireUserId()
        emitAll(db.collection("homeworkSubmissions").observeList("homeworkSubmissions", uid))
    }

    fun observeOwnSubmissions(ownerUid: String): Flow<List<HomeworkSubmission>> = flow {
        if (ownerUid.isBlank() || auth.currentUser?.uid != ownerUid) {
            emit(emptyList())
            return@flow
        }
        emitAll(
            db.collection("homeworkSubmissions")
                .whereEqualTo("studentOwnerUid", ownerUid)
                .observeList("homeworkSubmissions", ownerUid)
        )
    }

    suspend fun submitHomeworkPdf(
        homework: HomeworkAssignment,
        student: StudentRecord,
        pdfFile: PreparedUploadFile?,
        externalLinkUrl: String,
        studentNote: String
    ): Result<Unit> {
        val uid = auth.currentUser?.uid ?: return Result.failure(IllegalStateException("Sign in required."))
        val subId = AcademyFormat.sanitizeId("${homework.id}_${uid}")
        val path = "homeworkSubmissions/$subId"
        return try {
            require(pdfFile != null || externalLinkUrl.isNotBlank()) {
                "Please upload a PDF file or attach a Drive PDF link."
            }
            if (pdfFile != null) {
                require(pdfFile.mimeType == "application/pdf") { "Only PDF files are allowed for submissions." }
            }

            val docRef = db.collection("homeworkSubmissions").document(subId)
            val existing = docRef.get().await()

            val payload = mutableMapOf<String, Any>(
                "fileSizeBytes" to (pdfFile?.sizeBytes ?: 0L),
                "chunkCount" to (pdfFile?.chunks?.size?.toLong() ?: 0L),
                "status" to SubmissionStatus.SUBMITTED.name,
                "submittedAt" to FieldValue.serverTimestamp(),
                "updatedAt" to FieldValue.serverTimestamp()
            )
            if (pdfFile != null) {
                payload["fileName"] = pdfFile.fileName.take(150)
                payload["mimeType"] = "application/pdf"
            }
            if (externalLinkUrl.isNotBlank()) {
                payload["externalLinkUrl"] = externalLinkUrl.trim().take(400)
            }
            if (studentNote.isNotBlank()) {
                payload["studentNote"] = studentNote.trim().take(400)
            }

            if (existing.exists()) {
                docRef.update(payload).await()
            } else {
                payload["homeworkId"] = homework.id
                payload["batchId"] = homework.batchId.take(128)
                payload["studentId"] = student.id
                payload["studentOwnerUid"] = uid
                payload["studentName"] = student.fullName.take(100)
                payload["rollNumber"] = student.rollNumber.take(30)
                docRef.set(payload).await()
            }

            if (pdfFile != null) {
                // Clean old chunks if resubmitting fewer chunks
                val oldChunks = docRef.collection("chunks")
                    .whereEqualTo("ownerUid", uid)
                    .get()
                    .await()
                oldChunks.documents.forEach { oldDoc ->
                    val oldIdx = oldDoc.id.removePrefix("chunk_").toIntOrNull() ?: -1
                    if (oldIdx >= pdfFile.chunks.size) {
                        oldDoc.reference.delete().await()
                    }
                }
                pdfFile.chunks.forEachIndexed { idx, chunkData ->
                    docRef.collection("chunks").document("chunk_$idx").set(
                        mapOf(
                            "index" to idx,
                            "data" to chunkData,
                            "ownerUid" to uid,
                            "createdAt" to FieldValue.serverTimestamp()
                        )
                    ).await()
                }
            }
            Result.success(Unit)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, OperationType.WRITE, path)
            Result.failure(e)
        }
    }

    suspend fun downloadSubmissionChunks(submissionId: String, studentOwnerUid: String, isTeacher: Boolean): Result<List<String>> {
        val path = "homeworkSubmissions/$submissionId/chunks"
        return try {
            val uid = requireUserId()
            val colRef = db.collection("homeworkSubmissions").document(submissionId).collection("chunks")
            val query = if (isTeacher) colRef else colRef.whereEqualTo("ownerUid", uid)
            val snap = query.get().await()
            val chunks = snap.documents
                .sortedBy { (it.getLong("index") ?: 0L) }
                .mapNotNull { it.getString("data") }
            Result.success(chunks)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, OperationType.LIST, path)
            Result.failure(e)
        }
    }

    suspend fun reviewSubmission(
        submissionId: String,
        status: SubmissionStatus,
        feedback: String
    ): Result<Unit> {
        val path = "homeworkSubmissions/$submissionId"
        return try {
            requireUserId()
            db.collection("homeworkSubmissions").document(submissionId).update(
                mapOf(
                    "status" to status.name,
                    "teacherFeedback" to feedback.trim().take(500),
                    "reviewedAt" to FieldValue.serverTimestamp(),
                    "updatedAt" to FieldValue.serverTimestamp()
                )
            ).await()
            Result.success(Unit)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, OperationType.UPDATE, path)
            Result.failure(e)
        }
    }

    // --- Test Results ---

    fun observeAllTestResults(): Flow<List<TestResult>> = flow {
        val uid = requireUserId()
        emitAll(db.collection("testResults").observeList("testResults", uid))
    }

    fun observeOwnTestResults(ownerUid: String): Flow<List<TestResult>> = flow {
        if (ownerUid.isBlank() || auth.currentUser?.uid != ownerUid) {
            emit(emptyList())
            return@flow
        }
        emitAll(
            db.collection("testResults")
                .whereEqualTo("studentOwnerUid", ownerUid)
                .observeList("testResults", ownerUid)
        )
    }

    suspend fun publishTestResults(
        testTitle: String,
        subject: String,
        batchId: String,
        board: AcademicBoard,
        grade: Int,
        stream: AcademicStream,
        maxMarks: Double,
        examDate: String,
        entries: List<Triple<StudentRecord, Double, String>>,
        authorName: String
    ): Result<Unit> {
        val path = "testResults"
        return try {
            val uid = requireUserId()
            require(testTitle.trim().length in 2..120) { "Test title is required." }
            require(maxMarks > 0.0) { "Max marks must be greater than zero." }
            require(AcademyFormat.isValidIsoDate(examDate)) { "Invalid exam date." }
            require(entries.isNotEmpty()) { "Enter marks for at least one student." }

            val batch = db.batch()
            entries.forEach { (student, marks, remarks) ->
                val safeMarks = marks.coerceIn(0.0, maxMarks)
                val pct = ((safeMarks / maxMarks) * 1000.0).roundToLong() / 10.0
                val gradeLabel = AcademyFormat.computeGradeLabel(pct)
                val docId = AcademyFormat.sanitizeId("${testTitle.take(20)}_${examDate}_${student.id}")
                val ref = db.collection("testResults").document(docId)
                val map = mutableMapOf<String, Any>(
                    "testTitle" to testTitle.trim().take(120),
                    "subject" to subject.trim().take(60),
                    "batchId" to batchId.take(128),
                    "board" to board.name,
                    "grade" to grade.coerceIn(6, 12),
                    "stream" to stream.name,
                    "studentId" to student.id,
                    "studentOwnerUid" to student.ownerUid,
                    "studentName" to student.fullName.take(100),
                    "marksObtained" to safeMarks,
                    "maxMarks" to maxMarks,
                    "percentage" to pct,
                    "gradeLabel" to gradeLabel,
                    "examDate" to examDate,
                    "publishedByUid" to uid,
                    "createdAt" to FieldValue.serverTimestamp(),
                    "updatedAt" to FieldValue.serverTimestamp()
                )
                if (remarks.isNotBlank()) map["remarks"] = remarks.trim().take(300)
                batch.set(ref, map)
            }
            batch.commit().await()

            postExamUpdate(
                title = "Results Published: ${testTitle.trim().take(80)}",
                message = "$subject marks for ${AcademyFormat.batchDisplayLabel(board, grade, stream)} are now live in your Results tab.",
                category = UpdateCategory.RESULT_PUBLISHED,
                targetBoard = board.name,
                targetGrade = grade,
                targetStream = stream.name,
                batchId = batchId,
                examDate = examDate,
                authorName = authorName,
                important = true
            )
            Result.success(Unit)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, OperationType.WRITE, path)
            Result.failure(e)
        }
    }

    // --- Exam Updates ---

    fun observeExamUpdates(): Flow<List<ExamUpdate>> = flow {
        val uid = requireUserId()
        emitAll(db.collection("examUpdates").observeList("examUpdates", uid))
    }

    suspend fun postExamUpdate(
        title: String,
        message: String,
        category: UpdateCategory,
        targetBoard: String,
        targetGrade: Int,
        targetStream: String,
        batchId: String,
        examDate: String,
        authorName: String,
        important: Boolean
    ): Result<Unit> {
        val path = "examUpdates"
        return try {
            val uid = requireUserId()
            require(title.trim().length in 2..120) { "Update title is required." }
            require(message.trim().length in 2..1500) { "Update message is required." }

            val ref = db.collection("examUpdates").document()
            val map = mutableMapOf<String, Any>(
                "title" to title.trim().take(120),
                "message" to message.trim().take(1500),
                "category" to category.name,
                "targetBoard" to targetBoard,
                "targetGrade" to if (targetGrade in 6..12) targetGrade else 0,
                "targetStream" to targetStream,
                "authorUid" to uid,
                "authorName" to authorName.ifBlank { "MIT Sir's Faculty" }.take(100),
                "important" to important,
                "createdAt" to FieldValue.serverTimestamp()
            )
            if (batchId.isNotBlank()) map["batchId"] = batchId.take(128)
            if (examDate.isNotBlank()) map["examDate"] = examDate.take(20)
            ref.set(map).await()
            Result.success(Unit)
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            handleFirestoreError(e, OperationType.CREATE, path)
            Result.failure(e)
        }
    }
}

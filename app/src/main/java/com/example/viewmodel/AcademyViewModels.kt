package com.example.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.data.AcademyBatch
import com.example.data.AcademyBranch
import com.example.data.AcademyRepository
import com.example.data.AcademicBoard
import com.example.data.AcademicStream
import com.example.data.AttendanceRecord
import com.example.data.AttendanceStatus
import com.example.data.ExamUpdate
import com.example.data.FeePayment
import com.example.data.HomeworkAssignment
import com.example.data.HomeworkSubmission
import com.example.data.PaymentMode
import com.example.data.RoleStatus
import com.example.data.StudentRecord
import com.example.data.SubmissionStatus
import com.example.data.SubmissionType
import com.example.data.TestResult
import com.example.data.UiState
import com.example.data.UpdateCategory
import com.example.data.UserProfile
import com.example.data.extractFirestoreErrorMessage
import com.example.util.PreparedUploadFile
import com.google.firebase.firestore.FirebaseFirestoreException
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.catch
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

private fun <T> Flow<T>.toUiStateFlow(
    scope: kotlinx.coroutines.CoroutineScope,
    fallbackError: String
): StateFlow<UiState<T>> = this
    .map<T, UiState<T>> { UiState.Success(it) }
    .catch { error ->
        val fsError = generateSequence(error) { it.cause }
            .filterIsInstance<FirebaseFirestoreException>()
            .firstOrNull()
        if (fsError == null && error is CancellationException) throw error
        emit(UiState.Error(extractFirestoreErrorMessage(fsError ?: error, fallbackError)))
    }
    .stateIn(
        scope = scope,
        started = SharingStarted.WhileSubscribed(5000L),
        initialValue = UiState.Loading
    )

class ProfileViewModel(
    private val uid: String,
    private val repository: AcademyRepository
) : ViewModel() {

    val profileState: StateFlow<UiState<UserProfile?>> =
        repository.observeUserProfile(uid).toUiStateFlow(viewModelScope, "Failed to load profile.")

    val batchesState: StateFlow<UiState<List<AcademyBatch>>> =
        repository.observeBatches().toUiStateFlow(viewModelScope, "Failed to load batches.")

    private val _busy = MutableStateFlow(false)
    val busy: StateFlow<Boolean> = _busy.asStateFlow()

    private val _feedback = MutableStateFlow<String?>(null)
    val feedback: StateFlow<String?> = _feedback.asStateFlow()

    fun clearFeedback() {
        _feedback.value = null
    }

    fun saveTeacher(
        fullName: String,
        phone: String,
        subjects: String,
        branch: AcademyBranch = AcademyBranch.GGC,
        isUpdate: Boolean,
        onDone: () -> Unit = {}
    ) {
        viewModelScope.launch {
            _busy.value = true
            val result = repository.saveTeacherProfile(fullName, phone, subjects, branch, isUpdate)
            _busy.value = false
            result.onSuccess {
                _feedback.value = if (isUpdate) "Profile updated." else "Request submitted."
                onDone()
            }.onFailure {
                _feedback.value = extractFirestoreErrorMessage(it, "Could not save teacher profile.")
            }
        }
    }

    fun saveStudent(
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
        isUpdate: Boolean,
        onDone: () -> Unit = {}
    ) {
        viewModelScope.launch {
            _busy.value = true
            val result = repository.saveStudentProfileAndEnrollment(
                fullName = fullName,
                studentPhone = studentPhone,
                parentPhone = parentPhone,
                parentName = parentName,
                address = address,
                board = board,
                grade = grade,
                stream = stream,
                branch = branch,
                rollNumber = rollNumber,
                batchId = batchId,
                isUpdate = isUpdate
            )
            _busy.value = false
            result.onSuccess {
                _feedback.value = if (isUpdate) "Student profile saved." else "Registration complete!"
                onDone()
            }.onFailure {
                _feedback.value = extractFirestoreErrorMessage(it, "Could not save student profile.")
            }
        }
    }

    fun toggleAlerts(enabled: Boolean) {
        viewModelScope.launch {
            repository.updateAlertsEnabled(enabled).onFailure {
                _feedback.value = extractFirestoreErrorMessage(it, "Failed to update notification setting.")
            }
        }
    }
}

class TeacherViewModel(
    private val repository: AcademyRepository,
    private val isMainAdmin: Boolean = false
) : ViewModel() {

    val teacherRequestsState: StateFlow<UiState<List<UserProfile>>> =
        if (isMainAdmin) {
            repository.observeTeacherRequests().toUiStateFlow(viewModelScope, "Failed to load teacher access requests.")
        } else {
            MutableStateFlow<UiState<List<UserProfile>>>(UiState.Success(emptyList())).asStateFlow()
        }

    val batchesState: StateFlow<UiState<List<AcademyBatch>>> =
        repository.observeBatches().toUiStateFlow(viewModelScope, "Failed to load batches.")

    val studentsState: StateFlow<UiState<List<StudentRecord>>> =
        repository.observeAllStudents().toUiStateFlow(viewModelScope, "Failed to load students.")

    val attendanceState: StateFlow<UiState<List<AttendanceRecord>>> =
        repository.observeAllAttendance().toUiStateFlow(viewModelScope, "Failed to load attendance.")

    val feePaymentsState: StateFlow<UiState<List<FeePayment>>> =
        repository.observeAllFeePayments().toUiStateFlow(viewModelScope, "Failed to load fee receipts.")

    val homeworkState: StateFlow<UiState<List<HomeworkAssignment>>> =
        repository.observeHomework().toUiStateFlow(viewModelScope, "Failed to load homework.")

    val submissionsState: StateFlow<UiState<List<HomeworkSubmission>>> =
        repository.observeAllSubmissions().toUiStateFlow(viewModelScope, "Failed to load submissions.")

    val resultsState: StateFlow<UiState<List<TestResult>>> =
        repository.observeAllTestResults().toUiStateFlow(viewModelScope, "Failed to load test results.")

    val updatesState: StateFlow<UiState<List<ExamUpdate>>> =
        repository.observeExamUpdates().toUiStateFlow(viewModelScope, "Failed to load exam updates.")

    private val _busy = MutableStateFlow(false)
    val busy: StateFlow<Boolean> = _busy.asStateFlow()

    private val _message = MutableStateFlow<String?>(null)
    val message: StateFlow<String?> = _message.asStateFlow()

    fun updateTeacherStatus(targetUid: String, teacherName: String, status: RoleStatus) {
        if (!isMainAdmin) return
        viewModelScope.launch {
            _busy.value = true
            repository.updateTeacherRoleStatus(targetUid, status)
                .onSuccess {
                    val label = when (status) {
                        RoleStatus.APPROVED -> "approved"
                        RoleStatus.REJECTED -> "declined"
                        RoleStatus.PENDING -> "moved to pending"
                    }
                    _message.value = "$teacherName $label."
                }
                .onFailure { _message.value = extractFirestoreErrorMessage(it, "Could not update teacher access.") }
            _busy.value = false
        }
    }

    fun clearMessage() {
        _message.value = null
    }

    fun seedDefaultBatches() {
        viewModelScope.launch {
            _busy.value = true
            repository.seedAcademyBatches()
                .onSuccess { count -> _message.value = "Loaded $count branch-specific batches across GGC, Gota & New Ranip." }
                .onFailure { _message.value = extractFirestoreErrorMessage(it, "Could not load batches.") }
            _busy.value = false
        }
    }

    fun createBatch(
        name: String,
        board: AcademicBoard,
        grade: Int,
        stream: AcademicStream,
        branch: AcademyBranch = AcademyBranch.GGC,
        schedule: String,
        subjects: String,
        onSuccess: () -> Unit
    ) {
        viewModelScope.launch {
            _busy.value = true
            repository.createBatch(name, board, grade, stream, branch, schedule, subjects)
                .onSuccess {
                    _message.value = "Batch created."
                    onSuccess()
                }
                .onFailure { _message.value = extractFirestoreErrorMessage(it, "Could not create batch.") }
            _busy.value = false
        }
    }

    fun addStudent(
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
        totalAnnualFee: Long,
        onSuccess: () -> Unit
    ) {
        viewModelScope.launch {
            _busy.value = true
            repository.addStudentByTeacher(
                fullName, rollNumber, board, grade, stream, branch, batchId,
                studentPhone, parentName, parentPhone, address, totalAnnualFee
            ).onSuccess {
                _message.value = "Student enrolled."
                onSuccess()
            }.onFailure { _message.value = extractFirestoreErrorMessage(it, "Could not enroll student.") }
            _busy.value = false
        }
    }

    fun saveAttendance(
        batchId: String,
        date: String,
        subject: String,
        marks: List<Pair<StudentRecord, AttendanceStatus>>
    ) {
        viewModelScope.launch {
            _busy.value = true
            repository.saveAttendanceMarks(batchId, date, subject, marks)
                .onSuccess { _message.value = "Attendance saved for ${marks.size} students." }
                .onFailure { _message.value = extractFirestoreErrorMessage(it, "Failed to save attendance.") }
            _busy.value = false
        }
    }

    fun recordPayment(
        student: StudentRecord,
        amountInr: Long,
        paymentMode: PaymentMode,
        installmentLabel: String,
        notes: String,
        onSuccess: () -> Unit
    ) {
        viewModelScope.launch {
            _busy.value = true
            repository.recordFeePayment(student, amountInr, paymentMode, installmentLabel, notes)
                .onSuccess { receipt ->
                    _message.value = "Payment recorded • Receipt $receipt"
                    onSuccess()
                }
                .onFailure { _message.value = extractFirestoreErrorMessage(it, "Failed to record fee payment.") }
            _busy.value = false
        }
    }

    fun updateAnnualFee(studentId: String, totalFee: Long) {
        viewModelScope.launch {
            _busy.value = true
            repository.updateStudentAnnualFee(studentId, totalFee)
                .onSuccess { _message.value = "Annual fee updated." }
                .onFailure { _message.value = extractFirestoreErrorMessage(it, "Failed to update annual fee.") }
            _busy.value = false
        }
    }

    fun createHomework(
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
        onSuccess: () -> Unit
    ) {
        viewModelScope.launch {
            _busy.value = true
            repository.createHomework(
                title, instructions, subject, batchId, board, grade, stream,
                dueDate, submissionType, attachment, externalLinkUrl, authorName
            ).onSuccess {
                _message.value = "Homework sent & students notified!"
                onSuccess()
            }.onFailure { _message.value = extractFirestoreErrorMessage(it, "Failed to send homework.") }
            _busy.value = false
        }
    }

    fun reviewSubmission(submissionId: String, status: SubmissionStatus, feedback: String) {
        viewModelScope.launch {
            _busy.value = true
            repository.reviewSubmission(submissionId, status, feedback)
                .onSuccess { _message.value = "Submission marked ${status.label}." }
                .onFailure { _message.value = extractFirestoreErrorMessage(it, "Failed to save review.") }
            _busy.value = false
        }
    }

    fun publishResults(
        testTitle: String,
        subject: String,
        batchId: String,
        board: AcademicBoard,
        grade: Int,
        stream: AcademicStream,
        maxMarks: Double,
        examDate: String,
        entries: List<Triple<StudentRecord, Double, String>>,
        authorName: String,
        onSuccess: () -> Unit
    ) {
        viewModelScope.launch {
            _busy.value = true
            repository.publishTestResults(
                testTitle, subject, batchId, board, grade, stream,
                maxMarks, examDate, entries, authorName
            ).onSuccess {
                _message.value = "Results published for ${entries.size} students."
                onSuccess()
            }.onFailure { _message.value = extractFirestoreErrorMessage(it, "Failed to publish results.") }
            _busy.value = false
        }
    }

    fun postUpdate(
        title: String,
        message: String,
        category: UpdateCategory,
        targetBoard: String,
        targetGrade: Int,
        targetStream: String,
        batchId: String,
        examDate: String,
        authorName: String,
        important: Boolean,
        onSuccess: () -> Unit
    ) {
        viewModelScope.launch {
            _busy.value = true
            repository.postExamUpdate(
                title, message, category, targetBoard, targetGrade,
                targetStream, batchId, examDate, authorName, important
            ).onSuccess {
                _message.value = "Exam update broadcast live!"
                onSuccess()
            }.onFailure { _message.value = extractFirestoreErrorMessage(it, "Failed to post update.") }
            _busy.value = false
        }
    }

    suspend fun loadHomeworkChunks(homeworkId: String): Result<List<String>> =
        repository.downloadHomeworkChunks(homeworkId)

    suspend fun loadSubmissionChunks(submissionId: String, ownerUid: String): Result<List<String>> =
        repository.downloadSubmissionChunks(submissionId, ownerUid, isTeacher = true)
}

class StudentViewModel(
    private val uid: String,
    private val repository: AcademyRepository
) : ViewModel() {

    val batchesState: StateFlow<UiState<List<AcademyBatch>>> =
        repository.observeBatches().toUiStateFlow(viewModelScope, "Failed to load batches.")

    val studentRecordState: StateFlow<UiState<List<StudentRecord>>> =
        repository.observeOwnStudentRecord(uid).toUiStateFlow(viewModelScope, "Failed to load student record.")

    val attendanceState: StateFlow<UiState<List<AttendanceRecord>>> =
        repository.observeOwnAttendance(uid).toUiStateFlow(viewModelScope, "Failed to load attendance.")

    val feePaymentsState: StateFlow<UiState<List<FeePayment>>> =
        repository.observeOwnFeePayments(uid).toUiStateFlow(viewModelScope, "Failed to load receipts.")

    val homeworkState: StateFlow<UiState<List<HomeworkAssignment>>> =
        repository.observeHomework().toUiStateFlow(viewModelScope, "Failed to load homework.")

    val submissionsState: StateFlow<UiState<List<HomeworkSubmission>>> =
        repository.observeOwnSubmissions(uid).toUiStateFlow(viewModelScope, "Failed to load submissions.")

    val resultsState: StateFlow<UiState<List<TestResult>>> =
        repository.observeOwnTestResults(uid).toUiStateFlow(viewModelScope, "Failed to load test results.")

    val updatesState: StateFlow<UiState<List<ExamUpdate>>> =
        repository.observeExamUpdates().toUiStateFlow(viewModelScope, "Failed to load exam updates.")

    private val _busy = MutableStateFlow(false)
    val busy: StateFlow<Boolean> = _busy.asStateFlow()

    private val _message = MutableStateFlow<String?>(null)
    val message: StateFlow<String?> = _message.asStateFlow()

    fun clearMessage() {
        _message.value = null
    }

    fun submitPdfHomework(
        homework: HomeworkAssignment,
        student: StudentRecord,
        pdfFile: PreparedUploadFile?,
        externalLinkUrl: String,
        studentNote: String,
        onSuccess: () -> Unit
    ) {
        viewModelScope.launch {
            _busy.value = true
            repository.submitHomeworkPdf(homework, student, pdfFile, externalLinkUrl, studentNote)
                .onSuccess {
                    _message.value = "Homework PDF submitted!"
                    onSuccess()
                }
                .onFailure { _message.value = extractFirestoreErrorMessage(it, "Could not submit homework PDF.") }
            _busy.value = false
        }
    }

    suspend fun loadHomeworkChunks(homeworkId: String): Result<List<String>> =
        repository.downloadHomeworkChunks(homeworkId)

    suspend fun loadOwnSubmissionChunks(submissionId: String): Result<List<String>> =
        repository.downloadSubmissionChunks(submissionId, uid, isTeacher = false)
}

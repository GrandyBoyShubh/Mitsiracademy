package com.example.data

import androidx.annotation.Keep
import com.google.firebase.Timestamp
import com.google.firebase.firestore.DocumentId
import com.google.firebase.firestore.IgnoreExtraProperties
import com.google.firebase.firestore.ServerTimestamp
import java.text.NumberFormat
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import kotlin.math.roundToInt

sealed interface UiState<out T> {
    data object Loading : UiState<Nothing>
    data class Success<T>(val data: T) : UiState<T>
    data class Error(val message: String) : UiState<Nothing>
}

enum class UserRole(val label: String) {
    TEACHER("Admin / Teacher"),
    STUDENT("Student / Parent");

    companion object {
        fun fromRaw(raw: String?): UserRole =
            entries.firstOrNull { it.name == raw } ?: STUDENT
    }
}

enum class RoleStatus(val label: String) {
    APPROVED("Approved"),
    PENDING("Pending Approval"),
    REJECTED("Rejected");

    companion object {
        fun fromRaw(raw: String?): RoleStatus =
            entries.firstOrNull { it.name == raw } ?: PENDING
    }
}

enum class AcademicBoard(val label: String, val shortLabel: String) {
    CBSE("CBSE", "CBSE"),
    ICSE_ISC("ICSE / ISC", "ICSE/ISC"),
    GSEB("GSEB", "GSEB"),
    IB("IB", "IB");

    companion object {
        fun fromRaw(raw: String?): AcademicBoard =
            entries.firstOrNull { it.name == raw } ?: CBSE
    }
}

enum class AcademyBranch(
    val label: String,
    val shortLabel: String,
    val badgeLabel: String,
    val address: String,
    val phone: String,
    val telUri: String,
    val timings: String,
    val mapsQuery: String
) {
    GGC(
        label = "GGC (Godrej Garden City)",
        shortLabel = "GGC",
        badgeLabel = "Main Hub",
        address = "F-39 to F-44, City Square Mall (Above Sales India), Godrej Garden City, Jagatpur, Chandkheda, Ahmedabad, Gujarat – 382470",
        phone = "+91 94289 88464",
        telUri = "tel:+919428988464",
        timings = "Mon–Sat: 11:00 AM – 1:30 PM & 3:00 PM – 8:30 PM • Sun: 11:00 AM – 1:00 PM",
        mapsQuery = "geo:0,0?q=City+Square+Mall,+Godrej+Garden+City,+Jagatpur,+Chandkheda,+Ahmedabad+382470"
    ),
    GOTA(
        label = "Gota Branch",
        shortLabel = "Gota",
        badgeLabel = "New S.G. Road",
        address = "C-202, Shukan Gold, Near Vandemataram City, New S.G. Road, Gota, Ahmedabad, Gujarat",
        phone = "+91 90336 52262",
        telUri = "tel:+919033652262",
        timings = "Mon–Sat: 8:00 AM – 8:00 PM",
        mapsQuery = "geo:0,0?q=Shukan+Gold,+Near+Vandemataram+City,+New+SG+Road,+Gota,+Ahmedabad"
    ),
    NEW_RANIP(
        label = "New Ranip Branch",
        shortLabel = "New Ranip",
        badgeLabel = "Ahmedabad",
        address = "New Ranip, Ahmedabad, Gujarat",
        phone = "+91 94289 88464",
        telUri = "tel:+919428988464",
        timings = "Call +91 94289 88464 for New Ranip batch timings",
        mapsQuery = "geo:0,0?q=New+Ranip,+Ahmedabad,+Gujarat"
    );

    companion object {
        fun fromRaw(raw: String?): AcademyBranch =
            entries.firstOrNull { it.name == raw } ?: GGC
    }
}

enum class AcademicStream(val label: String) {
    FOUNDATION("Foundation"),
    SCIENCE("Science"),
    COMMERCE("Commerce"),
    HUMANITIES("Humanities");

    companion object {
        fun fromRaw(raw: String?): AcademicStream =
            entries.firstOrNull { it.name == raw } ?: FOUNDATION

        fun availableForGrade(grade: Int): List<AcademicStream> =
            if (grade in 6..10) listOf(FOUNDATION)
            else listOf(SCIENCE, COMMERCE, HUMANITIES)
    }
}

enum class AttendanceStatus(val shortLabel: String, val label: String) {
    PRESENT("P", "Present"),
    ABSENT("A", "Absent"),
    LATE("L", "Late");

    companion object {
        fun fromRaw(raw: String?): AttendanceStatus =
            entries.firstOrNull { it.name == raw } ?: PRESENT
    }
}

enum class FeeStatus(val label: String) {
    PAID("Paid"),
    PARTIAL("Partial"),
    PENDING("Pending");

    companion object {
        fun fromRaw(raw: String?): FeeStatus =
            entries.firstOrNull { it.name == raw } ?: PENDING
    }
}

enum class PaymentMode(val label: String) {
    UPI("UPI"),
    CASH("Cash"),
    BANK_TRANSFER("Bank Transfer"),
    CHEQUE("Cheque");

    companion object {
        fun fromRaw(raw: String?): PaymentMode =
            entries.firstOrNull { it.name == raw } ?: UPI
    }
}

enum class SubmissionType(val label: String) {
    HOME_PDF_REQUIRED("PDF Required"),
    OPTIONAL_PDF("Optional PDF"),
    NOTEBOOK_ONLY("Notebook Check");

    companion object {
        fun fromRaw(raw: String?): SubmissionType =
            entries.firstOrNull { it.name == raw } ?: NOTEBOOK_ONLY
    }
}

enum class SubmissionStatus(val label: String) {
    SUBMITTED("Submitted"),
    REVIEWED("Reviewed"),
    NEEDS_REVISION("Needs Revision");

    companion object {
        fun fromRaw(raw: String?): SubmissionStatus =
            entries.firstOrNull { it.name == raw } ?: SUBMITTED
    }
}

enum class UpdateCategory(val label: String) {
    EXAM_SCHEDULE("Exam Schedule"),
    RESULT_PUBLISHED("Result Published"),
    TIMETABLE_CHANGE("Timetable"),
    HOMEWORK_POSTED("Homework"),
    GENERAL("Notice");

    companion object {
        fun fromRaw(raw: String?): UpdateCategory =
            entries.firstOrNull { it.name == raw } ?: GENERAL
    }
}

@Keep
@IgnoreExtraProperties
data class UserProfile(
    @DocumentId val id: String = "",
    val uid: String = "",
    val role: String = UserRole.STUDENT.name,
    val roleStatus: String = RoleStatus.PENDING.name,
    val displayName: String = "",
    val email: String = "",
    val studentPhone: String = "",
    val parentPhone: String = "",
    val address: String = "",
    val board: String = AcademicBoard.CBSE.name,
    val grade: Long = 10L,
    val stream: String = AcademicStream.FOUNDATION.name,
    val branch: String = AcademyBranch.GGC.name,
    val rollNumber: String = "",
    val subjects: String = "",
    val profileComplete: Boolean = false,
    val alertsEnabled: Boolean = true,
    @ServerTimestamp val createdAt: Timestamp? = null,
    @ServerTimestamp val updatedAt: Timestamp? = null
) {
    val roleEnum: UserRole get() = UserRole.fromRaw(role)
    val roleStatusEnum: RoleStatus get() = RoleStatus.fromRaw(roleStatus)
    val boardEnum: AcademicBoard get() = AcademicBoard.fromRaw(board)
    val streamEnum: AcademicStream get() = AcademicStream.fromRaw(stream)
    val branchEnum: AcademyBranch get() = AcademyBranch.fromRaw(branch)
    val gradeInt: Int get() = grade.toInt().coerceIn(6, 12)
}

@Keep
@IgnoreExtraProperties
data class AcademyBatch(
    @DocumentId val id: String = "",
    val name: String = "",
    val board: String = AcademicBoard.CBSE.name,
    val grade: Long = 10L,
    val stream: String = AcademicStream.FOUNDATION.name,
    val branch: String = AcademyBranch.GGC.name,
    val schedule: String = "",
    val subjects: String = "",
    val teacherUid: String = "",
    @ServerTimestamp val createdAt: Timestamp? = null,
    @ServerTimestamp val updatedAt: Timestamp? = null
) {
    val boardEnum: AcademicBoard get() = AcademicBoard.fromRaw(board)
    val streamEnum: AcademicStream get() = AcademicStream.fromRaw(stream)
    val branchEnum: AcademyBranch get() = AcademyBranch.fromRaw(branch)
    val gradeInt: Int get() = grade.toInt().coerceIn(6, 12)
}

@Keep
@IgnoreExtraProperties
data class StudentRecord(
    @DocumentId val id: String = "",
    val ownerUid: String = "",
    val fullName: String = "",
    val rollNumber: String = "",
    val board: String = AcademicBoard.CBSE.name,
    val grade: Long = 10L,
    val stream: String = AcademicStream.FOUNDATION.name,
    val branch: String = AcademyBranch.GGC.name,
    val batchId: String = "",
    val studentPhone: String = "",
    val parentName: String = "",
    val parentPhone: String = "",
    val address: String = "",
    val totalAnnualFee: Long = 0L,
    val paidFee: Long = 0L,
    val feeStatus: String = FeeStatus.PENDING.name,
    val attendancePresent: Long = 0L,
    val attendanceTotal: Long = 0L,
    @ServerTimestamp val createdAt: Timestamp? = null,
    @ServerTimestamp val updatedAt: Timestamp? = null
) {
    val boardEnum: AcademicBoard get() = AcademicBoard.fromRaw(board)
    val streamEnum: AcademicStream get() = AcademicStream.fromRaw(stream)
    val branchEnum: AcademyBranch get() = AcademyBranch.fromRaw(branch)
    val feeStatusEnum: FeeStatus get() = FeeStatus.fromRaw(feeStatus)
    val gradeInt: Int get() = grade.toInt().coerceIn(6, 12)
    val pendingFee: Long get() = (totalAnnualFee - paidFee).coerceAtLeast(0L)
    val attendancePercent: Int
        get() = if (attendanceTotal <= 0L) 0 else ((attendancePresent.toDouble() / attendanceTotal) * 100.0).roundToInt()
}

@Keep
@IgnoreExtraProperties
data class AttendanceRecord(
    @DocumentId val id: String = "",
    val batchId: String = "",
    val studentId: String = "",
    val studentOwnerUid: String = "",
    val studentName: String = "",
    val rollNumber: String = "",
    val date: String = "",
    val status: String = AttendanceStatus.PRESENT.name,
    val subject: String = "",
    val markedByUid: String = "",
    @ServerTimestamp val updatedAt: Timestamp? = null
) {
    val statusEnum: AttendanceStatus get() = AttendanceStatus.fromRaw(status)
}

@Keep
@IgnoreExtraProperties
data class FeePayment(
    @DocumentId val id: String = "",
    val studentId: String = "",
    val studentOwnerUid: String = "",
    val studentName: String = "",
    val batchId: String = "",
    val amountInr: Long = 0L,
    val paymentMode: String = PaymentMode.UPI.name,
    val installmentLabel: String = "",
    val receiptNumber: String = "",
    val notes: String = "",
    val recordedByUid: String = "",
    @ServerTimestamp val paidAt: Timestamp? = null
) {
    val paymentModeEnum: PaymentMode get() = PaymentMode.fromRaw(paymentMode)
}

@Keep
@IgnoreExtraProperties
data class HomeworkAssignment(
    @DocumentId val id: String = "",
    val title: String = "",
    val instructions: String = "",
    val subject: String = "",
    val batchId: String = "",
    val board: String = AcademicBoard.CBSE.name,
    val grade: Long = 10L,
    val stream: String = AcademicStream.FOUNDATION.name,
    val dueDate: String = "",
    val submissionType: String = SubmissionType.HOME_PDF_REQUIRED.name,
    val attachmentName: String = "",
    val attachmentMimeType: String = "",
    val attachmentSizeBytes: Long = 0L,
    val attachmentChunkCount: Long = 0L,
    val externalLinkUrl: String = "",
    val authorUid: String = "",
    val authorName: String = "",
    @ServerTimestamp val createdAt: Timestamp? = null,
    @ServerTimestamp val updatedAt: Timestamp? = null
) {
    val boardEnum: AcademicBoard get() = AcademicBoard.fromRaw(board)
    val streamEnum: AcademicStream get() = AcademicStream.fromRaw(stream)
    val submissionTypeEnum: SubmissionType get() = SubmissionType.fromRaw(submissionType)
    val hasEmbeddedAttachment: Boolean get() = attachmentChunkCount > 0L && attachmentName.isNotBlank()
    val isImageAttachment: Boolean get() = attachmentMimeType.startsWith("image/")
    val isPdfAttachment: Boolean get() = attachmentMimeType == "application/pdf"
    val gradeInt: Int get() = grade.toInt().coerceIn(6, 12)
}

@Keep
@IgnoreExtraProperties
data class HomeworkSubmission(
    @DocumentId val id: String = "",
    val homeworkId: String = "",
    val batchId: String = "",
    val studentId: String = "",
    val studentOwnerUid: String = "",
    val studentName: String = "",
    val rollNumber: String = "",
    val fileName: String = "",
    val mimeType: String = "application/pdf",
    val fileSizeBytes: Long = 0L,
    val chunkCount: Long = 0L,
    val externalLinkUrl: String = "",
    val studentNote: String = "",
    val status: String = SubmissionStatus.SUBMITTED.name,
    val teacherFeedback: String = "",
    @ServerTimestamp val submittedAt: Timestamp? = null,
    val reviewedAt: Timestamp? = null,
    @ServerTimestamp val updatedAt: Timestamp? = null
) {
    val statusEnum: SubmissionStatus get() = SubmissionStatus.fromRaw(status)
    val hasEmbeddedPdf: Boolean get() = chunkCount > 0L && fileName.isNotBlank()
}

@Keep
@IgnoreExtraProperties
data class TestResult(
    @DocumentId val id: String = "",
    val testTitle: String = "",
    val subject: String = "",
    val batchId: String = "",
    val board: String = AcademicBoard.CBSE.name,
    val grade: Long = 10L,
    val stream: String = AcademicStream.FOUNDATION.name,
    val studentId: String = "",
    val studentOwnerUid: String = "",
    val studentName: String = "",
    val marksObtained: Double = 0.0,
    val maxMarks: Double = 100.0,
    val percentage: Double = 0.0,
    val gradeLabel: String = "",
    val examDate: String = "",
    val remarks: String = "",
    val publishedByUid: String = "",
    @ServerTimestamp val createdAt: Timestamp? = null,
    @ServerTimestamp val updatedAt: Timestamp? = null
) {
    val boardEnum: AcademicBoard get() = AcademicBoard.fromRaw(board)
    val streamEnum: AcademicStream get() = AcademicStream.fromRaw(stream)
    val gradeInt: Int get() = grade.toInt().coerceIn(6, 12)
}

@Keep
@IgnoreExtraProperties
data class ExamUpdate(
    @DocumentId val id: String = "",
    val title: String = "",
    val message: String = "",
    val category: String = UpdateCategory.GENERAL.name,
    val targetBoard: String = "ALL",
    val targetGrade: Long = 0L,
    val targetStream: String = "ALL",
    val batchId: String = "",
    val examDate: String = "",
    val authorUid: String = "",
    val authorName: String = "",
    val important: Boolean = false,
    @ServerTimestamp val createdAt: Timestamp? = null
) {
    val categoryEnum: UpdateCategory get() = UpdateCategory.fromRaw(category)
    val targetGradeInt: Int get() = targetGrade.toInt()
}

object AcademyFormat {
    const val MAIN_ADMIN_EMAIL = "akashedit11@gmail.com"
    const val USERNAME_EMAIL_DOMAIN = "users.anadkatacademy.app"
    private val usernameRegex = Regex("^[a-z0-9._-]{3,24}$")
    private val isoDate = SimpleDateFormat("yyyy-MM-dd", Locale.US)
    private val displayDate = SimpleDateFormat("dd MMM yyyy", Locale.getDefault())
    private val inrFormatter = NumberFormat.getCurrencyInstance(Locale("en", "IN")).apply {
        maximumFractionDigits = 0
    }

    fun normalizeUsername(raw: String): String = raw.trim().lowercase(Locale.US)

    fun isValidUsername(raw: String): Boolean {
        val clean = normalizeUsername(raw)
        return clean.matches(usernameRegex) &&
            !clean.startsWith(".") &&
            !clean.endsWith(".") &&
            !clean.contains("..")
    }

    fun usernameToAuthEmail(raw: String): String =
        "${normalizeUsername(raw)}@$USERNAME_EMAIL_DOMAIN"

    fun formatAccountLabel(rawEmail: String): String {
        val suffix = "@$USERNAME_EMAIL_DOMAIN"
        return if (rawEmail.endsWith(suffix, ignoreCase = true)) {
            "@${rawEmail.substring(0, rawEmail.length - suffix.length)}"
        } else {
            rawEmail
        }
    }

    fun todayIso(): String = isoDate.format(Date())

    fun formatInr(amount: Long): String = inrFormatter.format(amount)

    fun formatDisplayDate(iso: String): String {
        if (iso.isBlank()) return ""
        return try {
            val parsed = isoDate.parse(iso)
            if (parsed != null) displayDate.format(parsed) else iso
        } catch (_: Exception) {
            iso
        }
    }

    fun formatTimestamp(ts: Timestamp?): String {
        if (ts == null) return "Just now"
        return displayDate.format(ts.toDate())
    }

    fun formatFileSize(bytes: Long): String {
        if (bytes <= 0L) return "0 KB"
        return if (bytes < 1024L * 1024L) {
            "${(bytes / 1024.0).coerceAtLeast(1.0).roundToInt()} KB"
        } else {
            String.format(Locale.US, "%.2f MB", bytes / (1024.0 * 1024.0))
        }
    }

    fun computeGradeLabel(percentage: Double): String = when {
        percentage >= 90.0 -> "A+"
        percentage >= 80.0 -> "A"
        percentage >= 70.0 -> "B+"
        percentage >= 60.0 -> "B"
        percentage >= 50.0 -> "C"
        else -> "Needs Focus"
    }

    fun sanitizeId(raw: String): String =
        raw.replace(Regex("[^a-zA-Z0-9_\\-]"), "_").take(120)

    fun isValidPhone(phone: String): Boolean =
        phone.filter { it.isDigit() }.length in 10..15

    fun isValidIsoDate(date: String): Boolean =
        date.matches(Regex("^[0-9]{4}-[0-9]{2}-[0-9]{2}$"))

    fun computeFeeStatus(paidFee: Long, totalAnnualFee: Long): FeeStatus = when {
        totalAnnualFee > 0L && paidFee >= totalAnnualFee -> FeeStatus.PAID
        paidFee > 0L -> FeeStatus.PARTIAL
        else -> FeeStatus.PENDING
    }

    fun batchDisplayLabel(
        board: AcademicBoard,
        grade: Int,
        stream: AcademicStream,
        branch: AcademyBranch? = null
    ): String {
        val base = if (grade in 6..10) "Class $grade • ${board.shortLabel}"
        else "Class $grade ${stream.label} • ${board.shortLabel}"
        return if (branch != null) "$base (${branch.shortLabel})" else base
    }
}

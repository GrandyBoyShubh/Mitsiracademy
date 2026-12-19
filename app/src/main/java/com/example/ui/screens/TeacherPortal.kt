package com.example.ui.screens

import android.content.Intent
import android.net.Uri
import android.widget.Toast
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.Logout
import androidx.compose.material.icons.rounded.Add
import androidx.compose.material.icons.rounded.AdminPanelSettings
import androidx.compose.material.icons.rounded.Analytics
import androidx.compose.material.icons.rounded.Assignment
import androidx.compose.material.icons.rounded.Campaign
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.ChevronLeft
import androidx.compose.material.icons.rounded.ChevronRight
import androidx.compose.material.icons.rounded.Close
import androidx.compose.material.icons.rounded.EventAvailable
import androidx.compose.material.icons.rounded.Groups
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.Payments
import androidx.compose.material.icons.rounded.PendingActions
import androidx.compose.material.icons.rounded.School
import androidx.compose.material.icons.rounded.Search
import androidx.compose.material.icons.rounded.WarningAmber
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FloatingActionButton
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.NavigationRail
import androidx.compose.material3.NavigationRailItem
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.minimumInteractiveComponentSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.example.data.AcademyBatch
import com.example.data.AcademyBranch
import com.example.data.AcademyFormat
import com.example.data.AcademicBoard
import com.example.data.AttendanceRecord
import com.example.data.AttendanceStatus
import com.example.data.ExamUpdate
import com.example.data.FeePayment
import com.example.data.FeeStatus
import com.example.data.HomeworkAssignment
import com.example.data.HomeworkSubmission
import com.example.data.RoleStatus
import com.example.data.StudentRecord
import com.example.data.SubmissionStatus
import com.example.data.SubmissionType
import com.example.data.TestResult
import com.example.data.UiState
import com.example.data.UserProfile
import com.example.ui.components.AcademyCard
import com.example.ui.components.AcademyHeroBanner
import com.example.ui.components.AttachmentPreviewChip
import com.example.ui.components.AttendanceDonutRing
import com.example.ui.components.BarChartDatum
import com.example.ui.components.BarComparisonChart
import com.example.ui.components.EmptyStateView
import com.example.ui.components.ErrorNoticeCard
import com.example.ui.components.FeeCollectionProgressBar
import com.example.ui.components.KpiMetricCard
import com.example.ui.components.LoadingCenter
import com.example.ui.components.StatusPill
import com.example.ui.theme.AcademyTheme
import com.example.ui.theme.ThemeModeIconButton
import com.example.util.MediaFileHelper
import com.example.viewmodel.TeacherViewModel
import kotlinx.coroutines.launch
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import kotlin.math.roundToInt

private enum class TeacherTab(val label: String, val icon: ImageVector) {
    ANALYTICS("Analytics", Icons.Rounded.Analytics),
    ATTENDANCE("Attendance", Icons.Rounded.EventAvailable),
    FEES("Fees & List", Icons.Rounded.Groups),
    HUB("HW & Exams", Icons.Rounded.Assignment)
}

@Composable
fun TeacherPortal(
    profile: UserProfile,
    isMainAdmin: Boolean = false,
    viewModel: TeacherViewModel,
    onSignOut: () -> Unit
) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val snackbarHostState = remember { SnackbarHostState() }

    val teacherRequestsState by viewModel.teacherRequestsState.collectAsStateWithLifecycle()
    val batchesState by viewModel.batchesState.collectAsStateWithLifecycle()
    val studentsState by viewModel.studentsState.collectAsStateWithLifecycle()
    val attendanceState by viewModel.attendanceState.collectAsStateWithLifecycle()
    val paymentsState by viewModel.feePaymentsState.collectAsStateWithLifecycle()
    val homeworkState by viewModel.homeworkState.collectAsStateWithLifecycle()
    val submissionsState by viewModel.submissionsState.collectAsStateWithLifecycle()
    val resultsState by viewModel.resultsState.collectAsStateWithLifecycle()
    val updatesState by viewModel.updatesState.collectAsStateWithLifecycle()
    val busy by viewModel.busy.collectAsStateWithLifecycle()
    val message by viewModel.message.collectAsStateWithLifecycle()

    LaunchedEffect(message) {
        if (message != null) {
            snackbarHostState.showSnackbar(message!!)
            viewModel.clearMessage()
        }
    }

    var activeTab by remember { mutableStateOf(TeacherTab.ANALYTICS) }
    var hubSubTab by remember { mutableIntStateOf(0) } // 0 = HW, 1 = Results, 2 = Updates
    var showAddStudent by remember { mutableStateOf(false) }
    var selectedStudent by remember { mutableStateOf<StudentRecord?>(null) }
    var showCreateHomework by remember { mutableStateOf(false) }
    var reviewingHomework by remember { mutableStateOf<HomeworkAssignment?>(null) }
    var showPublishResults by remember { mutableStateOf(false) }
    var showPostUpdate by remember { mutableStateOf(false) }
    var showAbout by remember { mutableStateOf(false) }

    val teacherRequests = (teacherRequestsState as? UiState.Success)?.data.orEmpty()
    val batches = (batchesState as? UiState.Success)?.data.orEmpty()
    val students = (studentsState as? UiState.Success)?.data.orEmpty()
    val attendance = (attendanceState as? UiState.Success)?.data.orEmpty()
    val payments = (paymentsState as? UiState.Success)?.data.orEmpty()
    val homeworkList = (homeworkState as? UiState.Success)?.data.orEmpty()
    val submissions = (submissionsState as? UiState.Success)?.data.orEmpty()
    val results = (resultsState as? UiState.Success)?.data.orEmpty()
    val updates = (updatesState as? UiState.Success)?.data.orEmpty()

    // Keep selectedStudent fresh when live updates arrive
    val liveSelectedStudent = selectedStudent?.let { sel -> students.firstOrNull { it.id == sel.id } ?: sel }

    BoxWithConstraints(modifier = Modifier.fillMaxSize()) {
        val useRail = maxWidth >= 700.dp

        Scaffold(
            contentWindowInsets = WindowInsets.safeDrawing,
            snackbarHost = { SnackbarHost(snackbarHostState) },
            bottomBar = {
                if (!useRail) {
                    NavigationBar(containerColor = MaterialTheme.colorScheme.surface) {
                        TeacherTab.entries.forEach { tab ->
                            NavigationBarItem(
                                selected = activeTab == tab,
                                onClick = { activeTab = tab },
                                icon = { Icon(tab.icon, contentDescription = tab.label) },
                                label = { Text(tab.label, maxLines = 1) },
                                modifier = Modifier.testTag("teacher_tab_${tab.name.lowercase()}")
                            )
                        }
                    }
                }
            },
            floatingActionButton = {
                when (activeTab) {
                    TeacherTab.FEES -> FloatingActionButton(
                        onClick = { showAddStudent = true },
                        containerColor = MaterialTheme.colorScheme.primary,
                        modifier = Modifier.testTag("fab_add_student")
                    ) { Icon(Icons.Rounded.Add, contentDescription = "Enroll student") }
                    TeacherTab.HUB -> FloatingActionButton(
                        onClick = {
                            when (hubSubTab) {
                                0 -> showCreateHomework = true
                                1 -> showPublishResults = true
                                else -> showPostUpdate = true
                            }
                        },
                        containerColor = MaterialTheme.colorScheme.primary,
                        modifier = Modifier.testTag("fab_teacher_hub")
                    ) { Icon(Icons.Rounded.Add, contentDescription = "Create") }
                    else -> {}
                }
            }
        ) { innerPadding ->
            Row(modifier = Modifier.fillMaxSize().padding(innerPadding)) {
                if (useRail) {
                    NavigationRail(containerColor = MaterialTheme.colorScheme.surface) {
                        Spacer(Modifier.height(12.dp))
                        TeacherTab.entries.forEach { tab ->
                            NavigationRailItem(
                                selected = activeTab == tab,
                                onClick = { activeTab = tab },
                                icon = { Icon(tab.icon, contentDescription = tab.label) },
                                label = { Text(tab.label) }
                            )
                        }
                    }
                }

                Box(
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxSize()
                        .background(MaterialTheme.colorScheme.background),
                    contentAlignment = Alignment.TopCenter
                ) {
                    val contentMod = Modifier.fillMaxSize().widthIn(max = 840.dp)
                    when (activeTab) {
                        TeacherTab.ANALYTICS -> TeacherAnalyticsTab(
                            profile = profile,
                            isMainAdmin = isMainAdmin,
                            teacherRequests = teacherRequests,
                            batches = batches,
                            students = students,
                            results = results,
                            submissions = submissions,
                            busy = busy,
                            errorMessage = (studentsState as? UiState.Error)?.message,
                            loading = studentsState is UiState.Loading,
                            onSeedBatches = { viewModel.seedDefaultBatches() },
                            onEnrollStudent = { showAddStudent = true },
                            onOpenStudent = { selectedStudent = it },
                            onUpdateTeacherStatus = { uid, name, status ->
                                viewModel.updateTeacherStatus(uid, name, status)
                            },
                            onOpenAbout = { showAbout = true },
                            onSignOut = onSignOut,
                            modifier = contentMod
                        )
                        TeacherTab.ATTENDANCE -> TeacherAttendanceTab(
                            batches = batches,
                            students = students,
                            attendance = attendance,
                            busy = busy,
                            onSave = { batchId, date, subject, marks ->
                                viewModel.saveAttendance(batchId, date, subject, marks)
                            },
                            modifier = contentMod
                        )
                        TeacherTab.FEES -> TeacherFeesAndStudentsTab(
                            students = students,
                            onSelectStudent = { selectedStudent = it },
                            onAddStudent = { showAddStudent = true },
                            modifier = contentMod
                        )
                        TeacherTab.HUB -> TeacherHomeworkAndExamsTab(
                            subTab = hubSubTab,
                            onSubTabChange = { hubSubTab = it },
                            homeworkList = homeworkList,
                            submissions = submissions,
                            results = results,
                            updates = updates,
                            onCreateHomework = { showCreateHomework = true },
                            onReviewHomework = { reviewingHomework = it },
                            onOpenHomeworkAttachment = { hw ->
                                scope.launch {
                                    Toast.makeText(context, "Opening ${hw.attachmentName}...", Toast.LENGTH_SHORT).show()
                                    viewModel.loadHomeworkChunks(hw.id)
                                        .onSuccess { chunks ->
                                            val bytes = MediaFileHelper.decodeChunksToBytes(chunks)
                                            MediaFileHelper.openBytesWithSystemViewer(context, bytes, hw.attachmentName, hw.attachmentMimeType)
                                                .onFailure { Toast.makeText(context, "No viewer app found", Toast.LENGTH_SHORT).show() }
                                        }
                                        .onFailure { Toast.makeText(context, "Failed to download attachment", Toast.LENGTH_SHORT).show() }
                                }
                            },
                            onPublishResults = { showPublishResults = true },
                            onPostUpdate = { showPostUpdate = true },
                            modifier = contentMod
                        )
                    }
                }
            }
        }
    }

    if (showAddStudent) {
        AddStudentDialog(
            batches = batches,
            busy = busy,
            onDismiss = { showAddStudent = false },
            onSave = { name, roll, b, g, st, br, bId, sPhone, pName, pPhone, addr, fee ->
                viewModel.addStudent(name, roll, b, g, st, br, bId, sPhone, pName, pPhone, addr, fee) {
                    showAddStudent = false
                }
            }
        )
    }

    if (liveSelectedStudent != null) {
        StudentDetailAndFeeDialog(
            student = liveSelectedStudent,
            payments = payments.filter { it.studentId == liveSelectedStudent.id },
            busy = busy,
            onDismiss = { selectedStudent = null },
            onUpdateAnnualFee = { fee -> viewModel.updateAnnualFee(liveSelectedStudent.id, fee) },
            onRecordPayment = { amt, mode, label, notes ->
                viewModel.recordPayment(liveSelectedStudent, amt, mode, label, notes) { }
            }
        )
    }

    if (showCreateHomework) {
        CreateHomeworkDialog(
            batches = batches,
            busy = busy,
            onDismiss = { showCreateHomework = false },
            onPost = { title, instr, subj, bId, b, g, st, due, type, file, link ->
                viewModel.createHomework(
                    title, instr, subj, bId, b, g, st, due, type, file, link, profile.displayName
                ) { showCreateHomework = false }
            }
        )
    }

    if (reviewingHomework != null) {
        val hw = reviewingHomework!!
        ReviewSubmissionsDialog(
            homework = hw,
            submissions = submissions.filter { it.homeworkId == hw.id },
            busy = busy,
            onDismiss = { reviewingHomework = null },
            onOpenPdf = { sub ->
                scope.launch {
                    Toast.makeText(context, "Downloading ${sub.fileName}...", Toast.LENGTH_SHORT).show()
                    viewModel.loadSubmissionChunks(sub.id, sub.studentOwnerUid)
                        .onSuccess { chunks ->
                            val bytes = MediaFileHelper.decodeChunksToBytes(chunks)
                            MediaFileHelper.openBytesWithSystemViewer(context, bytes, sub.fileName, sub.mimeType)
                                .onFailure { Toast.makeText(context, "Install a PDF viewer to open", Toast.LENGTH_SHORT).show() }
                        }
                        .onFailure { Toast.makeText(context, "Failed to download PDF", Toast.LENGTH_SHORT).show() }
                }
            },
            onReview = { subId, status, fb -> viewModel.reviewSubmission(subId, status, fb) }
        )
    }

    if (showPublishResults) {
        PublishTestResultsDialog(
            students = students,
            batches = batches,
            busy = busy,
            onDismiss = { showPublishResults = false },
            onPublish = { title, subj, bId, b, g, st, max, date, entries ->
                viewModel.publishResults(title, subj, bId, b, g, st, max, date, entries, profile.displayName) {
                    showPublishResults = false
                }
            }
        )
    }

    if (showPostUpdate) {
        PostExamUpdateDialog(
            busy = busy,
            onDismiss = { showPostUpdate = false },
            onPost = { title, msg, cat, board, grade, stream, date, imp ->
                viewModel.postUpdate(title, msg, cat, board, grade, stream, "", date, profile.displayName, imp) {
                    showPostUpdate = false
                }
            }
        )
    }

    if (showAbout) {
        AboutAcademyDialog(onDismiss = { showAbout = false })
    }
}

@Composable
private fun TeacherAnalyticsTab(
    profile: UserProfile,
    isMainAdmin: Boolean,
    teacherRequests: List<UserProfile>,
    batches: List<AcademyBatch>,
    students: List<StudentRecord>,
    results: List<TestResult>,
    submissions: List<HomeworkSubmission>,
    busy: Boolean,
    errorMessage: String?,
    loading: Boolean,
    onSeedBatches: () -> Unit,
    onEnrollStudent: () -> Unit,
    onOpenStudent: (StudentRecord) -> Unit,
    onUpdateTeacherStatus: (uid: String, name: String, status: RoleStatus) -> Unit,
    onOpenAbout: () -> Unit,
    onSignOut: () -> Unit,
    modifier: Modifier = Modifier
) {
    var branchFilter by remember { mutableStateOf<AcademyBranch?>(null) }
    var boardFilter by remember { mutableStateOf<AcademicBoard?>(null) }
    val branchStudents = remember(students, branchFilter) {
        if (branchFilter == null) students else students.filter { it.branchEnum == branchFilter }
    }
    val branchStudentIds = remember(branchStudents) { branchStudents.map { it.id }.toSet() }
    val filteredStudents = remember(branchStudents, boardFilter) {
        if (boardFilter == null) branchStudents else branchStudents.filter { it.boardEnum == boardFilter }
    }
    val filteredResults = remember(results, branchFilter, branchStudentIds, boardFilter) {
        results.filter { res ->
            val branchOk = branchFilter == null ||
                res.studentId in branchStudentIds ||
                res.batchId.endsWith("_${branchFilter!!.name.lowercase()}")
            val boardOk = boardFilter == null || res.boardEnum == boardFilter
            branchOk && boardOk
        }
    }

    val totalPresent = filteredStudents.sumOf { it.attendancePresent }
    val totalClasses = filteredStudents.sumOf { it.attendanceTotal }
    val avgAttendance = if (totalClasses > 0L) ((totalPresent.toDouble() / totalClasses) * 100).roundToInt() else 0
    val totalFeeExpected = filteredStudents.sumOf { it.totalAnnualFee }
    val totalFeePaid = filteredStudents.sumOf { it.paidFee }
    val totalFeePending = (totalFeeExpected - totalFeePaid).coerceAtLeast(0L)
    val pendingReviews = submissions.count { it.statusEnum == SubmissionStatus.SUBMITTED }
    val avgTestScore = if (filteredResults.isEmpty()) 0 else filteredResults.map { it.percentage }.average().roundToInt()

    val boardChartData = AcademicBoard.entries.map { board ->
        val bResults = filteredResults.filter { it.boardEnum == board }
        val bStudents = branchStudents.filter { it.boardEnum == board }
        val metric = if (bResults.isNotEmpty()) bResults.map { it.percentage }.average().toFloat()
        else if (bStudents.isNotEmpty()) bStudents.map { it.attendancePercent }.average().toFloat()
        else 0f
        val barColor = when (board) {
            AcademicBoard.CBSE -> AcademyTheme.semantic.info
            AcademicBoard.ICSE_ISC -> AcademyTheme.semantic.goldAccent
            AcademicBoard.GSEB -> AcademyTheme.semantic.success
            AcademicBoard.IB -> MaterialTheme.colorScheme.primary
        }
        BarChartDatum(board.shortLabel, metric, 100f, barColor)
    }

    val attentionStudents = filteredStudents.filter {
        (it.attendanceTotal > 0L && it.attendancePercent < 75) || it.pendingFee > 0L
    }.take(5)

    LazyColumn(
        modifier = modifier,
        contentPadding = PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        item {
            AcademyHeroBanner(
                eyebrow = if (isMainAdmin) "Main Admin • Faculty Portal" else "Admin / Faculty Portal",
                title = "Welcome, ${profile.displayName.ifBlank { "Faculty" }}",
                subtitle = "${batches.size} batches • ${students.size} students across Grades 6–12",
                trailing = {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        IconButton(
                            onClick = onOpenAbout,
                            modifier = Modifier.testTag("teacher_about_button")
                        ) {
                            Icon(Icons.Rounded.Info, "About Anadkat Academy", tint = Color.White)
                        }
                        ThemeModeIconButton(tint = Color.White)
                        IconButton(onClick = onSignOut) {
                            Icon(Icons.AutoMirrored.Rounded.Logout, "Sign out", tint = Color.White)
                        }
                    }
                }
            )
        }

        if (isMainAdmin) {
            val otherTeachers = teacherRequests.filter { it.uid != profile.uid }
            val pendingTeachers = otherTeachers.filter { it.roleStatusEnum == RoleStatus.PENDING }
            val approvedTeachers = otherTeachers.filter { it.roleStatusEnum == RoleStatus.APPROVED }
            item {
                MainAdminApprovalCard(
                    pendingTeachers = pendingTeachers,
                    approvedTeachers = approvedTeachers,
                    busy = busy,
                    onApprove = { t -> onUpdateTeacherStatus(t.uid, t.displayName.ifBlank { "Teacher" }, RoleStatus.APPROVED) },
                    onReject = { t -> onUpdateTeacherStatus(t.uid, t.displayName.ifBlank { "Teacher" }, RoleStatus.REJECTED) }
                )
            }
        }

        if (errorMessage != null) {
            item { ErrorNoticeCard(errorMessage) }
        }
        if (loading) {
            item { LoadingCenter() }
        }

        val hasBranchBatches = AcademyBranch.entries.all { br -> batches.any { it.id.endsWith("_${br.name.lowercase()}") } }
        if ((!hasBranchBatches) && !loading) {
            item {
                AcademyCard(modifier = Modifier.fillMaxWidth()) {
                    Column(modifier = Modifier.padding(18.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        Text(
                            if (batches.isEmpty()) "Initialize Academy Batches" else "Load Branch-Specific Batches",
                            style = MaterialTheme.typography.titleMedium
                        )
                        Text(
                            "Load 57 separate Grades 6–12 batches across GGC, Gota & New Ranip (CBSE, ICSE/ISC, GSEB incl. 11th & 12th, and IB).",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Button(
                            onClick = onSeedBatches,
                            enabled = !busy,
                            modifier = Modifier.testTag("seed_batches_button")
                        ) {
                            Icon(Icons.Rounded.School, null, modifier = Modifier.size(18.dp))
                            Spacer(Modifier.width(8.dp))
                            Text("Load Branch Batches (GGC • Gota • New Ranip)")
                        }
                    }
                }
            }
        }

        item {
            Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    FilterChip(
                        selected = branchFilter == null,
                        onClick = { branchFilter = null },
                        label = { Text("All Branches") },
                        modifier = Modifier.testTag("analytics_branch_all")
                    )
                    AcademyBranch.entries.forEach { branch ->
                        FilterChip(
                            selected = branchFilter == branch,
                            onClick = { branchFilter = branch },
                            label = { Text(branch.shortLabel) },
                            modifier = Modifier.testTag("analytics_branch_${branch.name.lowercase()}")
                        )
                    }
                }
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    FilterChip(selected = boardFilter == null, onClick = { boardFilter = null }, label = { Text("All Boards") })
                    AcademicBoard.entries.forEach { board ->
                        FilterChip(
                            selected = boardFilter == board,
                            onClick = { boardFilter = board },
                            label = { Text(board.shortLabel) }
                        )
                    }
                }
            }
        }

        item {
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp), modifier = Modifier.fillMaxWidth()) {
                KpiMetricCard(
                    label = "Students",
                    value = "${filteredStudents.size}",
                    caption = "Avg Score $avgTestScore%",
                    icon = Icons.Rounded.Groups,
                    accent = AcademyTheme.semantic.info,
                    accentContainer = AcademyTheme.semantic.infoContainer,
                    modifier = Modifier.weight(1f)
                )
                KpiMetricCard(
                    label = "HW Reviews",
                    value = "$pendingReviews",
                    caption = "Pending PDF check",
                    icon = Icons.Rounded.PendingActions,
                    accent = AcademyTheme.semantic.goldAccent,
                    accentContainer = AcademyTheme.semantic.goldContainer,
                    modifier = Modifier.weight(1f)
                )
            }
        }

        item {
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp), modifier = Modifier.fillMaxWidth()) {
                KpiMetricCard(
                    label = "Collected",
                    value = AcademyFormat.formatInr(totalFeePaid),
                    caption = "Annual tuition",
                    icon = Icons.Rounded.CheckCircle,
                    accent = AcademyTheme.semantic.success,
                    accentContainer = AcademyTheme.semantic.successContainer,
                    modifier = Modifier.weight(1f)
                )
                KpiMetricCard(
                    label = "Pending Dues",
                    value = AcademyFormat.formatInr(totalFeePending),
                    caption = "Balance to collect",
                    icon = Icons.Rounded.Payments,
                    accent = AcademyTheme.semantic.danger,
                    accentContainer = AcademyTheme.semantic.dangerContainer,
                    modifier = Modifier.weight(1f)
                )
            }
        }

        item {
            AcademyCard(modifier = Modifier.fillMaxWidth()) {
                Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Text("Tuition Fee Collection Progress", style = MaterialTheme.typography.titleMedium)
                    FeeCollectionProgressBar(collected = totalFeePaid, total = totalFeeExpected)
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                        Text(
                            "${AcademyFormat.formatInr(totalFeePaid)} collected",
                            style = MaterialTheme.typography.bodySmall,
                            color = AcademyTheme.semantic.success
                        )
                        Text(
                            "Target ${AcademyFormat.formatInr(totalFeeExpected)}",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
            }
        }

        item {
            AcademyCard(modifier = Modifier.fillMaxWidth()) {
                Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    Text("Board-wise Performance", style = MaterialTheme.typography.titleMedium)
                    Text(
                        "Shows average test score % (or attendance % before tests are published).",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    BarComparisonChart(data = boardChartData)
                }
            }
        }

        if (students.isEmpty() && !loading) {
            item {
                EmptyStateView(
                    title = "No students enrolled yet",
                    subtitle = "Enroll students from Fees & List or wait for students to register via Google Sign-In.",
                    icon = Icons.Rounded.Groups,
                    actionLabel = "Enroll First Student",
                    onAction = onEnrollStudent
                )
            }
        } else if (attentionStudents.isNotEmpty()) {
            item {
                Text("Needs Attention", style = MaterialTheme.typography.titleMedium)
            }
            items(attentionStudents, key = { it.id }) { student ->
                AcademyCard(onClick = { onOpenStudent(student) }, modifier = Modifier.fillMaxWidth()) {
                    Row(
                        modifier = Modifier.padding(14.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Box(
                            modifier = Modifier
                                .size(38.dp)
                                .clip(RoundedCornerShape(10.dp))
                                .background(AcademyTheme.semantic.warningContainer),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(Icons.Rounded.WarningAmber, "Alert", tint = AcademyTheme.semantic.warning)
                        }
                        Spacer(Modifier.width(12.dp))
                        Column(modifier = Modifier.weight(1f)) {
                            Text(student.fullName, style = MaterialTheme.typography.titleSmall)
                            Text(
                                "${student.branchEnum.shortLabel} • ${student.boardEnum.shortLabel} ${student.gradeInt}th • Att ${student.attendancePercent}% • Due ${AcademyFormat.formatInr(student.pendingFee)}",
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun TeacherAttendanceTab(
    batches: List<AcademyBatch>,
    students: List<StudentRecord>,
    attendance: List<AttendanceRecord>,
    busy: Boolean,
    onSave: (batchId: String, date: String, subject: String, marks: List<Pair<StudentRecord, AttendanceStatus>>) -> Unit,
    modifier: Modifier = Modifier
) {
    var selectedBranch by remember { mutableStateOf<AcademyBranch?>(null) }
    var selectedBoard by remember { mutableStateOf<AcademicBoard?>(null) }
    var dateIso by remember { mutableStateOf(AcademyFormat.todayIso()) }
    var subject by remember { mutableStateOf("General Session") }
    val draftMarks = remember { mutableStateMapOf<String, AttendanceStatus>() }

    val filteredStudents = remember(students, selectedBranch, selectedBoard) {
        students.filter { s ->
            val branchOk = selectedBranch == null || s.branchEnum == selectedBranch
            val boardOk = selectedBoard == null || s.boardEnum == selectedBoard
            branchOk && boardOk
        }
    }

    val batchKey = remember(selectedBranch, selectedBoard, batches) {
        when {
            selectedBranch != null && selectedBoard != null ->
                batches.firstOrNull { it.branchEnum == selectedBranch && it.boardEnum == selectedBoard }?.id
                    ?: "${selectedBoard!!.name}_${selectedBranch!!.name.lowercase()}"
            selectedBranch != null -> "branch_${selectedBranch!!.name.lowercase()}"
            selectedBoard != null ->
                batches.firstOrNull { it.boardEnum == selectedBoard }?.id ?: "board_${selectedBoard!!.name}"
            else -> "all_batches"
        }
    }

    // Seed draft status from saved attendance for this date
    LaunchedEffect(dateIso, attendance, filteredStudents) {
        filteredStudents.forEach { s ->
            val saved = attendance.firstOrNull { it.studentId == s.id && it.date == dateIso }
            if (saved != null) {
                draftMarks[s.id] = saved.statusEnum
            } else if (!draftMarks.containsKey(s.id)) {
                draftMarks[s.id] = AttendanceStatus.PRESENT
            }
        }
    }

    fun shiftDate(days: Int) {
        try {
            val fmt = SimpleDateFormat("yyyy-MM-dd", Locale.US)
            val cal = Calendar.getInstance()
            cal.time = fmt.parse(dateIso) ?: cal.time
            cal.add(Calendar.DAY_OF_MONTH, days)
            dateIso = fmt.format(cal.time)
        } catch (_: Exception) {
            dateIso = AcademyFormat.todayIso()
        }
    }

    LazyColumn(
        modifier = modifier,
        contentPadding = PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        item {
            Text("Attendance Tracker", style = MaterialTheme.typography.headlineLarge)
            Text("Tap P / A / L for each student and save.", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
        item {
            AcademyCard(modifier = Modifier.fillMaxWidth()) {
                Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        IconButton(onClick = { shiftDate(-1) }) { Icon(Icons.Rounded.ChevronLeft, "Previous day") }
                        Column(horizontalAlignment = Alignment.CenterHorizontally) {
                            Text(AcademyFormat.formatDisplayDate(dateIso), style = MaterialTheme.typography.titleMedium)
                            Text(dateIso, style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                        IconButton(onClick = { shiftDate(1) }) { Icon(Icons.Rounded.ChevronRight, "Next day") }
                    }
                    OutlinedTextField(
                        value = subject, onValueChange = { subject = it },
                        label = { Text("Lecture / Subject") }, singleLine = true,
                        modifier = Modifier.fillMaxWidth()
                    )
                    Row(
                        modifier = Modifier.horizontalScroll(rememberScrollState()),
                        horizontalArrangement = Arrangement.spacedBy(6.dp)
                    ) {
                        FilterChip(selected = selectedBranch == null, onClick = { selectedBranch = null }, label = { Text("All Branches") })
                        AcademyBranch.entries.forEach { br ->
                            FilterChip(selected = selectedBranch == br, onClick = { selectedBranch = br }, label = { Text(br.shortLabel) })
                        }
                    }
                    Row(
                        modifier = Modifier.horizontalScroll(rememberScrollState()),
                        horizontalArrangement = Arrangement.spacedBy(6.dp)
                    ) {
                        FilterChip(selected = selectedBoard == null, onClick = { selectedBoard = null }, label = { Text("All Boards") })
                        AcademicBoard.entries.forEach { b ->
                            FilterChip(selected = selectedBoard == b, onClick = { selectedBoard = b }, label = { Text(b.shortLabel) })
                        }
                    }
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth()) {
                        OutlinedButton(
                            onClick = { filteredStudents.forEach { draftMarks[it.id] = AttendanceStatus.PRESENT } },
                            modifier = Modifier.weight(1f)
                        ) { Text("Mark All Present") }
                        Button(
                            onClick = {
                                val marks = filteredStudents.map { it to (draftMarks[it.id] ?: AttendanceStatus.PRESENT) }
                                onSave(batchKey, dateIso, subject, marks)
                            },
                            enabled = !busy && filteredStudents.isNotEmpty(),
                            modifier = Modifier.weight(1f).testTag("save_attendance_button")
                        ) { Text("Save (${filteredStudents.size})") }
                    }
                }
            }
        }
        if (filteredStudents.isEmpty()) {
            item {
                EmptyStateView(
                    title = "No students in this filter",
                    subtitle = "Enroll students or switch the board filter above.",
                    icon = Icons.Rounded.EventAvailable
                )
            }
        } else {
            items(filteredStudents, key = { it.id }) { student ->
                val current = draftMarks[student.id] ?: AttendanceStatus.PRESENT
                AcademyCard(modifier = Modifier.fillMaxWidth()) {
                    Row(
                        modifier = Modifier.padding(14.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column(modifier = Modifier.weight(1f)) {
                            Text(student.fullName, style = MaterialTheme.typography.titleSmall)
                            Text(
                                "${student.branchEnum.shortLabel} • ${student.boardEnum.shortLabel} ${student.gradeInt}th • Overall ${student.attendancePercent}%",
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                        Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                            AttendanceStatus.entries.forEach { status ->
                                val selected = current == status
                                val activeBg = when (status) {
                                    AttendanceStatus.PRESENT -> AcademyTheme.semantic.success
                                    AttendanceStatus.ABSENT -> AcademyTheme.semantic.danger
                                    AttendanceStatus.LATE -> AcademyTheme.semantic.warning
                                }
                                Surface(
                                    modifier = Modifier
                                        .minimumInteractiveComponentSize()
                                        .size(40.dp)
                                        .clip(RoundedCornerShape(10.dp))
                                        .clickable { draftMarks[student.id] = status },
                                    color = if (selected) activeBg else MaterialTheme.colorScheme.surfaceVariant,
                                    shape = RoundedCornerShape(10.dp)
                                ) {
                                    Box(contentAlignment = Alignment.Center) {
                                        Text(
                                            status.shortLabel,
                                            style = MaterialTheme.typography.labelLarge.copy(
                                                color = if (selected) Color.White else MaterialTheme.colorScheme.onSurfaceVariant,
                                                fontWeight = FontWeight.Bold
                                            )
                                        )
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun TeacherFeesAndStudentsTab(
    students: List<StudentRecord>,
    onSelectStudent: (StudentRecord) -> Unit,
    onAddStudent: () -> Unit,
    modifier: Modifier = Modifier
) {
    var query by remember { mutableStateOf("") }
    var branchFilter by remember { mutableStateOf<AcademyBranch?>(null) }
    var feeFilter by remember { mutableStateOf<FeeStatus?>(null) }

    val branchScoped = remember(students, branchFilter) {
        if (branchFilter == null) students else students.filter { it.branchEnum == branchFilter }
    }
    val filtered = remember(branchScoped, query, feeFilter) {
        branchScoped.filter { s ->
            val matchesQuery = query.isBlank() ||
                s.fullName.contains(query, ignoreCase = true) ||
                s.studentPhone.contains(query) ||
                s.parentPhone.contains(query) ||
                s.rollNumber.contains(query, ignoreCase = true) ||
                s.branchEnum.shortLabel.contains(query, ignoreCase = true)
            val matchesFee = feeFilter == null || s.feeStatusEnum == feeFilter
            matchesQuery && matchesFee
        }
    }

    LazyColumn(
        modifier = modifier,
        contentPadding = PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        item {
            Text("Students & Fees", style = MaterialTheme.typography.headlineLarge)
            Text("Tap any student to view mobile, parent phone, address & record payments.", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
        item {
            OutlinedTextField(
                value = query, onValueChange = { query = it },
                label = { Text("Search name, roll no., phone, branch") },
                leadingIcon = { Icon(Icons.Rounded.Search, null) },
                singleLine = true,
                modifier = Modifier.fillMaxWidth()
            )
        }
        item {
            Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    FilterChip(selected = branchFilter == null, onClick = { branchFilter = null }, label = { Text("All Branches") })
                    AcademyBranch.entries.forEach { br ->
                        FilterChip(selected = branchFilter == br, onClick = { branchFilter = br }, label = { Text(br.shortLabel) })
                    }
                }
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    FilterChip(selected = feeFilter == null, onClick = { feeFilter = null }, label = { Text("All (${branchScoped.size})") })
                    FeeStatus.entries.forEach { st ->
                        val count = branchScoped.count { it.feeStatusEnum == st }
                        FilterChip(selected = feeFilter == st, onClick = { feeFilter = st }, label = { Text("${st.label} ($count)") })
                    }
                }
            }
        }
        if (filtered.isEmpty()) {
            item {
                EmptyStateView(
                    title = "No matching students",
                    subtitle = "Enroll a student or clear your search filter.",
                    icon = Icons.Rounded.Groups,
                    actionLabel = "Enroll Student",
                    onAction = onAddStudent
                )
            }
        } else {
            items(filtered, key = { it.id }) { student ->
                val pillColor = when (student.feeStatusEnum) {
                    FeeStatus.PAID -> AcademyTheme.semantic.success
                    FeeStatus.PARTIAL -> AcademyTheme.semantic.warning
                    FeeStatus.PENDING -> AcademyTheme.semantic.danger
                }
                val pillBg = when (student.feeStatusEnum) {
                    FeeStatus.PAID -> AcademyTheme.semantic.successContainer
                    FeeStatus.PARTIAL -> AcademyTheme.semantic.warningContainer
                    FeeStatus.PENDING -> AcademyTheme.semantic.dangerContainer
                }
                AcademyCard(onClick = { onSelectStudent(student) }, modifier = Modifier.fillMaxWidth()) {
                    Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                            Column(modifier = Modifier.weight(1f)) {
                                Text(student.fullName, style = MaterialTheme.typography.titleMedium)
                                Text(
                                    AcademyFormat.batchDisplayLabel(student.boardEnum, student.gradeInt, student.streamEnum, student.branchEnum) +
                                        if (student.rollNumber.isNotBlank()) " • #${student.rollNumber}" else "",
                                    style = MaterialTheme.typography.bodySmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }
                            StatusPill(student.feeStatusEnum.label, pillColor, pillBg)
                        }
                        Text(
                            "Student: ${student.studentPhone} • Parent: ${student.parentPhone}",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                            Text(
                                "Paid ${AcademyFormat.formatInr(student.paidFee)}",
                                style = MaterialTheme.typography.labelMedium,
                                color = AcademyTheme.semantic.success
                            )
                            Text(
                                "Due ${AcademyFormat.formatInr(student.pendingFee)}",
                                style = MaterialTheme.typography.labelMedium,
                                color = if (student.pendingFee > 0) AcademyTheme.semantic.danger else MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun TeacherHomeworkAndExamsTab(
    subTab: Int,
    onSubTabChange: (Int) -> Unit,
    homeworkList: List<HomeworkAssignment>,
    submissions: List<HomeworkSubmission>,
    results: List<TestResult>,
    updates: List<ExamUpdate>,
    onCreateHomework: () -> Unit,
    onReviewHomework: (HomeworkAssignment) -> Unit,
    onOpenHomeworkAttachment: (HomeworkAssignment) -> Unit,
    onPublishResults: () -> Unit,
    onPostUpdate: () -> Unit,
    modifier: Modifier = Modifier
) {
    val context = LocalContext.current
    LazyColumn(
        modifier = modifier,
        contentPadding = PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        item {
            Text("Homework & Exam Hub", style = MaterialTheme.typography.headlineLarge)
            Spacer(Modifier.height(10.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth()) {
                listOf("Homework", "Tests", "Updates").forEachIndexed { idx, label ->
                    FilterChip(
                        selected = subTab == idx,
                        onClick = { onSubTabChange(idx) },
                        label = { Text(label) }
                    )
                }
            }
        }

        when (subTab) {
            0 -> {
                if (homeworkList.isEmpty()) {
                    item {
                        EmptyStateView(
                            title = "No homework posted yet",
                            subtitle = "Upload worksheet photos or PDFs and ask students to submit PDFs from home.",
                            icon = Icons.Rounded.Assignment,
                            actionLabel = "Send Homework",
                            onAction = onCreateHomework
                        )
                    }
                } else {
                    items(homeworkList.sortedByDescending { it.createdAt?.seconds ?: 0L }, key = { it.id }) { hw ->
                        val hwSubs = submissions.filter { it.homeworkId == hw.id }
                        AcademyCard(modifier = Modifier.fillMaxWidth()) {
                            Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                                    Column(modifier = Modifier.weight(1f)) {
                                        Text(hw.title, style = MaterialTheme.typography.titleMedium)
                                        Text(
                                            "${hw.subject} • ${AcademyFormat.batchDisplayLabel(hw.boardEnum, hw.gradeInt, hw.streamEnum)} • Due ${AcademyFormat.formatDisplayDate(hw.dueDate)}",
                                            style = MaterialTheme.typography.bodySmall,
                                            color = MaterialTheme.colorScheme.onSurfaceVariant
                                        )
                                    }
                                    StatusPill(
                                        hw.submissionTypeEnum.label,
                                        if (hw.submissionTypeEnum == SubmissionType.HOME_PDF_REQUIRED) AcademyTheme.semantic.danger else AcademyTheme.semantic.info,
                                        if (hw.submissionTypeEnum == SubmissionType.HOME_PDF_REQUIRED) AcademyTheme.semantic.dangerContainer else AcademyTheme.semantic.infoContainer
                                    )
                                }
                                Text(hw.instructions, style = MaterialTheme.typography.bodySmall)
                                if (hw.hasEmbeddedAttachment) {
                                    AttachmentPreviewChip(
                                        fileName = hw.attachmentName,
                                        mimeType = hw.attachmentMimeType,
                                        sizeLabel = AcademyFormat.formatFileSize(hw.attachmentSizeBytes),
                                        onClick = { onOpenHomeworkAttachment(hw) }
                                    )
                                }
                                if (hw.externalLinkUrl.isNotBlank()) {
                                    OutlinedButton(onClick = {
                                        try { context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(hw.externalLinkUrl))) }
                                        catch (_: Exception) { Toast.makeText(context, "Unable to open link", Toast.LENGTH_SHORT).show() }
                                    }) { Text("Open Attached Link") }
                                }
                                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                                    Text(
                                        "${hwSubs.size} PDF submission(s)",
                                        style = MaterialTheme.typography.labelMedium,
                                        color = AcademyTheme.semantic.goldAccent
                                    )
                                    Button(onClick = { onReviewHomework(hw) }) {
                                        Text("Review PDFs")
                                    }
                                }
                            }
                        }
                    }
                }
            }
            1 -> {
                if (results.isEmpty()) {
                    item {
                        EmptyStateView(
                            title = "No test results published",
                            subtitle = "Enter student marks to calculate grades and populate analytics charts.",
                            icon = Icons.Rounded.Analytics,
                            actionLabel = "Publish Marks",
                            onAction = onPublishResults
                        )
                    }
                } else {
                    items(results.sortedByDescending { it.examDate }, key = { it.id }) { res ->
                        AcademyCard(modifier = Modifier.fillMaxWidth()) {
                            Row(
                                modifier = Modifier.padding(14.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Column(modifier = Modifier.weight(1f)) {
                                    Text("${res.testTitle} • ${res.studentName}", style = MaterialTheme.typography.titleSmall)
                                    Text(
                                        "${res.subject} • ${AcademyFormat.formatDisplayDate(res.examDate)}",
                                        style = MaterialTheme.typography.bodySmall,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant
                                    )
                                    if (res.remarks.isNotBlank()) {
                                        Text("Remark: ${res.remarks}", style = MaterialTheme.typography.bodySmall)
                                    }
                                }
                                Column(horizontalAlignment = Alignment.End) {
                                    Text(
                                        "${res.marksObtained.toInt()}/${res.maxMarks.toInt()}",
                                        style = MaterialTheme.typography.titleMedium,
                                        fontWeight = FontWeight.Bold
                                    )
                                    StatusPill(
                                        "${res.percentage.toInt()}% • ${res.gradeLabel}",
                                        AcademyTheme.semantic.success,
                                        AcademyTheme.semantic.successContainer
                                    )
                                }
                            }
                        }
                    }
                }
            }
            else -> {
                if (updates.isEmpty()) {
                    item {
                        EmptyStateView(
                            title = "No exam updates sent yet",
                            subtitle = "Broadcast exam schedules or timetable changes to push instant alerts to students.",
                            icon = Icons.Rounded.Campaign,
                            actionLabel = "Post Update",
                            onAction = onPostUpdate
                        )
                    }
                } else {
                    items(updates.sortedByDescending { it.createdAt?.seconds ?: 0L }, key = { it.id }) { upd ->
                        AcademyCard(modifier = Modifier.fillMaxWidth()) {
                            Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                                    StatusPill(
                                        upd.categoryEnum.label,
                                        if (upd.important) AcademyTheme.semantic.danger else AcademyTheme.semantic.info,
                                        if (upd.important) AcademyTheme.semantic.dangerContainer else AcademyTheme.semantic.infoContainer
                                    )
                                    Text(
                                        AcademyFormat.formatTimestamp(upd.createdAt),
                                        style = MaterialTheme.typography.bodySmall,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant
                                    )
                                }
                                Text(upd.title, style = MaterialTheme.typography.titleMedium)
                                Text(upd.message, style = MaterialTheme.typography.bodySmall)
                                Text(
                                    "Target: ${upd.targetBoard} • ${if (upd.targetGradeInt == 0) "All Classes" else "Class ${upd.targetGradeInt}"}",
                                    style = MaterialTheme.typography.labelSmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun MainAdminApprovalCard(
    pendingTeachers: List<UserProfile>,
    approvedTeachers: List<UserProfile>,
    busy: Boolean,
    onApprove: (UserProfile) -> Unit,
    onReject: (UserProfile) -> Unit
) {
    AcademyCard(modifier = Modifier.fillMaxWidth().testTag("admin_approval_card")) {
        Column(
            modifier = Modifier.padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(
                        modifier = Modifier
                            .size(38.dp)
                            .clip(RoundedCornerShape(10.dp))
                            .background(AcademyTheme.semantic.goldContainer),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Rounded.AdminPanelSettings,
                            contentDescription = "Main Admin permissions",
                            tint = AcademyTheme.semantic.goldAccent,
                            modifier = Modifier.size(20.dp)
                        )
                    }
                    Spacer(Modifier.width(10.dp))
                    Column {
                        Text("Teacher Access Requests", style = MaterialTheme.typography.titleMedium)
                        Text(
                            text = "${pendingTeachers.size} pending • ${approvedTeachers.size} approved faculty",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
                if (pendingTeachers.isNotEmpty()) {
                    StatusPill(
                        text = "${pendingTeachers.size} NEW",
                        color = AcademyTheme.semantic.warning,
                        containerColor = AcademyTheme.semantic.warningContainer
                    )
                }
            }

            if (pendingTeachers.isEmpty() && approvedTeachers.isEmpty()) {
                Text(
                    text = "No faculty access requests yet. Any new teacher who signs in will be held here until you approve them.",
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }

            pendingTeachers.forEach { teacher ->
                Surface(
                    shape = RoundedCornerShape(14.dp),
                    color = AcademyTheme.semantic.warningContainer.copy(alpha = 0.45f),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Column(
                        modifier = Modifier.padding(12.dp),
                        verticalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        Column {
                            Text(
                                text = teacher.displayName.ifBlank { "Faculty Applicant" },
                                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold)
                            )
                            if (teacher.email.isNotBlank()) {
                                Text(
                                    text = AcademyFormat.formatAccountLabel(teacher.email),
                                    style = MaterialTheme.typography.bodySmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }
                            if (teacher.subjects.isNotBlank()) {
                                Text(
                                    text = "Subjects: ${teacher.subjects}",
                                    style = MaterialTheme.typography.bodySmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }
                            Text(
                                text = "Branch: ${teacher.branchEnum.shortLabel}",
                                style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.SemiBold),
                                color = AcademyTheme.semantic.goldAccent
                            )
                        }
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.spacedBy(10.dp)
                        ) {
                            Button(
                                onClick = { onApprove(teacher) },
                                enabled = !busy,
                                colors = ButtonDefaults.buttonColors(containerColor = AcademyTheme.semantic.success),
                                modifier = Modifier
                                    .weight(1f)
                                    .height(48.dp)
                                    .testTag("approve_teacher_${teacher.uid}")
                            ) {
                                Icon(Icons.Rounded.CheckCircle, contentDescription = null, modifier = Modifier.size(18.dp))
                                Spacer(Modifier.width(6.dp))
                                Text("Approve", fontWeight = FontWeight.SemiBold)
                            }
                            OutlinedButton(
                                onClick = { onReject(teacher) },
                                enabled = !busy,
                                colors = ButtonDefaults.outlinedButtonColors(contentColor = AcademyTheme.semantic.danger),
                                modifier = Modifier
                                    .weight(1f)
                                    .height(48.dp)
                                    .testTag("reject_teacher_${teacher.uid}")
                            ) {
                                Icon(Icons.Rounded.Close, contentDescription = null, modifier = Modifier.size(18.dp))
                                Spacer(Modifier.width(6.dp))
                                Text("Decline", fontWeight = FontWeight.SemiBold)
                            }
                        }
                    }
                }
            }

            if (approvedTeachers.isNotEmpty()) {
                Text(
                    text = "Approved Faculty",
                    style = MaterialTheme.typography.labelLarge,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                approvedTeachers.forEach { teacher ->
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(12.dp))
                            .background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.55f))
                            .padding(horizontal = 12.dp, vertical = 6.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Column(modifier = Modifier.weight(1f)) {
                            Text(
                                text = teacher.displayName.ifBlank { "Faculty Member" },
                                style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.SemiBold)
                            )
                            if (teacher.email.isNotBlank()) {
                                Text(
                                    text = AcademyFormat.formatAccountLabel(teacher.email),
                                    style = MaterialTheme.typography.bodySmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }
                        }
                        OutlinedButton(
                            onClick = { onReject(teacher) },
                            enabled = !busy,
                            colors = ButtonDefaults.outlinedButtonColors(contentColor = AcademyTheme.semantic.danger),
                            modifier = Modifier
                                .height(48.dp)
                                .testTag("revoke_teacher_${teacher.uid}")
                        ) {
                            Text("Revoke")
                        }
                    }
                }
            }
        }
    }
}


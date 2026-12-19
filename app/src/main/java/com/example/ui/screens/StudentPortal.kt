package com.example.ui.screens

import android.Manifest
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.widget.Toast
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.Logout
import androidx.compose.material.icons.rounded.Assignment
import androidx.compose.material.icons.rounded.AttachFile
import androidx.compose.material.icons.rounded.AutoGraph
import androidx.compose.material.icons.rounded.CalendarMonth
import androidx.compose.material.icons.rounded.ChevronLeft
import androidx.compose.material.icons.rounded.ChevronRight
import androidx.compose.material.icons.rounded.Description
import androidx.compose.material.icons.rounded.Home
import androidx.compose.material.icons.rounded.Info
import androidx.compose.material.icons.rounded.NotificationsActive
import androidx.compose.material.icons.rounded.Payments
import androidx.compose.material.icons.rounded.Person
import androidx.compose.material.icons.rounded.Phone
import androidx.compose.material.icons.rounded.ReceiptLong
import androidx.compose.material.icons.rounded.UploadFile
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Badge
import androidx.compose.material3.BadgedBox
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.FilterChip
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
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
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
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.example.data.AcademyBatch
import com.example.data.AcademyBranch
import com.example.data.AcademyFormat
import com.example.data.AcademicBoard
import com.example.data.AcademicStream
import com.example.data.AttendanceRecord
import com.example.data.AttendanceStatus
import com.example.data.ExamUpdate
import com.example.data.FeePayment
import com.example.data.FeeStatus
import com.example.data.HomeworkAssignment
import com.example.data.HomeworkSubmission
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
import com.example.ui.components.EmptyStateView
import com.example.ui.components.ErrorNoticeCard
import com.example.ui.components.FeeCollectionProgressBar
import com.example.ui.components.KpiMetricCard
import com.example.ui.components.ScoreTrendLineChart
import com.example.ui.components.StatusPill
import com.example.ui.theme.AcademyTheme
import com.example.ui.theme.LocalThemeController
import com.example.ui.theme.ThemeModeIconButton
import com.example.util.ExamNotificationHelper
import com.example.util.MediaFileHelper
import com.example.util.PreparedUploadFile
import com.example.viewmodel.ProfileViewModel
import com.example.viewmodel.StudentViewModel
import kotlinx.coroutines.launch
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import kotlin.math.roundToInt

private enum class StudentTab(val label: String, val icon: ImageVector) {
    HOME("Home", Icons.Rounded.Home),
    ATTENDANCE("Attend", Icons.Rounded.CalendarMonth),
    STUDY("HW & Tests", Icons.Rounded.Assignment),
    FEES("Fees", Icons.Rounded.Payments),
    UPDATES("Updates", Icons.Rounded.NotificationsActive)
}

@Composable
fun StudentPortal(
    profile: UserProfile,
    profileViewModel: ProfileViewModel,
    viewModel: StudentViewModel,
    onSignOut: () -> Unit
) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val snackbarHostState = remember { SnackbarHostState() }

    val batchesState by viewModel.batchesState.collectAsStateWithLifecycle()
    val studentRecordsState by viewModel.studentRecordState.collectAsStateWithLifecycle()
    val attendanceState by viewModel.attendanceState.collectAsStateWithLifecycle()
    val paymentsState by viewModel.feePaymentsState.collectAsStateWithLifecycle()
    val homeworkState by viewModel.homeworkState.collectAsStateWithLifecycle()
    val submissionsState by viewModel.submissionsState.collectAsStateWithLifecycle()
    val resultsState by viewModel.resultsState.collectAsStateWithLifecycle()
    val updatesState by viewModel.updatesState.collectAsStateWithLifecycle()
    val busy by viewModel.busy.collectAsStateWithLifecycle()
    val profileBusy by profileViewModel.busy.collectAsStateWithLifecycle()
    val message by viewModel.message.collectAsStateWithLifecycle()
    val profileMessage by profileViewModel.feedback.collectAsStateWithLifecycle()

    LaunchedEffect(message) {
        if (message != null) {
            snackbarHostState.showSnackbar(message!!)
            viewModel.clearMessage()
        }
    }
    LaunchedEffect(profileMessage) {
        if (profileMessage != null) {
            snackbarHostState.showSnackbar(profileMessage!!)
            profileViewModel.clearFeedback()
        }
    }

    val batches = (batchesState as? UiState.Success)?.data.orEmpty()
    val student = (studentRecordsState as? UiState.Success)?.data?.firstOrNull()
    val attendance = (attendanceState as? UiState.Success)?.data.orEmpty()
    val payments = (paymentsState as? UiState.Success)?.data.orEmpty()
    val allHomework = (homeworkState as? UiState.Success)?.data.orEmpty()
    val submissions = (submissionsState as? UiState.Success)?.data.orEmpty()
    val results = (resultsState as? UiState.Success)?.data.orEmpty()
    val allUpdates = (updatesState as? UiState.Success)?.data.orEmpty()

    // Filter updates targeting this student's board/grade or ALL
    val myUpdates = remember(allUpdates, profile) {
        allUpdates.filter { upd ->
            val boardOk = upd.targetBoard == "ALL" || upd.targetBoard == profile.board
            val gradeOk = upd.targetGradeInt == 0 || upd.targetGradeInt == profile.gradeInt
            boardOk && gradeOk
        }.sortedByDescending { it.createdAt?.seconds ?: 0L }
    }

    // Track seen update IDs to trigger real local OS notifications for newly arriving updates
    var seenUpdateIds by remember { mutableStateOf<Set<String>>(emptySet()) }
    var initializedUpdates by remember { mutableStateOf(false) }
    var unreadCount by remember { mutableIntStateOf(0) }

    LaunchedEffect(myUpdates, profile.alertsEnabled) {
        if (myUpdates.isEmpty()) return@LaunchedEffect
        val currentIds = myUpdates.map { it.id }.toSet()
        if (!initializedUpdates) {
            seenUpdateIds = currentIds
            initializedUpdates = true
        } else {
            val fresh = myUpdates.filter { it.id !in seenUpdateIds }
            if (fresh.isNotEmpty()) {
                unreadCount += fresh.size
                if (profile.alertsEnabled) {
                    fresh.take(2).forEach { upd ->
                        ExamNotificationHelper.showExamUpdateNotification(
                            context = context,
                            notificationId = upd.id.hashCode(),
                            title = "Anadkat Academy • ${upd.categoryEnum.label}",
                            message = "${upd.title}: ${upd.message}"
                        )
                    }
                }
                seenUpdateIds = seenUpdateIds + currentIds
            }
        }
    }

    var activeTab by remember { mutableStateOf(StudentTab.HOME) }
    var studySubTab by remember { mutableIntStateOf(0) } // 0 = HW, 1 = Tests
    var updatesSubTab by remember { mutableIntStateOf(0) } // 0 = Updates, 1 = Profile
    var submittingHomework by remember { mutableStateOf<HomeworkAssignment?>(null) }
    var showAbout by remember { mutableStateOf(false) }

    val notifPermissionLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.RequestPermission()
    ) { granted ->
        if (granted) {
            ExamNotificationHelper.ensureChannel(context)
            Toast.makeText(context, "Exam alerts enabled!", Toast.LENGTH_SHORT).show()
            profileViewModel.toggleAlerts(true)
        } else {
            Toast.makeText(context, "Notification permission denied. Updates still appear in-app.", Toast.LENGTH_SHORT).show()
        }
    }

    val myHomework = remember(allHomework, profile, student) {
        val exactBatch = student?.batchId.orEmpty()
        allHomework.filter { hw ->
            val boardGradeMatch = hw.board == profile.board && hw.gradeInt == profile.gradeInt
            val branchMatch = hw.batchId.isBlank() ||
                (exactBatch.isNotBlank() && hw.batchId == exactBatch) ||
                hw.batchId.endsWith("_${profile.branchEnum.name.lowercase()}")
            boardGradeMatch && branchMatch
        }.sortedByDescending { it.createdAt?.seconds ?: 0L }
    }

    val pendingPdfCount = remember(myHomework, submissions) {
        myHomework.count { hw ->
            hw.submissionTypeEnum == SubmissionType.HOME_PDF_REQUIRED &&
                submissions.none { it.homeworkId == hw.id }
        }
    }

    BoxWithConstraints(modifier = Modifier.fillMaxSize()) {
        val useRail = maxWidth >= 700.dp

        Scaffold(
            contentWindowInsets = WindowInsets.safeDrawing,
            snackbarHost = { SnackbarHost(snackbarHostState) },
            bottomBar = {
                if (!useRail) {
                    NavigationBar(containerColor = MaterialTheme.colorScheme.surface) {
                        StudentTab.entries.forEach { tab ->
                            NavigationBarItem(
                                selected = activeTab == tab,
                                onClick = {
                                    activeTab = tab
                                    if (tab == StudentTab.UPDATES) unreadCount = 0
                                },
                                icon = {
                                    if (tab == StudentTab.UPDATES && unreadCount > 0) {
                                        BadgedBox(badge = { Badge { Text("$unreadCount") } }) {
                                            Icon(tab.icon, tab.label)
                                        }
                                    } else {
                                        Icon(tab.icon, tab.label)
                                    }
                                },
                                label = { Text(tab.label, maxLines = 1) },
                                modifier = Modifier.testTag("student_tab_${tab.name.lowercase()}")
                            )
                        }
                    }
                }
            }
        ) { innerPadding ->
            Row(modifier = Modifier.fillMaxSize().padding(innerPadding)) {
                if (useRail) {
                    NavigationRail(containerColor = MaterialTheme.colorScheme.surface) {
                        Spacer(Modifier.height(12.dp))
                        StudentTab.entries.forEach { tab ->
                            NavigationRailItem(
                                selected = activeTab == tab,
                                onClick = {
                                    activeTab = tab
                                    if (tab == StudentTab.UPDATES) unreadCount = 0
                                },
                                icon = { Icon(tab.icon, tab.label) },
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
                        StudentTab.HOME -> StudentHomeTab(
                            profile = profile,
                            student = student,
                            pendingPdfCount = pendingPdfCount,
                            results = results,
                            updates = myUpdates,
                            onGoToHomework = { activeTab = StudentTab.STUDY; studySubTab = 0 },
                            onGoToResults = { activeTab = StudentTab.STUDY; studySubTab = 1 },
                            onGoToFees = { activeTab = StudentTab.FEES },
                            onGoToUpdates = { activeTab = StudentTab.UPDATES; updatesSubTab = 0; unreadCount = 0 },
                            onGoToProfile = { activeTab = StudentTab.UPDATES; updatesSubTab = 1 },
                            modifier = contentMod
                        )
                        StudentTab.ATTENDANCE -> StudentAttendanceTab(
                            student = student,
                            attendance = attendance,
                            modifier = contentMod
                        )
                        StudentTab.STUDY -> StudentHomeworkAndResultsTab(
                            subTab = studySubTab,
                            onSubTabChange = { studySubTab = it },
                            homeworkList = myHomework,
                            submissions = submissions,
                            results = results,
                            onSubmitPdf = { hw -> submittingHomework = hw },
                            onOpenHwAttachment = { hw ->
                                scope.launch {
                                    Toast.makeText(context, "Opening ${hw.attachmentName}...", Toast.LENGTH_SHORT).show()
                                    viewModel.loadHomeworkChunks(hw.id)
                                        .onSuccess { chunks ->
                                            val bytes = MediaFileHelper.decodeChunksToBytes(chunks)
                                            MediaFileHelper.openBytesWithSystemViewer(context, bytes, hw.attachmentName, hw.attachmentMimeType)
                                                .onFailure { Toast.makeText(context, "No viewer app found", Toast.LENGTH_SHORT).show() }
                                        }
                                        .onFailure { Toast.makeText(context, "Failed to open attachment", Toast.LENGTH_SHORT).show() }
                                }
                            },
                            onOpenOwnPdf = { sub ->
                                scope.launch {
                                    Toast.makeText(context, "Opening ${sub.fileName}...", Toast.LENGTH_SHORT).show()
                                    viewModel.loadOwnSubmissionChunks(sub.id)
                                        .onSuccess { chunks ->
                                            val bytes = MediaFileHelper.decodeChunksToBytes(chunks)
                                            MediaFileHelper.openBytesWithSystemViewer(context, bytes, sub.fileName, sub.mimeType)
                                                .onFailure { Toast.makeText(context, "Install a PDF viewer app", Toast.LENGTH_SHORT).show() }
                                        }
                                        .onFailure { Toast.makeText(context, "Failed to download PDF", Toast.LENGTH_SHORT).show() }
                                }
                            },
                            modifier = contentMod
                        )
                        StudentTab.FEES -> StudentFeesTab(
                            student = student,
                            payments = payments,
                            modifier = contentMod
                        )
                        StudentTab.UPDATES -> StudentUpdatesAndProfileTab(
                            subTab = updatesSubTab,
                            onSubTabChange = { updatesSubTab = it },
                            profile = profile,
                            batches = batches,
                            updates = myUpdates,
                            profileBusy = profileBusy,
                            onToggleAlerts = { enabled ->
                                if (enabled && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                                    !ExamNotificationHelper.hasNotificationPermission(context)
                                ) {
                                    notifPermissionLauncher.launch(Manifest.permission.POST_NOTIFICATIONS)
                                } else {
                                    profileViewModel.toggleAlerts(enabled)
                                }
                            },
                            onSaveProfile = { name, sPhone, pPhone, pName, addr, board, grade, stream, branch, roll, batchId ->
                                profileViewModel.saveStudent(
                                    name, sPhone, pPhone, pName, addr, board, grade, stream, branch, roll, batchId, isUpdate = true
                                )
                            },
                            onOpenAbout = { showAbout = true },
                            onSignOut = onSignOut,
                            modifier = contentMod
                        )
                    }
                }
            }
        }
    }

    if (submittingHomework != null) {
        val hw = submittingHomework!!
        val safeStudent = student ?: StudentRecord(
            id = profile.uid,
            ownerUid = profile.uid,
            fullName = profile.displayName,
            rollNumber = profile.rollNumber,
            board = profile.board,
            grade = profile.grade,
            stream = profile.stream,
            studentPhone = profile.studentPhone,
            parentPhone = profile.parentPhone,
            address = profile.address
        )
        SubmitHomeworkPdfDialog(
            homework = hw,
            busy = busy,
            onDismiss = { submittingHomework = null },
            onSubmit = { pdfFile, link, note ->
                viewModel.submitPdfHomework(hw, safeStudent, pdfFile, link, note) {
                    submittingHomework = null
                }
            }
        )
    }

    if (showAbout) {
        AboutAcademyDialog(onDismiss = { showAbout = false })
    }
}

@Composable
private fun StudentHomeTab(
    profile: UserProfile,
    student: StudentRecord?,
    pendingPdfCount: Int,
    results: List<TestResult>,
    updates: List<ExamUpdate>,
    onGoToHomework: () -> Unit,
    onGoToResults: () -> Unit,
    onGoToFees: () -> Unit,
    onGoToUpdates: () -> Unit,
    onGoToProfile: () -> Unit,
    modifier: Modifier = Modifier
) {
    val attPct = student?.attendancePercent ?: 0
    val avgScore = if (results.isEmpty()) 0 else results.map { it.percentage }.average().roundToInt()
    val pendingFee = student?.pendingFee ?: 0L
    val latestUpdate = updates.firstOrNull()

    LazyColumn(
        modifier = modifier,
        contentPadding = PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        item {
            AcademyHeroBanner(
                eyebrow = AcademyFormat.batchDisplayLabel(profile.boardEnum, profile.gradeInt, profile.streamEnum, profile.branchEnum),
                title = "Hello, ${profile.displayName.substringBefore(" ").ifBlank { "Student" }}",
                subtitle = if (profile.rollNumber.isNotBlank()) "Roll #${profile.rollNumber} • ${profile.branchEnum.shortLabel} Branch"
                else "${profile.branchEnum.label} • Anadkat Academy",
                trailing = {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        ThemeModeIconButton(tint = Color.White)
                        AttendanceDonutRing(percentage = attPct, size = 68.dp)
                    }
                }
            )
        }

        if (pendingPdfCount > 0) {
            item {
                AcademyCard(onClick = onGoToHomework, modifier = Modifier.fillMaxWidth()) {
                    Row(
                        modifier = Modifier.padding(14.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Box(
                            modifier = Modifier
                                .size(40.dp)
                                .clip(RoundedCornerShape(12.dp))
                                .background(AcademyTheme.semantic.dangerContainer),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(Icons.Rounded.UploadFile, "Homework PDF due", tint = AcademyTheme.semantic.danger)
                        }
                        Spacer(Modifier.width(12.dp))
                        Column(modifier = Modifier.weight(1f)) {
                            Text("$pendingPdfCount PDF Homework Pending", style = MaterialTheme.typography.titleSmall)
                            Text("Tap to view worksheet and upload your PDF from home.", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                    }
                }
            }
        }

        item {
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp), modifier = Modifier.fillMaxWidth()) {
                KpiMetricCard(
                    label = "Avg Test Score",
                    value = if (results.isEmpty()) "—" else "$avgScore%",
                    caption = "${results.size} test(s) graded",
                    icon = Icons.Rounded.AutoGraph,
                    accent = AcademyTheme.semantic.info,
                    accentContainer = AcademyTheme.semantic.infoContainer,
                    modifier = Modifier.weight(1f).testTag("home_score_card").let { m -> m }
                )
                KpiMetricCard(
                    label = "Fee Balance",
                    value = AcademyFormat.formatInr(pendingFee),
                    caption = student?.feeStatusEnum?.label ?: "Pending",
                    icon = Icons.Rounded.Payments,
                    accent = if (pendingFee > 0L) AcademyTheme.semantic.warning else AcademyTheme.semantic.success,
                    accentContainer = if (pendingFee > 0L) AcademyTheme.semantic.warningContainer else AcademyTheme.semantic.successContainer,
                    modifier = Modifier.weight(1f)
                )
            }
        }

        item {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth()) {
                OutlinedButton(onClick = onGoToHomework, modifier = Modifier.weight(1f)) { Text("Homework") }
                OutlinedButton(onClick = onGoToResults, modifier = Modifier.weight(1f)) { Text("Results") }
                OutlinedButton(onClick = onGoToFees, modifier = Modifier.weight(1f)) { Text("Fees") }
            }
        }

        if (latestUpdate != null) {
            item {
                Text("Latest Exam Alert", style = MaterialTheme.typography.titleMedium)
            }
            item {
                AcademyCard(onClick = onGoToUpdates, modifier = Modifier.fillMaxWidth()) {
                    Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                        StatusPill(
                            latestUpdate.categoryEnum.label,
                            if (latestUpdate.important) AcademyTheme.semantic.danger else AcademyTheme.semantic.goldAccent,
                            if (latestUpdate.important) AcademyTheme.semantic.dangerContainer else AcademyTheme.semantic.goldContainer
                        )
                        Text(latestUpdate.title, style = MaterialTheme.typography.titleMedium)
                        Text(latestUpdate.message, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                }
            }
        }

        item {
            AcademyCard(onClick = onGoToProfile, modifier = Modifier.fillMaxWidth()) {
                Row(modifier = Modifier.padding(14.dp), verticalAlignment = Alignment.CenterVertically) {
                    Icon(Icons.Rounded.Person, "Profile", tint = AcademyTheme.semantic.goldAccent)
                    Spacer(Modifier.width(12.dp))
                    Column(modifier = Modifier.weight(1f)) {
                        Text("Registered Contact Profile", style = MaterialTheme.typography.titleSmall)
                        Text(
                            "Student: ${profile.studentPhone} • Parent: ${profile.parentPhone}",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Text(profile.address, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant, maxLines = 1)
                    }
                }
            }
        }
    }
}

@Composable
private fun StudentAttendanceTab(
    student: StudentRecord?,
    attendance: List<AttendanceRecord>,
    modifier: Modifier = Modifier
) {
    var monthOffset by remember { mutableIntStateOf(0) }
    val cal = remember(monthOffset) {
        Calendar.getInstance().apply {
            set(Calendar.DAY_OF_MONTH, 1)
            add(Calendar.MONTH, monthOffset)
        }
    }
    val monthTitle = SimpleDateFormat("MMMM yyyy", Locale.getDefault()).format(cal.time)
    val yearMonthPrefix = SimpleDateFormat("yyyy-MM", Locale.US).format(cal.time)
    val daysInMonth = cal.getActualMaximum(Calendar.DAY_OF_MONTH)
    val firstDayOfWeek = cal.get(Calendar.DAY_OF_WEEK) - 1

    val byDate = remember(attendance) { attendance.associateBy { it.date } }

    LazyColumn(
        modifier = modifier,
        contentPadding = PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        item {
            Text("Attendance Calendar", style = MaterialTheme.typography.headlineLarge)
            Text(
                "${student?.attendancePresent ?: 0} present out of ${student?.attendanceTotal ?: 0} sessions (${student?.attendancePercent ?: 0}%)",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }

        item {
            AcademyCard(modifier = Modifier.fillMaxWidth()) {
                Column(modifier = Modifier.padding(14.dp)) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        IconButton(onClick = { monthOffset -= 1 }) { Icon(Icons.Rounded.ChevronLeft, "Previous month") }
                        Text(monthTitle, style = MaterialTheme.typography.titleMedium)
                        IconButton(onClick = { monthOffset += 1 }) { Icon(Icons.Rounded.ChevronRight, "Next month") }
                    }
                    Row(modifier = Modifier.fillMaxWidth()) {
                        listOf("S", "M", "T", "W", "T", "F", "S").forEach { d ->
                            Text(
                                d, modifier = Modifier.weight(1f),
                                textAlign = TextAlign.Center,
                                style = MaterialTheme.typography.labelSmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }
                    Spacer(Modifier.height(6.dp))
                    val totalCells = firstDayOfWeek + daysInMonth
                    val rows = (totalCells + 6) / 7
                    for (r in 0 until rows) {
                        Row(modifier = Modifier.fillMaxWidth()) {
                            for (c in 0 until 7) {
                                val cell = r * 7 + c
                                val day = cell - firstDayOfWeek + 1
                                if (day in 1..daysInMonth) {
                                    val iso = String.format(Locale.US, "%s-%02d", yearMonthPrefix, day)
                                    val rec = byDate[iso]
                                    val bg = when (rec?.statusEnum) {
                                        AttendanceStatus.PRESENT -> AcademyTheme.semantic.successContainer
                                        AttendanceStatus.ABSENT -> AcademyTheme.semantic.dangerContainer
                                        AttendanceStatus.LATE -> AcademyTheme.semantic.warningContainer
                                        null -> Color.Transparent
                                    }
                                    val fg = when (rec?.statusEnum) {
                                        AttendanceStatus.PRESENT -> AcademyTheme.semantic.success
                                        AttendanceStatus.ABSENT -> AcademyTheme.semantic.danger
                                        AttendanceStatus.LATE -> AcademyTheme.semantic.warning
                                        null -> MaterialTheme.colorScheme.onSurface
                                    }
                                    Box(
                                        modifier = Modifier
                                            .weight(1f)
                                            .aspectRatio(1f)
                                            .padding(3.dp)
                                            .clip(CircleShape)
                                            .background(bg),
                                        contentAlignment = Alignment.Center
                                    ) {
                                        Text(
                                            "$day",
                                            style = MaterialTheme.typography.labelMedium.copy(
                                                color = fg,
                                                fontWeight = if (rec != null) FontWeight.Bold else FontWeight.Normal
                                            )
                                        )
                                    }
                                } else {
                                    Spacer(Modifier.weight(1f))
                                }
                            }
                        }
                    }
                }
            }
        }

        if (attendance.isEmpty()) {
            item {
                EmptyStateView(
                    title = "No attendance marked yet",
                    subtitle = "Your daily presence, late marks, and absences will appear here in real time.",
                    icon = Icons.Rounded.CalendarMonth
                )
            }
        } else {
            items(attendance.sortedByDescending { it.date }, key = { it.id }) { rec ->
                val color = when (rec.statusEnum) {
                    AttendanceStatus.PRESENT -> AcademyTheme.semantic.success
                    AttendanceStatus.ABSENT -> AcademyTheme.semantic.danger
                    AttendanceStatus.LATE -> AcademyTheme.semantic.warning
                }
                val bg = when (rec.statusEnum) {
                    AttendanceStatus.PRESENT -> AcademyTheme.semantic.successContainer
                    AttendanceStatus.ABSENT -> AcademyTheme.semantic.dangerContainer
                    AttendanceStatus.LATE -> AcademyTheme.semantic.warningContainer
                }
                AcademyCard(modifier = Modifier.fillMaxWidth()) {
                    Row(modifier = Modifier.padding(14.dp), verticalAlignment = Alignment.CenterVertically) {
                        Column(modifier = Modifier.weight(1f)) {
                            Text(AcademyFormat.formatDisplayDate(rec.date), style = MaterialTheme.typography.titleSmall)
                            Text(rec.subject.ifBlank { "Class Session" }, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                        StatusPill(rec.statusEnum.label, color, bg)
                    }
                }
            }
        }
    }
}

@Composable
private fun StudentHomeworkAndResultsTab(
    subTab: Int,
    onSubTabChange: (Int) -> Unit,
    homeworkList: List<HomeworkAssignment>,
    submissions: List<HomeworkSubmission>,
    results: List<TestResult>,
    onSubmitPdf: (HomeworkAssignment) -> Unit,
    onOpenHwAttachment: (HomeworkAssignment) -> Unit,
    onOpenOwnPdf: (HomeworkSubmission) -> Unit,
    modifier: Modifier = Modifier
) {
    val context = LocalContext.current
    LazyColumn(
        modifier = modifier,
        contentPadding = PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        item {
            Text("Homework & Results", style = MaterialTheme.typography.headlineLarge)
            Spacer(Modifier.height(10.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                FilterChip(selected = subTab == 0, onClick = { onSubTabChange(0) }, label = { Text("Homework (${homeworkList.size})") })
                FilterChip(selected = subTab == 1, onClick = { onSubTabChange(1) }, label = { Text("Test Results (${results.size})") })
            }
        }

        if (subTab == 0) {
            if (homeworkList.isEmpty()) {
                item {
                    EmptyStateView(
                        title = "No homework assigned yet",
                        subtitle = "Worksheets, photos, and PDF homework from your teachers will appear here.",
                        icon = Icons.Rounded.Assignment
                    )
                }
            } else {
                items(homeworkList, key = { it.id }) { hw ->
                    val mySub = submissions.firstOrNull { it.homeworkId == hw.id }
                    AcademyCard(modifier = Modifier.fillMaxWidth()) {
                        Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                                Column(modifier = Modifier.weight(1f)) {
                                    Text(hw.title, style = MaterialTheme.typography.titleMedium)
                                    Text(
                                        "${hw.subject} • Due ${AcademyFormat.formatDisplayDate(hw.dueDate)}",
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
                                    onClick = { onOpenHwAttachment(hw) }
                                )
                            }
                            if (hw.externalLinkUrl.isNotBlank()) {
                                OutlinedButton(onClick = {
                                    try { context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(hw.externalLinkUrl))) }
                                    catch (_: Exception) { Toast.makeText(context, "Unable to open link", Toast.LENGTH_SHORT).show() }
                                }) { Text("Open Teacher Resource Link") }
                            }

                            if (mySub != null) {
                                val stColor = when (mySub.statusEnum) {
                                    SubmissionStatus.REVIEWED -> AcademyTheme.semantic.success
                                    SubmissionStatus.NEEDS_REVISION -> AcademyTheme.semantic.danger
                                    SubmissionStatus.SUBMITTED -> AcademyTheme.semantic.warning
                                }
                                val stBg = when (mySub.statusEnum) {
                                    SubmissionStatus.REVIEWED -> AcademyTheme.semantic.successContainer
                                    SubmissionStatus.NEEDS_REVISION -> AcademyTheme.semantic.dangerContainer
                                    SubmissionStatus.SUBMITTED -> AcademyTheme.semantic.warningContainer
                                }
                                Surface(
                                    shape = RoundedCornerShape(12.dp),
                                    color = stBg.copy(alpha = 0.65f),
                                    modifier = Modifier.fillMaxWidth()
                                ) {
                                    Column(modifier = Modifier.padding(10.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                                            Text("Your PDF Submission", style = MaterialTheme.typography.labelMedium)
                                            StatusPill(mySub.statusEnum.label, stColor, stBg)
                                        }
                                        if (mySub.hasEmbeddedPdf) {
                                            TextButton(onClick = { onOpenOwnPdf(mySub) }) {
                                                Icon(Icons.Rounded.Description, null, modifier = Modifier.size(16.dp))
                                                Spacer(Modifier.width(6.dp))
                                                Text(mySub.fileName)
                                            }
                                        }
                                        if (mySub.teacherFeedback.isNotBlank()) {
                                            Text("Teacher feedback: ${mySub.teacherFeedback}", style = MaterialTheme.typography.bodySmall)
                                        }
                                    }
                                }
                            }

                            if (hw.submissionTypeEnum != SubmissionType.NOTEBOOK_ONLY) {
                                Button(
                                    onClick = { onSubmitPdf(hw) },
                                    modifier = Modifier.fillMaxWidth().testTag("submit_pdf_hw_btn")
                                ) {
                                    Icon(Icons.Rounded.UploadFile, null, modifier = Modifier.size(18.dp))
                                    Spacer(Modifier.width(8.dp))
                                    Text(if (mySub == null) "Upload PDF Homework" else "Resubmit Updated PDF")
                                }
                            }
                        }
                    }
                }
            }
        } else {
            if (results.isEmpty()) {
                item {
                    EmptyStateView(
                        title = "No test results yet",
                        subtitle = "Your unit test and board mock scores with progress graphs will show up here.",
                        icon = Icons.Rounded.AutoGraph
                    )
                }
            } else {
                val ordered = results.sortedBy { it.examDate }
                item {
                    AcademyCard(modifier = Modifier.fillMaxWidth()) {
                        Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                            Text("Performance Trend", style = MaterialTheme.typography.titleMedium)
                            ScoreTrendLineChart(
                                percentages = ordered.takeLast(6).map { it.subject.take(5) to it.percentage }
                            )
                        }
                    }
                }
                items(ordered.reversed(), key = { it.id }) { res ->
                    AcademyCard(modifier = Modifier.fillMaxWidth()) {
                        Row(modifier = Modifier.padding(14.dp), verticalAlignment = Alignment.CenterVertically) {
                            Column(modifier = Modifier.weight(1f)) {
                                Text(res.testTitle, style = MaterialTheme.typography.titleMedium)
                                Text(
                                    "${res.subject} • ${AcademyFormat.formatDisplayDate(res.examDate)}",
                                    style = MaterialTheme.typography.bodySmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                                if (res.remarks.isNotBlank()) {
                                    Text("Faculty remark: ${res.remarks}", style = MaterialTheme.typography.bodySmall)
                                }
                            }
                            Column(horizontalAlignment = Alignment.End) {
                                Text("${res.marksObtained.toInt()}/${res.maxMarks.toInt()}", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                                StatusPill("${res.percentage.toInt()}% • ${res.gradeLabel}", AcademyTheme.semantic.success, AcademyTheme.semantic.successContainer)
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun StudentFeesTab(
    student: StudentRecord?,
    payments: List<FeePayment>,
    modifier: Modifier = Modifier
) {
    val total = student?.totalAnnualFee ?: 0L
    val paid = student?.paidFee ?: 0L
    val pending = student?.pendingFee ?: 0L
    val status = student?.feeStatusEnum ?: FeeStatus.PENDING

    LazyColumn(
        modifier = modifier,
        contentPadding = PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        item {
            Text("Fees & Receipts", style = MaterialTheme.typography.headlineLarge)
        }
        item {
            AcademyCard(modifier = Modifier.fillMaxWidth()) {
                Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Annual Tuition Ledger", style = MaterialTheme.typography.titleMedium)
                        StatusPill(
                            status.label,
                            when (status) {
                                FeeStatus.PAID -> AcademyTheme.semantic.success
                                FeeStatus.PARTIAL -> AcademyTheme.semantic.warning
                                FeeStatus.PENDING -> AcademyTheme.semantic.danger
                            },
                            when (status) {
                                FeeStatus.PAID -> AcademyTheme.semantic.successContainer
                                FeeStatus.PARTIAL -> AcademyTheme.semantic.warningContainer
                                FeeStatus.PENDING -> AcademyTheme.semantic.dangerContainer
                            }
                        )
                    }
                    FeeCollectionProgressBar(collected = paid, total = total)
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                        Column {
                            Text("Paid", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                            Text(AcademyFormat.formatInr(paid), style = MaterialTheme.typography.titleMedium, color = AcademyTheme.semantic.success)
                        }
                        Column(horizontalAlignment = Alignment.End) {
                            Text("Balance Due", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                            Text(AcademyFormat.formatInr(pending), style = MaterialTheme.typography.titleMedium, color = AcademyTheme.semantic.danger)
                        }
                    }
                }
            }
        }
        item {
            Text("Payment Receipts", style = MaterialTheme.typography.titleMedium)
        }
        if (payments.isEmpty()) {
            item {
                EmptyStateView(
                    title = "No payment receipts yet",
                    subtitle = "Once the academy records your tuition installment, your official receipt appears here.",
                    icon = Icons.Rounded.ReceiptLong
                )
            }
        } else {
            items(payments.sortedByDescending { it.paidAt?.seconds ?: 0L }, key = { it.id }) { p ->
                AcademyCard(modifier = Modifier.fillMaxWidth()) {
                    Row(modifier = Modifier.padding(14.dp), verticalAlignment = Alignment.CenterVertically) {
                        Column(modifier = Modifier.weight(1f)) {
                            Text(p.installmentLabel, style = MaterialTheme.typography.titleSmall)
                            Text(
                                "${p.receiptNumber} • ${p.paymentModeEnum.label} • ${AcademyFormat.formatTimestamp(p.paidAt)}",
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                            if (p.notes.isNotBlank()) {
                                Text(p.notes, style = MaterialTheme.typography.bodySmall)
                            }
                        }
                        Text(
                            AcademyFormat.formatInr(p.amountInr),
                            style = MaterialTheme.typography.titleMedium,
                            color = AcademyTheme.semantic.success,
                            fontWeight = FontWeight.Bold
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun StudentUpdatesAndProfileTab(
    subTab: Int,
    onSubTabChange: (Int) -> Unit,
    profile: UserProfile,
    batches: List<AcademyBatch>,
    updates: List<ExamUpdate>,
    profileBusy: Boolean,
    onToggleAlerts: (Boolean) -> Unit,
    onSaveProfile: (
        fullName: String,
        studentPhone: String,
        parentPhone: String,
        parentName: String,
        address: String,
        board: AcademicBoard,
        grade: Int,
        stream: AcademicStream,
        branch: AcademyBranch,
        rollNumber: String,
        batchId: String
    ) -> Unit,
    onOpenAbout: () -> Unit,
    onSignOut: () -> Unit,
    modifier: Modifier = Modifier
) {
    LazyColumn(
        modifier = modifier,
        contentPadding = PaddingValues(16.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        item {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Text("Updates & Profile", style = MaterialTheme.typography.headlineLarge)
                Row(verticalAlignment = Alignment.CenterVertically) {
                    IconButton(
                        onClick = onOpenAbout,
                        modifier = Modifier.testTag("student_about_icon_button")
                    ) {
                        Icon(Icons.Rounded.Info, "About Anadkat Academy")
                    }
                    ThemeModeIconButton()
                    IconButton(onClick = onSignOut) {
                        Icon(Icons.AutoMirrored.Rounded.Logout, "Sign out")
                    }
                }
            }
            Spacer(Modifier.height(8.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                FilterChip(selected = subTab == 0, onClick = { onSubTabChange(0) }, label = { Text("Exam Updates") })
                FilterChip(selected = subTab == 1, onClick = { onSubTabChange(1) }, label = { Text("My Profile") })
            }
        }

        if (subTab == 0) {
            item {
                AcademyCard(modifier = Modifier.fillMaxWidth()) {
                    Row(modifier = Modifier.padding(14.dp), verticalAlignment = Alignment.CenterVertically) {
                        Column(modifier = Modifier.weight(1f)) {
                            Text("Device Exam Notifications", style = MaterialTheme.typography.titleSmall)
                            Text("Get instant tray alerts for new exam dates, results, and homework.", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                        Switch(checked = profile.alertsEnabled, onCheckedChange = onToggleAlerts)
                    }
                }
            }
            if (updates.isEmpty()) {
                item {
                    EmptyStateView(
                        title = "You're all caught up",
                        subtitle = "Exam schedules, timetable updates, and result alerts will appear live here.",
                        icon = Icons.Rounded.NotificationsActive
                    )
                }
            } else {
                items(updates, key = { it.id }) { upd ->
                    AcademyCard(modifier = Modifier.fillMaxWidth()) {
                        Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                                StatusPill(
                                    upd.categoryEnum.label,
                                    if (upd.important) AcademyTheme.semantic.danger else AcademyTheme.semantic.info,
                                    if (upd.important) AcademyTheme.semantic.dangerContainer else AcademyTheme.semantic.infoContainer
                                )
                                Text(AcademyFormat.formatTimestamp(upd.createdAt), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                            }
                            Text(upd.title, style = MaterialTheme.typography.titleMedium)
                            Text(upd.message, style = MaterialTheme.typography.bodySmall)
                            if (upd.examDate.isNotBlank()) {
                                Text("Exam / Due Date: ${AcademyFormat.formatDisplayDate(upd.examDate)}", style = MaterialTheme.typography.labelSmall, color = AcademyTheme.semantic.goldAccent)
                            }
                        }
                    }
                }
            }
        } else {
            item {
                val themeController = LocalThemeController.current
                AcademyCard(modifier = Modifier.fillMaxWidth()) {
                    Row(
                        modifier = Modifier.padding(horizontal = 16.dp, vertical = 12.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column(modifier = Modifier.weight(1f)) {
                            Text("Dark Mode", style = MaterialTheme.typography.titleSmall)
                            Text(
                                text = if (themeController.isDark) "Deep petrol teal night theme active" else "Bright sage & white day theme active",
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                        Switch(
                            checked = themeController.isDark,
                            onCheckedChange = themeController.onSetDark,
                            modifier = Modifier.testTag("profile_dark_mode_switch")
                        )
                    }
                }
            }
            item {
                AcademyCard(
                    onClick = onOpenAbout,
                    modifier = Modifier.fillMaxWidth().testTag("profile_about_academy_card")
                ) {
                    Row(
                        modifier = Modifier.padding(horizontal = 16.dp, vertical = 14.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Icon(
                            imageVector = Icons.Rounded.Info,
                            contentDescription = null,
                            tint = AcademyTheme.semantic.goldAccent,
                            modifier = Modifier.size(22.dp)
                        )
                        Spacer(Modifier.width(12.dp))
                        Column(modifier = Modifier.weight(1f)) {
                            Text("About MIT Sir's Anadkat Academy", style = MaterialTheme.typography.titleSmall)
                            Text(
                                text = "Founded 2010 • Timings, boards, campus address & contact",
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                        Icon(
                            imageVector = Icons.Rounded.ChevronRight,
                            contentDescription = "Open About",
                            tint = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
            }
            item {
                var fullName by remember(profile) { mutableStateOf(profile.displayName) }
                var studentPhone by remember(profile) { mutableStateOf(profile.studentPhone) }
                var parentPhone by remember(profile) { mutableStateOf(profile.parentPhone) }
                var address by remember(profile) { mutableStateOf(profile.address) }
                var rollNumber by remember(profile) { mutableStateOf(profile.rollNumber) }
                var branch by remember(profile) { mutableStateOf(profile.branchEnum) }
                var board by remember(profile) { mutableStateOf(profile.boardEnum) }
                var grade by remember(profile) { mutableIntStateOf(profile.gradeInt) }
                var stream by remember(profile) { mutableStateOf(profile.streamEnum) }
                var error by remember { mutableStateOf<String?>(null) }

                val availableStreams = remember(grade) { AcademicStream.availableForGrade(grade) }
                if (stream !in availableStreams) stream = availableStreams.first()
                val matchedBatch = batches.firstOrNull {
                    it.branchEnum == branch && it.boardEnum == board && it.gradeInt == grade && it.streamEnum == stream
                }

                AcademyCard(modifier = Modifier.fillMaxWidth()) {
                    Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                        Text("Student Details (All Required)", style = MaterialTheme.typography.titleMedium)
                        OutlinedTextField(
                            value = fullName, onValueChange = { fullName = it; error = null },
                            label = { Text("Full Name *") }, leadingIcon = { Icon(Icons.Rounded.Person, null) },
                            singleLine = true, keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Words),
                            modifier = Modifier.fillMaxWidth()
                        )
                        OutlinedTextField(
                            value = studentPhone, onValueChange = { studentPhone = it; error = null },
                            label = { Text("Student Mobile Number *") }, leadingIcon = { Icon(Icons.Rounded.Phone, null) },
                            singleLine = true, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone),
                            modifier = Modifier.fillMaxWidth()
                        )
                        OutlinedTextField(
                            value = parentPhone, onValueChange = { parentPhone = it; error = null },
                            label = { Text("Parent Mobile Number *") }, leadingIcon = { Icon(Icons.Rounded.Phone, null) },
                            singleLine = true, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone),
                            modifier = Modifier.fillMaxWidth()
                        )
                        OutlinedTextField(
                            value = address, onValueChange = { address = it; error = null },
                            label = { Text("Full Residential Address *") }, leadingIcon = { Icon(Icons.Rounded.Home, null) },
                            minLines = 2, maxLines = 4, modifier = Modifier.fillMaxWidth()
                        )
                        OutlinedTextField(
                            value = rollNumber, onValueChange = { rollNumber = it },
                            label = { Text("Roll Number") }, singleLine = true, modifier = Modifier.fillMaxWidth()
                        )
                        Text("Branch *", style = MaterialTheme.typography.labelLarge)
                        Row(modifier = Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                            AcademyBranch.entries.forEach { br ->
                                FilterChip(selected = branch == br, onClick = { branch = br }, label = { Text(br.shortLabel) })
                            }
                        }
                        Row(modifier = Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                            AcademicBoard.entries.forEach { b ->
                                FilterChip(selected = board == b, onClick = { board = b }, label = { Text(b.shortLabel) })
                            }
                        }
                        Row(modifier = Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                            (6..12).forEach { g ->
                                FilterChip(selected = grade == g, onClick = { grade = g }, label = { Text("${g}th") })
                            }
                        }
                        Row(modifier = Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                            availableStreams.forEach { s ->
                                FilterChip(selected = stream == s, onClick = { stream = s }, label = { Text(s.label) })
                            }
                        }
                        if (matchedBatch != null) {
                            Text(
                                text = "Batch: ${matchedBatch.name}",
                                style = MaterialTheme.typography.bodySmall.copy(fontWeight = FontWeight.SemiBold),
                                color = AcademyTheme.semantic.goldAccent
                            )
                        }
                        if (error != null) ErrorNoticeCard(error!!)
                        Button(
                            onClick = {
                                when {
                                    fullName.trim().length < 2 -> error = "Enter your full name."
                                    !AcademyFormat.isValidPhone(studentPhone) -> error = "Enter valid 10-digit student mobile."
                                    !AcademyFormat.isValidPhone(parentPhone) -> error = "Enter valid 10-digit parent mobile."
                                    address.trim().length < 10 -> error = "Enter full residential address."
                                    else -> onSaveProfile(
                                        fullName, studentPhone, parentPhone, "", address,
                                        board, grade, stream, branch, rollNumber, matchedBatch?.id ?: ""
                                    )
                                }
                            },
                            enabled = !profileBusy,
                            modifier = Modifier.fillMaxWidth()
                        ) {
                            if (profileBusy) CircularProgressIndicator(Modifier.size(18.dp), strokeWidth = 2.dp)
                            else Text("Save Profile Changes")
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun SubmitHomeworkPdfDialog(
    homework: HomeworkAssignment,
    busy: Boolean,
    onDismiss: () -> Unit,
    onSubmit: (pdfFile: PreparedUploadFile?, externalLink: String, note: String) -> Unit
) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()

    var preparedPdf by remember { mutableStateOf<PreparedUploadFile?>(null) }
    var processing by remember { mutableStateOf(false) }
    var externalLink by remember { mutableStateOf("") }
    var studentNote by remember { mutableStateOf("") }
    var error by remember { mutableStateOf<String?>(null) }

    val pdfPicker = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.OpenDocument()
    ) { uri ->
        if (uri != null) {
            scope.launch {
                processing = true
                error = null
                MediaFileHelper.preparePdfFromUri(context, uri)
                    .onSuccess { preparedPdf = it }
                    .onFailure { error = it.message ?: "Could not load PDF file." }
                processing = false
            }
        }
    }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = {
            Column {
                Text("Submit Homework PDF", style = MaterialTheme.typography.headlineSmall)
                Text(homework.title, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        },
        text = {
            Column(
                modifier = Modifier
                    .heightIn(max = 420.dp)
                    .verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Text(
                    "Select your completed homework as a PDF file (max 2 MB for direct upload, or paste a Google Drive PDF link for larger scans).",
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                OutlinedButton(
                    onClick = { pdfPicker.launch(arrayOf("application/pdf")) },
                    enabled = !processing,
                    modifier = Modifier.fillMaxWidth().testTag("choose_student_pdf_btn")
                ) {
                    Icon(Icons.Rounded.Description, null, modifier = Modifier.size(18.dp))
                    Spacer(Modifier.width(8.dp))
                    Text(if (preparedPdf == null) "Choose PDF from Device" else "Change PDF File")
                }
                if (processing) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        CircularProgressIndicator(Modifier.size(18.dp), strokeWidth = 2.dp)
                        Spacer(Modifier.width(8.dp))
                        Text("Validating PDF...", style = MaterialTheme.typography.bodySmall)
                    }
                } else if (preparedPdf != null) {
                    AttachmentPreviewChip(
                        fileName = preparedPdf!!.fileName,
                        mimeType = preparedPdf!!.mimeType,
                        sizeLabel = AcademyFormat.formatFileSize(preparedPdf!!.sizeBytes),
                        onClick = { preparedPdf = null }
                    )
                }
                OutlinedTextField(
                    value = externalLink, onValueChange = { externalLink = it; error = null },
                    label = { Text("Or Paste Drive PDF Link") },
                    leadingIcon = { Icon(Icons.Rounded.AttachFile, null) },
                    singleLine = true, modifier = Modifier.fillMaxWidth()
                )
                OutlinedTextField(
                    value = studentNote, onValueChange = { studentNote = it },
                    label = { Text("Note for Teacher (Optional)") },
                    minLines = 2, maxLines = 3, modifier = Modifier.fillMaxWidth()
                )
                if (error != null) ErrorNoticeCard(error!!)
            }
        },
        confirmButton = {
            Button(
                onClick = {
                    if (preparedPdf == null && externalLink.isBlank()) {
                        error = "Please select a PDF file or provide a Drive PDF link."
                    } else {
                        onSubmit(preparedPdf, externalLink, studentNote)
                    }
                },
                enabled = !busy && !processing,
                modifier = Modifier.testTag("confirm_submit_pdf_btn")
            ) {
                if (busy) CircularProgressIndicator(Modifier.size(18.dp), strokeWidth = 2.dp)
                else Text("Submit PDF")
            }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Cancel") } }
    )
}

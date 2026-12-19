package com.example.ui.screens

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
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
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.Logout
import androidx.compose.material.icons.rounded.Badge
import androidx.compose.material.icons.rounded.CheckCircle
import androidx.compose.material.icons.rounded.Home
import androidx.compose.material.icons.rounded.Person
import androidx.compose.material.icons.rounded.Phone
import androidx.compose.material.icons.rounded.School
import androidx.compose.material.icons.rounded.Shield
import androidx.compose.material.icons.rounded.SupervisorAccount
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import com.example.data.AcademyBatch
import com.example.data.AcademyBranch
import com.example.data.AcademyFormat
import com.example.data.AcademicBoard
import com.example.data.AcademicStream
import com.example.data.UserRole
import com.example.ui.components.AcademyCard
import com.example.ui.components.AcademyHeroBanner
import com.example.ui.components.ErrorNoticeCard
import com.example.ui.theme.AcademyTheme
import com.example.ui.theme.ThemeModeIconButton

@Composable
fun OnboardingScreen(
    defaultDisplayName: String,
    isMainAdmin: Boolean = false,
    batches: List<AcademyBatch>,
    busy: Boolean,
    errorMessage: String?,
    onSaveTeacher: (name: String, phone: String, subjects: String, branch: AcademyBranch) -> Unit,
    onSaveStudent: (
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
    onSignOut: () -> Unit
) {
    var selectedRole by remember { mutableStateOf(UserRole.STUDENT) }
    var selectedBranch by remember { mutableStateOf(AcademyBranch.GGC) }

    // Common & Teacher fields
    var fullName by remember { mutableStateOf(defaultDisplayName) }
    var teacherPhone by remember { mutableStateOf("") }
    var teacherSubjects by remember { mutableStateOf("Mathematics, Physics, Science") }

    // Mandatory Student fields
    var studentPhone by remember { mutableStateOf("") }
    var parentName by remember { mutableStateOf("") }
    var parentPhone by remember { mutableStateOf("") }
    var address by remember { mutableStateOf("") }
    var rollNumber by remember { mutableStateOf("") }
    var selectedBoard by remember { mutableStateOf(AcademicBoard.CBSE) }
    var selectedGrade by remember { mutableIntStateOf(10) }
    var selectedStream by remember { mutableStateOf(AcademicStream.FOUNDATION) }
    var validationError by remember { mutableStateOf<String?>(null) }

    val availableStreams = remember(selectedGrade) { AcademicStream.availableForGrade(selectedGrade) }
    if (selectedStream !in availableStreams) {
        selectedStream = availableStreams.first()
    }

    val matchingBatch = remember(batches, selectedBranch, selectedBoard, selectedGrade, selectedStream) {
        batches.firstOrNull {
            it.branchEnum == selectedBranch &&
                it.boardEnum == selectedBoard &&
                it.gradeInt == selectedGrade &&
                it.streamEnum == selectedStream
        }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .windowInsetsPadding(WindowInsets.safeDrawing)
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp, vertical = 16.dp),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Column(modifier = Modifier.widthIn(max = 600.dp)) {
            AcademyHeroBanner(
                eyebrow = "Welcome to Anadkat Academy",
                title = "Complete Your Profile",
                subtitle = "Select your portal to unlock role-specific academic tools.",
                trailing = {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        ThemeModeIconButton(tint = androidx.compose.ui.graphics.Color.White)
                        IconButton(onClick = onSignOut) {
                            Icon(
                                imageVector = Icons.AutoMirrored.Rounded.Logout,
                                contentDescription = "Sign out",
                                tint = androidx.compose.ui.graphics.Color.White
                            )
                        }
                    }
                }
            )

            Spacer(Modifier.height(20.dp))

            Text(
                text = "Choose Your Portal",
                style = MaterialTheme.typography.titleMedium,
                color = MaterialTheme.colorScheme.onBackground
            )
            Spacer(Modifier.height(10.dp))

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                RoleSelectionCard(
                    title = "Student / Parent",
                    subtitle = "Attendance, homework PDF & results",
                    icon = Icons.Rounded.School,
                    selected = selectedRole == UserRole.STUDENT,
                    onClick = {
                        selectedRole = UserRole.STUDENT
                        validationError = null
                    },
                    modifier = Modifier.weight(1f).testTag("role_student_card")
                )
                RoleSelectionCard(
                    title = "Admin / Teacher",
                    subtitle = "Analytics, attendance, fees & HW",
                    icon = Icons.Rounded.SupervisorAccount,
                    selected = selectedRole == UserRole.TEACHER,
                    onClick = {
                        selectedRole = UserRole.TEACHER
                        validationError = null
                    },
                    modifier = Modifier.weight(1f).testTag("role_teacher_card")
                )
            }

            Spacer(Modifier.height(20.dp))

            AcademyCard(modifier = Modifier.fillMaxWidth()) {
                Column(
                    modifier = Modifier.padding(18.dp),
                    verticalArrangement = Arrangement.spacedBy(14.dp)
                ) {
                    Text(
                        text = if (selectedRole == UserRole.STUDENT) {
                            "Mandatory Student Information"
                        } else {
                            "Faculty Profile Details"
                        },
                        style = MaterialTheme.typography.titleMedium
                    )

                    OutlinedTextField(
                        value = fullName,
                        onValueChange = { fullName = it; validationError = null },
                        label = { Text("Full Name *") },
                        leadingIcon = { Icon(Icons.Rounded.Person, contentDescription = null) },
                        singleLine = true,
                        keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Words),
                        modifier = Modifier.fillMaxWidth().testTag("onboarding_full_name")
                    )

                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Text("Branch *", style = MaterialTheme.typography.labelLarge)
                        Row(
                            modifier = Modifier.horizontalScroll(rememberScrollState()),
                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                        ) {
                            AcademyBranch.entries.forEach { branch ->
                                FilterChip(
                                    selected = selectedBranch == branch,
                                    onClick = { selectedBranch = branch },
                                    label = { Text(branch.shortLabel) },
                                    modifier = Modifier.testTag("onboarding_branch_${branch.name.lowercase()}")
                                )
                            }
                        }
                        Text(
                            text = "${selectedBranch.label} • ${selectedBranch.badgeLabel}",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }

                    if (selectedRole == UserRole.TEACHER) {
                        OutlinedTextField(
                            value = teacherPhone,
                            onValueChange = { teacherPhone = it },
                            label = { Text("Mobile Number") },
                            leadingIcon = { Icon(Icons.Rounded.Phone, contentDescription = null) },
                            singleLine = true,
                            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone),
                            modifier = Modifier.fillMaxWidth()
                        )
                        OutlinedTextField(
                            value = teacherSubjects,
                            onValueChange = { teacherSubjects = it },
                            label = { Text("Subjects Taught") },
                            placeholder = { Text("e.g. Maths, Physics, Accountancy") },
                            singleLine = false,
                            maxLines = 2,
                            modifier = Modifier.fillMaxWidth()
                        )
                        if (!isMainAdmin) {
                            Surface(
                                shape = RoundedCornerShape(12.dp),
                                color = AcademyTheme.semantic.warningContainer,
                                modifier = Modifier.fillMaxWidth()
                            ) {
                                Row(
                                    modifier = Modifier.padding(12.dp),
                                    verticalAlignment = Alignment.CenterVertically
                                ) {
                                    Icon(
                                        imageVector = Icons.Rounded.Shield,
                                        contentDescription = null,
                                        tint = AcademyTheme.semantic.warning,
                                        modifier = Modifier.size(18.dp)
                                    )
                                    Spacer(Modifier.width(10.dp))
                                    Text(
                                        text = "Teacher Dashboard access requires approval from the Main Admin (${AcademyFormat.MAIN_ADMIN_EMAIL}).",
                                        style = MaterialTheme.typography.bodySmall,
                                        color = MaterialTheme.colorScheme.onSurface
                                    )
                                }
                            }
                        }
                    } else {
                        OutlinedTextField(
                            value = studentPhone,
                            onValueChange = { studentPhone = it.filter { c -> c.isDigit() || c == '+' || c == ' ' }; validationError = null },
                            label = { Text("Student Mobile Number *") },
                            placeholder = { Text("10-digit mobile number") },
                            leadingIcon = { Icon(Icons.Rounded.Phone, contentDescription = null) },
                            singleLine = true,
                            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone),
                            modifier = Modifier.fillMaxWidth().testTag("onboarding_student_phone")
                        )

                        OutlinedTextField(
                            value = parentPhone,
                            onValueChange = { parentPhone = it.filter { c -> c.isDigit() || c == '+' || c == ' ' }; validationError = null },
                            label = { Text("Parent Mobile Number *") },
                            placeholder = { Text("10-digit parent mobile number") },
                            leadingIcon = { Icon(Icons.Rounded.Phone, contentDescription = null) },
                            singleLine = true,
                            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone),
                            modifier = Modifier.fillMaxWidth().testTag("onboarding_parent_phone")
                        )

                        OutlinedTextField(
                            value = parentName,
                            onValueChange = { parentName = it },
                            label = { Text("Parent / Guardian Name") },
                            singleLine = true,
                            keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Words),
                            modifier = Modifier.fillMaxWidth()
                        )

                        OutlinedTextField(
                            value = address,
                            onValueChange = { address = it; validationError = null },
                            label = { Text("Full Residential Address *") },
                            placeholder = { Text("Flat/House No., Society, Area, Ahmedabad - PIN") },
                            leadingIcon = { Icon(Icons.Rounded.Home, contentDescription = null) },
                            minLines = 2,
                            maxLines = 4,
                            keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Sentences),
                            modifier = Modifier.fillMaxWidth().testTag("onboarding_address")
                        )

                        OutlinedTextField(
                            value = rollNumber,
                            onValueChange = { rollNumber = it },
                            label = { Text("Academy Roll Number (if assigned)") },
                            leadingIcon = { Icon(Icons.Rounded.Badge, contentDescription = null) },
                            singleLine = true,
                            modifier = Modifier.fillMaxWidth()
                        )

                        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            Text("Board *", style = MaterialTheme.typography.labelLarge)
                            Row(
                                modifier = Modifier.horizontalScroll(rememberScrollState()),
                                horizontalArrangement = Arrangement.spacedBy(8.dp)
                            ) {
                                AcademicBoard.entries.forEach { board ->
                                    FilterChip(
                                        selected = selectedBoard == board,
                                        onClick = { selectedBoard = board },
                                        label = { Text(board.label) }
                                    )
                                }
                            }
                        }

                        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            Text("Class / Grade (6th to 12th) *", style = MaterialTheme.typography.labelLarge)
                            Row(
                                modifier = Modifier.horizontalScroll(rememberScrollState()),
                                horizontalArrangement = Arrangement.spacedBy(8.dp)
                            ) {
                                (6..12).forEach { g ->
                                    FilterChip(
                                        selected = selectedGrade == g,
                                        onClick = { selectedGrade = g },
                                        label = { Text("${g}th") }
                                    )
                                }
                            }
                        }

                        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            Text("Stream *", style = MaterialTheme.typography.labelLarge)
                            Row(
                                modifier = Modifier.horizontalScroll(rememberScrollState()),
                                horizontalArrangement = Arrangement.spacedBy(8.dp)
                            ) {
                                availableStreams.forEach { st ->
                                    FilterChip(
                                        selected = selectedStream == st,
                                        onClick = { selectedStream = st },
                                        label = { Text(st.label) }
                                    )
                                }
                            }
                        }

                        if (matchingBatch != null) {
                            Surface(
                                shape = RoundedCornerShape(12.dp),
                                color = AcademyTheme.semantic.goldContainer,
                                modifier = Modifier.fillMaxWidth()
                            ) {
                                Text(
                                    text = "Auto-matched batch: ${matchingBatch.name}",
                                    style = MaterialTheme.typography.bodySmall.copy(
                                        color = AcademyTheme.semantic.goldAccent,
                                        fontWeight = FontWeight.SemiBold
                                    ),
                                    modifier = Modifier.padding(12.dp)
                                )
                            }
                        } else {
                            Surface(
                                shape = RoundedCornerShape(12.dp),
                                color = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.7f),
                                modifier = Modifier.fillMaxWidth()
                            ) {
                                Text(
                                    text = "Planned batch: ${AcademyFormat.batchDisplayLabel(selectedBoard, selectedGrade, selectedStream, selectedBranch)}",
                                    style = MaterialTheme.typography.bodySmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                    modifier = Modifier.padding(12.dp)
                                )
                            }
                        }
                    }

                    val shownError = validationError ?: errorMessage
                    if (shownError != null) {
                        ErrorNoticeCard(message = shownError)
                    }

                    Spacer(Modifier.height(4.dp))
                    Button(
                        onClick = {
                            if (fullName.trim().length < 2) {
                                validationError = "Please enter your full name."
                                return@Button
                            }
                            if (selectedRole == UserRole.TEACHER) {
                                onSaveTeacher(fullName, teacherPhone, teacherSubjects, selectedBranch)
                            } else {
                                when {
                                    !AcademyFormat.isValidPhone(studentPhone) ->
                                        validationError = "Please enter a valid 10-digit student mobile number."
                                    !AcademyFormat.isValidPhone(parentPhone) ->
                                        validationError = "Please enter a valid 10-digit parent mobile number."
                                    address.trim().length < 10 ->
                                        validationError = "Please enter your complete residential address."
                                    else -> {
                                        validationError = null
                                        onSaveStudent(
                                            fullName,
                                            studentPhone,
                                            parentPhone,
                                            parentName,
                                            address,
                                            selectedBoard,
                                            selectedGrade,
                                            selectedStream,
                                            selectedBranch,
                                            rollNumber,
                                            matchingBatch?.id ?: ""
                                        )
                                    }
                                }
                            }
                        },
                        enabled = !busy,
                        shape = RoundedCornerShape(14.dp),
                        colors = ButtonDefaults.buttonColors(containerColor = MaterialTheme.colorScheme.primary),
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(52.dp)
                            .testTag("complete_onboarding_button")
                    ) {
                        if (busy) {
                            CircularProgressIndicator(
                                modifier = Modifier.size(22.dp),
                                color = MaterialTheme.colorScheme.onPrimary,
                                strokeWidth = 2.5.dp
                            )
                        } else {
                            Text(
                                text = if (selectedRole == UserRole.TEACHER) {
                                    if (isMainAdmin) "Enter Admin / Teacher Portal" else "Submit Teacher Access Request"
                                } else {
                                    "Complete Registration & Enter Portal"
                                },
                                fontWeight = FontWeight.Bold
                            )
                        }
                    }
                }
            }
            Spacer(Modifier.height(24.dp))
        }
    }
}

@Composable
private fun RoleSelectionCard(
    title: String,
    subtitle: String,
    icon: ImageVector,
    selected: Boolean,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val borderColor = if (selected) AcademyTheme.semantic.goldAccent else AcademyTheme.semantic.cardBorder
    val bgColor = if (selected) AcademyTheme.semantic.goldContainer.copy(alpha = 0.65f) else MaterialTheme.colorScheme.surface
    Surface(
        modifier = modifier
            .clip(RoundedCornerShape(18.dp))
            .clickable(onClick = onClick),
        shape = RoundedCornerShape(18.dp),
        color = bgColor,
        border = BorderStroke(if (selected) 2.dp else 1.dp, borderColor)
    ) {
        Column(modifier = Modifier.padding(14.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Box(
                    modifier = Modifier
                        .size(38.dp)
                        .clip(RoundedCornerShape(12.dp))
                        .background(
                            if (selected) AcademyTheme.semantic.goldAccent else MaterialTheme.colorScheme.surfaceVariant
                        ),
                    contentAlignment = Alignment.Center
                ) {
                    Icon(
                        imageVector = icon,
                        contentDescription = title,
                        tint = if (selected) androidx.compose.ui.graphics.Color.White else MaterialTheme.colorScheme.onSurfaceVariant,
                        modifier = Modifier.size(20.dp)
                    )
                }
                if (selected) {
                    Icon(
                        imageVector = Icons.Rounded.CheckCircle,
                        contentDescription = "Selected",
                        tint = AcademyTheme.semantic.goldAccent,
                        modifier = Modifier.size(20.dp)
                    )
                }
            }
            Spacer(Modifier.height(10.dp))
            Text(
                text = title,
                style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold),
                color = MaterialTheme.colorScheme.onSurface
            )
            Spacer(Modifier.height(2.dp))
            Text(
                text = subtitle,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
    }
}

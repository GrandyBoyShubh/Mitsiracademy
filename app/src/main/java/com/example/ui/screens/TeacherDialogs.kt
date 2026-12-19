package com.example.ui.screens

import android.content.Intent
import android.net.Uri
import android.widget.Toast
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.AttachFile
import androidx.compose.material.icons.rounded.Call
import androidx.compose.material.icons.rounded.Close
import androidx.compose.material.icons.rounded.Description
import androidx.compose.material.icons.rounded.Home
import androidx.compose.material.icons.rounded.Image
import androidx.compose.material.icons.rounded.Payments
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.FilterChip
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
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
import com.example.data.FeePayment
import com.example.data.HomeworkAssignment
import com.example.data.HomeworkSubmission
import com.example.data.PaymentMode
import com.example.data.StudentRecord
import com.example.data.SubmissionStatus
import com.example.data.SubmissionType
import com.example.data.UpdateCategory
import com.example.ui.components.AttachmentPreviewChip
import com.example.ui.components.ErrorNoticeCard
import com.example.ui.components.StatusPill
import com.example.ui.theme.AcademyTheme
import com.example.util.MediaFileHelper
import com.example.util.PreparedUploadFile
import kotlinx.coroutines.launch

@Composable
fun AddStudentDialog(
    batches: List<AcademyBatch>,
    busy: Boolean,
    onDismiss: () -> Unit,
    onSave: (
        fullName: String,
        rollNumber: String,
        board: AcademicBoard,
        grade: Int,
        stream: AcademicStream,
        branch: AcademyBranch,
        batchId: String,
        studentPhone: String,
        parentName: String,
        parentPhone: String,
        address: String,
        totalAnnualFee: Long
    ) -> Unit
) {
    var fullName by remember { mutableStateOf("") }
    var rollNumber by remember { mutableStateOf("") }
    var studentPhone by remember { mutableStateOf("") }
    var parentName by remember { mutableStateOf("") }
    var parentPhone by remember { mutableStateOf("") }
    var address by remember { mutableStateOf("") }
    var annualFeeText by remember { mutableStateOf("36000") }
    var branch by remember { mutableStateOf(AcademyBranch.GGC) }
    var board by remember { mutableStateOf(AcademicBoard.CBSE) }
    var grade by remember { mutableIntStateOf(10) }
    var stream by remember { mutableStateOf(AcademicStream.FOUNDATION) }
    var error by remember { mutableStateOf<String?>(null) }

    val availableStreams = remember(grade) { AcademicStream.availableForGrade(grade) }
    if (stream !in availableStreams) stream = availableStreams.first()
    val matchedBatch = batches.firstOrNull {
        it.branchEnum == branch && it.boardEnum == board && it.gradeInt == grade && it.streamEnum == stream
    }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Enroll New Student", style = MaterialTheme.typography.headlineSmall) },
        text = {
            Column(
                modifier = Modifier
                    .heightIn(max = 460.dp)
                    .verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                OutlinedTextField(
                    value = fullName, onValueChange = { fullName = it; error = null },
                    label = { Text("Full Name *") }, singleLine = true,
                    keyboardOptions = KeyboardOptions(capitalization = KeyboardCapitalization.Words),
                    modifier = Modifier.fillMaxWidth()
                )
                OutlinedTextField(
                    value = rollNumber, onValueChange = { rollNumber = it },
                    label = { Text("Roll Number") }, singleLine = true,
                    modifier = Modifier.fillMaxWidth()
                )
                OutlinedTextField(
                    value = studentPhone, onValueChange = { studentPhone = it; error = null },
                    label = { Text("Student Mobile *") }, singleLine = true,
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone),
                    modifier = Modifier.fillMaxWidth()
                )
                OutlinedTextField(
                    value = parentPhone, onValueChange = { parentPhone = it; error = null },
                    label = { Text("Parent Mobile *") }, singleLine = true,
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone),
                    modifier = Modifier.fillMaxWidth()
                )
                OutlinedTextField(
                    value = parentName, onValueChange = { parentName = it },
                    label = { Text("Parent Name") }, singleLine = true,
                    modifier = Modifier.fillMaxWidth()
                )
                OutlinedTextField(
                    value = address, onValueChange = { address = it; error = null },
                    label = { Text("Full Address *") }, minLines = 2, maxLines = 3,
                    modifier = Modifier.fillMaxWidth()
                )
                OutlinedTextField(
                    value = annualFeeText, onValueChange = { annualFeeText = it.filter { c -> c.isDigit() } },
                    label = { Text("Annual Fee (₹)") }, singleLine = true,
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                    modifier = Modifier.fillMaxWidth()
                )
                Text("Branch *", style = MaterialTheme.typography.labelMedium)
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    AcademyBranch.entries.forEach { br ->
                        FilterChip(
                            selected = branch == br,
                            onClick = { branch = br },
                            label = { Text(br.shortLabel) }
                        )
                    }
                }
                Text("Board", style = MaterialTheme.typography.labelMedium)
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    AcademicBoard.entries.forEach { b ->
                        FilterChip(selected = board == b, onClick = { board = b }, label = { Text(b.shortLabel) })
                    }
                }
                Text("Class / Grade", style = MaterialTheme.typography.labelMedium)
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    (6..12).forEach { g ->
                        FilterChip(selected = grade == g, onClick = { grade = g }, label = { Text("${g}th") })
                    }
                }
                Text("Stream", style = MaterialTheme.typography.labelMedium)
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    availableStreams.forEach { s ->
                        FilterChip(selected = stream == s, onClick = { stream = s }, label = { Text(s.label) })
                    }
                }
                if (error != null) ErrorNoticeCard(error!!)
            }
        },
        confirmButton = {
            Button(
                onClick = {
                    when {
                        fullName.trim().length < 2 -> error = "Enter student full name."
                        !AcademyFormat.isValidPhone(studentPhone) -> error = "Valid 10-digit student mobile required."
                        !AcademyFormat.isValidPhone(parentPhone) -> error = "Valid 10-digit parent mobile required."
                        address.trim().length < 10 -> error = "Enter full residential address."
                        else -> onSave(
                            fullName, rollNumber, board, grade, stream, branch,
                            matchedBatch?.id ?: "", studentPhone, parentName, parentPhone,
                            address, annualFeeText.toLongOrNull() ?: 0L
                        )
                    }
                },
                enabled = !busy
            ) {
                if (busy) CircularProgressIndicator(Modifier.size(18.dp), strokeWidth = 2.dp)
                else Text("Enroll")
            }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Cancel") } }
    )
}

@Composable
fun StudentDetailAndFeeDialog(
    student: StudentRecord,
    payments: List<FeePayment>,
    busy: Boolean,
    onDismiss: () -> Unit,
    onUpdateAnnualFee: (Long) -> Unit,
    onRecordPayment: (amount: Long, mode: PaymentMode, label: String, notes: String) -> Unit
) {
    val context = LocalContext.current
    var amountText by remember { mutableStateOf("") }
    var installmentLabel by remember { mutableStateOf("Installment ${payments.size + 1}") }
    var notes by remember { mutableStateOf("") }
    var paymentMode by remember { mutableStateOf(PaymentMode.UPI) }
    var annualFeeText by remember { mutableStateOf(student.totalAnnualFee.toString()) }
    var error by remember { mutableStateOf<String?>(null) }

    fun callNumber(phone: String) {
        val intent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:$phone"))
        try { context.startActivity(intent) } catch (_: Exception) {
            Toast.makeText(context, "Dialer unavailable", Toast.LENGTH_SHORT).show()
        }
    }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = {
            Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.fillMaxWidth()) {
                Column(modifier = Modifier.weight(1f)) {
                    Text(student.fullName, style = MaterialTheme.typography.headlineSmall)
                    Text(
                        AcademyFormat.batchDisplayLabel(student.boardEnum, student.gradeInt, student.streamEnum, student.branchEnum) +
                            if (student.rollNumber.isNotBlank()) " • Roll ${student.rollNumber}" else "",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
                IconButton(onClick = onDismiss) { Icon(Icons.Rounded.Close, "Close") }
            }
        },
        text = {
            Column(
                modifier = Modifier
                    .heightIn(max = 480.dp)
                    .verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                // Full contact info card
                Surface(
                    shape = RoundedCornerShape(14.dp),
                    color = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.6f),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Column(modifier = Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Text("Student Contact Profile", style = MaterialTheme.typography.labelLarge)
                        Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.fillMaxWidth()) {
                            Column(modifier = Modifier.weight(1f)) {
                                Text("Student Mobile", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                                Text(student.studentPhone, style = MaterialTheme.typography.titleSmall)
                            }
                            IconButton(onClick = { callNumber(student.studentPhone) }) {
                                Icon(Icons.Rounded.Call, "Call student", tint = AcademyTheme.semantic.success)
                            }
                        }
                        Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.fillMaxWidth()) {
                            Column(modifier = Modifier.weight(1f)) {
                                Text(
                                    if (student.parentName.isNotBlank()) "Parent (${student.parentName})" else "Parent Mobile",
                                    style = MaterialTheme.typography.bodySmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                                Text(student.parentPhone, style = MaterialTheme.typography.titleSmall)
                            }
                            IconButton(onClick = { callNumber(student.parentPhone) }) {
                                Icon(Icons.Rounded.Call, "Call parent", tint = AcademyTheme.semantic.goldAccent)
                            }
                        }
                        Row(verticalAlignment = Alignment.Top) {
                            Icon(Icons.Rounded.Home, "Address", modifier = Modifier.size(18.dp), tint = MaterialTheme.colorScheme.onSurfaceVariant)
                            Spacer(Modifier.width(8.dp))
                            Text(student.address, style = MaterialTheme.typography.bodySmall)
                        }
                    }
                }

                // Fee summary & annual fee editor
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text("Paid", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                        Text(AcademyFormat.formatInr(student.paidFee), style = MaterialTheme.typography.titleMedium, color = AcademyTheme.semantic.success)
                    }
                    Column(modifier = Modifier.weight(1f)) {
                        Text("Pending", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                        Text(AcademyFormat.formatInr(student.pendingFee), style = MaterialTheme.typography.titleMedium, color = AcademyTheme.semantic.danger)
                    }
                }

                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(
                        value = annualFeeText,
                        onValueChange = { annualFeeText = it.filter { c -> c.isDigit() } },
                        label = { Text("Total Annual Fee (₹)") },
                        singleLine = true,
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                        modifier = Modifier.weight(1f)
                    )
                    OutlinedButton(
                        onClick = { onUpdateAnnualFee(annualFeeText.toLongOrNull() ?: 0L) },
                        enabled = !busy
                    ) { Text("Set") }
                }

                HorizontalDivider()
                Text("Record New Payment", style = MaterialTheme.typography.titleSmall, fontWeight = FontWeight.Bold)
                OutlinedTextField(
                    value = amountText,
                    onValueChange = { amountText = it.filter { c -> c.isDigit() }; error = null },
                    label = { Text("Amount Paid (₹) *") },
                    leadingIcon = { Icon(Icons.Rounded.Payments, null) },
                    singleLine = true,
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                    modifier = Modifier.fillMaxWidth()
                )
                OutlinedTextField(
                    value = installmentLabel,
                    onValueChange = { installmentLabel = it },
                    label = { Text("Installment / Term Label *") },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth()
                )
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    PaymentMode.entries.forEach { mode ->
                        FilterChip(selected = paymentMode == mode, onClick = { paymentMode = mode }, label = { Text(mode.label) })
                    }
                }
                OutlinedTextField(
                    value = notes,
                    onValueChange = { notes = it },
                    label = { Text("Notes (Optional)") },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth()
                )
                if (error != null) ErrorNoticeCard(error!!)
                Button(
                    onClick = {
                        val amt = amountText.toLongOrNull() ?: 0L
                        if (amt <= 0L) {
                            error = "Enter a valid payment amount greater than ₹0."
                        } else if (installmentLabel.isBlank()) {
                            error = "Enter an installment label."
                        } else {
                            onRecordPayment(amt, paymentMode, installmentLabel, notes)
                        }
                    },
                    enabled = !busy,
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text("Record Payment & Generate Receipt")
                }

                if (payments.isNotEmpty()) {
                    HorizontalDivider()
                    Text("Receipt History (${payments.size})", style = MaterialTheme.typography.labelLarge)
                    payments.forEach { p ->
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween
                        ) {
                            Column {
                                Text(p.installmentLabel, style = MaterialTheme.typography.bodySmall, fontWeight = FontWeight.SemiBold)
                                Text("${p.receiptNumber} • ${p.paymentModeEnum.label} • ${AcademyFormat.formatTimestamp(p.paidAt)}", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                            }
                            Text(AcademyFormat.formatInr(p.amountInr), style = MaterialTheme.typography.titleSmall, color = AcademyTheme.semantic.success)
                        }
                    }
                }
            }
        },
        confirmButton = { TextButton(onClick = onDismiss) { Text("Done") } }
    )
}

@Composable
fun CreateHomeworkDialog(
    batches: List<AcademyBatch>,
    busy: Boolean,
    onDismiss: () -> Unit,
    onPost: (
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
        externalLinkUrl: String
    ) -> Unit
) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()

    var title by remember { mutableStateOf("") }
    var subject by remember { mutableStateOf("Mathematics") }
    var instructions by remember { mutableStateOf("") }
    var dueDate by remember { mutableStateOf(AcademyFormat.todayIso()) }
    var branch by remember { mutableStateOf(AcademyBranch.GGC) }
    var board by remember { mutableStateOf(AcademicBoard.CBSE) }
    var grade by remember { mutableIntStateOf(10) }
    var stream by remember { mutableStateOf(AcademicStream.FOUNDATION) }
    var submissionType by remember { mutableStateOf(SubmissionType.HOME_PDF_REQUIRED) }
    var externalLink by remember { mutableStateOf("") }
    var preparedFile by remember { mutableStateOf<PreparedUploadFile?>(null) }
    var fileProcessing by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf<String?>(null) }

    val availableStreams = remember(grade) { AcademicStream.availableForGrade(grade) }
    if (stream !in availableStreams) stream = availableStreams.first()
    val matchedBatch = batches.firstOrNull {
        it.branchEnum == branch && it.boardEnum == board && it.gradeInt == grade && it.streamEnum == stream
    }

    val photoPicker = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.PickVisualMedia()
    ) { uri ->
        if (uri != null) {
            scope.launch {
                fileProcessing = true
                error = null
                MediaFileHelper.prepareImageFromUri(context, uri)
                    .onSuccess { preparedFile = it }
                    .onFailure { error = it.message ?: "Failed to prepare image." }
                fileProcessing = false
            }
        }
    }

    val pdfPicker = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.OpenDocument()
    ) { uri ->
        if (uri != null) {
            scope.launch {
                fileProcessing = true
                error = null
                MediaFileHelper.preparePdfFromUri(context, uri)
                    .onSuccess { preparedFile = it }
                    .onFailure { error = it.message ?: "Failed to prepare PDF." }
                fileProcessing = false
            }
        }
    }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Send Homework & Media", style = MaterialTheme.typography.headlineSmall) },
        text = {
            Column(
                modifier = Modifier
                    .heightIn(max = 480.dp)
                    .verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                OutlinedTextField(
                    value = title, onValueChange = { title = it; error = null },
                    label = { Text("Homework Title *") }, singleLine = true,
                    modifier = Modifier.fillMaxWidth().testTag("hw_title_input")
                )
                OutlinedTextField(
                    value = subject, onValueChange = { subject = it; error = null },
                    label = { Text("Subject *") }, singleLine = true,
                    modifier = Modifier.fillMaxWidth()
                )
                OutlinedTextField(
                    value = instructions, onValueChange = { instructions = it; error = null },
                    label = { Text("Instructions *") }, minLines = 2, maxLines = 4,
                    modifier = Modifier.fillMaxWidth()
                )
                OutlinedTextField(
                    value = dueDate, onValueChange = { dueDate = it; error = null },
                    label = { Text("Due Date (YYYY-MM-DD) *") }, singleLine = true,
                    modifier = Modifier.fillMaxWidth()
                )
                Text("Branch / Board / Grade / Stream", style = MaterialTheme.typography.labelMedium)
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    AcademyBranch.entries.forEach { br ->
                        FilterChip(selected = branch == br, onClick = { branch = br }, label = { Text(br.shortLabel) })
                    }
                }
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    AcademicBoard.entries.forEach { b ->
                        FilterChip(selected = board == b, onClick = { board = b }, label = { Text(b.shortLabel) })
                    }
                }
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    (6..12).forEach { g ->
                        FilterChip(selected = grade == g, onClick = { grade = g }, label = { Text("${g}th") })
                    }
                }
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    availableStreams.forEach { s ->
                        FilterChip(selected = stream == s, onClick = { stream = s }, label = { Text(s.label) })
                    }
                }

                Text("Student Submission Rule", style = MaterialTheme.typography.labelMedium)
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    SubmissionType.entries.forEach { type ->
                        FilterChip(
                            selected = submissionType == type,
                            onClick = { submissionType = type },
                            label = { Text(type.label) }
                        )
                    }
                }

                Text("Attach Worksheet Photo or PDF (Max 2 MB)", style = MaterialTheme.typography.labelMedium)
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth()) {
                    OutlinedButton(
                        onClick = {
                            photoPicker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
                        },
                        enabled = !fileProcessing,
                        modifier = Modifier.weight(1f).testTag("pick_hw_photo_btn")
                    ) {
                        Icon(Icons.Rounded.Image, null, modifier = Modifier.size(18.dp))
                        Spacer(Modifier.width(6.dp))
                        Text("Photo")
                    }
                    OutlinedButton(
                        onClick = { pdfPicker.launch(arrayOf("application/pdf")) },
                        enabled = !fileProcessing,
                        modifier = Modifier.weight(1f).testTag("pick_hw_pdf_btn")
                    ) {
                        Icon(Icons.Rounded.Description, null, modifier = Modifier.size(18.dp))
                        Spacer(Modifier.width(6.dp))
                        Text("PDF")
                    }
                }

                if (fileProcessing) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        CircularProgressIndicator(Modifier.size(18.dp), strokeWidth = 2.dp)
                        Spacer(Modifier.width(8.dp))
                        Text("Preparing attachment...", style = MaterialTheme.typography.bodySmall)
                    }
                } else if (preparedFile != null) {
                    AttachmentPreviewChip(
                        fileName = preparedFile!!.fileName,
                        mimeType = preparedFile!!.mimeType,
                        sizeLabel = AcademyFormat.formatFileSize(preparedFile!!.sizeBytes),
                        onClick = { preparedFile = null }
                    )
                    Text("Tap attachment to remove", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                }

                OutlinedTextField(
                    value = externalLink,
                    onValueChange = { externalLink = it },
                    label = { Text("Optional Drive / External PDF Link") },
                    leadingIcon = { Icon(Icons.Rounded.AttachFile, null) },
                    singleLine = true,
                    modifier = Modifier.fillMaxWidth()
                )

                if (error != null) ErrorNoticeCard(error!!)
            }
        },
        confirmButton = {
            Button(
                onClick = {
                    when {
                        title.trim().length < 2 -> error = "Enter homework title."
                        instructions.trim().isBlank() -> error = "Enter homework instructions."
                        !AcademyFormat.isValidIsoDate(dueDate) -> error = "Due date must be YYYY-MM-DD."
                        else -> onPost(
                            title, instructions, subject, matchedBatch?.id ?: "",
                            board, grade, stream, dueDate, submissionType, preparedFile, externalLink
                        )
                    }
                },
                enabled = !busy && !fileProcessing,
                modifier = Modifier.testTag("publish_homework_btn")
            ) {
                if (busy) CircularProgressIndicator(Modifier.size(18.dp), strokeWidth = 2.dp)
                else Text("Send Homework")
            }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Cancel") } }
    )
}

@Composable
fun ReviewSubmissionsDialog(
    homework: HomeworkAssignment,
    submissions: List<HomeworkSubmission>,
    busy: Boolean,
    onDismiss: () -> Unit,
    onOpenPdf: (HomeworkSubmission) -> Unit,
    onReview: (submissionId: String, status: SubmissionStatus, feedback: String) -> Unit
) {
    val context = LocalContext.current
    val feedbackDrafts = remember { mutableStateMapOf<String, String>() }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = {
            Column {
                Text("PDF Submissions", style = MaterialTheme.typography.headlineSmall)
                Text(homework.title, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        },
        text = {
            Column(
                modifier = Modifier
                    .heightIn(max = 460.dp)
                    .verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                if (submissions.isEmpty()) {
                    Text(
                        "No student PDF submissions received yet for this homework.",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                } else {
                    submissions.forEach { sub ->
                        val draft = feedbackDrafts[sub.id] ?: sub.teacherFeedback
                        Surface(
                            shape = RoundedCornerShape(14.dp),
                            border = BorderStroke(1.dp, AcademyTheme.semantic.cardBorder),
                            color = MaterialTheme.colorScheme.surface
                        ) {
                            Column(modifier = Modifier.padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                Row(
                                    modifier = Modifier.fillMaxWidth(),
                                    horizontalArrangement = Arrangement.SpaceBetween,
                                    verticalAlignment = Alignment.CenterVertically
                                ) {
                                    Column(modifier = Modifier.weight(1f)) {
                                        Text(sub.studentName, style = MaterialTheme.typography.titleSmall)
                                        Text(
                                            "Submitted ${AcademyFormat.formatTimestamp(sub.submittedAt)}",
                                            style = MaterialTheme.typography.bodySmall,
                                            color = MaterialTheme.colorScheme.onSurfaceVariant
                                        )
                                    }
                                    val statusColor = when (sub.statusEnum) {
                                        SubmissionStatus.REVIEWED -> AcademyTheme.semantic.success
                                        SubmissionStatus.NEEDS_REVISION -> AcademyTheme.semantic.danger
                                        SubmissionStatus.SUBMITTED -> AcademyTheme.semantic.warning
                                    }
                                    val statusBg = when (sub.statusEnum) {
                                        SubmissionStatus.REVIEWED -> AcademyTheme.semantic.successContainer
                                        SubmissionStatus.NEEDS_REVISION -> AcademyTheme.semantic.dangerContainer
                                        SubmissionStatus.SUBMITTED -> AcademyTheme.semantic.warningContainer
                                    }
                                    StatusPill(sub.statusEnum.label, statusColor, statusBg)
                                }

                                if (sub.studentNote.isNotBlank()) {
                                    Text("Note: ${sub.studentNote}", style = MaterialTheme.typography.bodySmall)
                                }

                                if (sub.hasEmbeddedPdf) {
                                    AttachmentPreviewChip(
                                        fileName = sub.fileName,
                                        mimeType = sub.mimeType,
                                        sizeLabel = AcademyFormat.formatFileSize(sub.fileSizeBytes),
                                        onClick = { onOpenPdf(sub) }
                                    )
                                }
                                if (sub.externalLinkUrl.isNotBlank()) {
                                    OutlinedButton(
                                        onClick = {
                                            try {
                                                context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(sub.externalLinkUrl)))
                                            } catch (_: Exception) {
                                                Toast.makeText(context, "Unable to open link", Toast.LENGTH_SHORT).show()
                                            }
                                        },
                                        modifier = Modifier.fillMaxWidth()
                                    ) {
                                        Text("Open External PDF Link")
                                    }
                                }

                                OutlinedTextField(
                                    value = draft,
                                    onValueChange = { feedbackDrafts[sub.id] = it },
                                    label = { Text("Teacher Feedback") },
                                    singleLine = true,
                                    modifier = Modifier.fillMaxWidth()
                                )

                                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth()) {
                                    Button(
                                        onClick = { onReview(sub.id, SubmissionStatus.REVIEWED, draft) },
                                        enabled = !busy,
                                        colors = ButtonDefaults.buttonColors(containerColor = AcademyTheme.semantic.success),
                                        modifier = Modifier.weight(1f)
                                    ) { Text("Reviewed") }
                                    OutlinedButton(
                                        onClick = { onReview(sub.id, SubmissionStatus.NEEDS_REVISION, draft) },
                                        enabled = !busy,
                                        modifier = Modifier.weight(1f)
                                    ) { Text("Revise") }
                                }
                            }
                        }
                    }
                }
            }
        },
        confirmButton = { TextButton(onClick = onDismiss) { Text("Close") } }
    )
}

@Composable
fun PublishTestResultsDialog(
    students: List<StudentRecord>,
    batches: List<AcademyBatch>,
    busy: Boolean,
    onDismiss: () -> Unit,
    onPublish: (
        title: String,
        subject: String,
        batchId: String,
        board: AcademicBoard,
        grade: Int,
        stream: AcademicStream,
        maxMarks: Double,
        examDate: String,
        entries: List<Triple<StudentRecord, Double, String>>
    ) -> Unit
) {
    var testTitle by remember { mutableStateOf("") }
    var subject by remember { mutableStateOf("Mathematics") }
    var maxMarksText by remember { mutableStateOf("50") }
    var examDate by remember { mutableStateOf(AcademyFormat.todayIso()) }
    var branch by remember { mutableStateOf(AcademyBranch.GGC) }
    var board by remember { mutableStateOf(AcademicBoard.CBSE) }
    var grade by remember { mutableIntStateOf(10) }
    var stream by remember { mutableStateOf(AcademicStream.FOUNDATION) }
    var error by remember { mutableStateOf<String?>(null) }
    val marksMap = remember { mutableStateMapOf<String, String>() }
    val remarksMap = remember { mutableStateMapOf<String, String>() }

    val availableStreams = remember(grade) { AcademicStream.availableForGrade(grade) }
    if (stream !in availableStreams) stream = availableStreams.first()
    val filteredStudents = remember(students, branch, board, grade, stream) {
        students.filter {
            it.branchEnum == branch && it.boardEnum == board && it.gradeInt == grade && it.streamEnum == stream
        }.ifEmpty { students.filter { it.branchEnum == branch } }
            .ifEmpty { students }
    }
    val matchedBatch = batches.firstOrNull {
        it.branchEnum == branch && it.boardEnum == board && it.gradeInt == grade && it.streamEnum == stream
    }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Publish Test Results", style = MaterialTheme.typography.headlineSmall) },
        text = {
            Column(
                modifier = Modifier
                    .heightIn(max = 460.dp)
                    .verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                OutlinedTextField(
                    value = testTitle, onValueChange = { testTitle = it; error = null },
                    label = { Text("Test Name *") }, placeholder = { Text("e.g. Unit Test 2") },
                    singleLine = true, modifier = Modifier.fillMaxWidth()
                )
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(
                        value = subject, onValueChange = { subject = it },
                        label = { Text("Subject") }, singleLine = true, modifier = Modifier.weight(1f)
                    )
                    OutlinedTextField(
                        value = maxMarksText, onValueChange = { maxMarksText = it.filter { c -> c.isDigit() || c == '.' } },
                        label = { Text("Max") }, singleLine = true,
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                        modifier = Modifier.width(88.dp)
                    )
                }
                OutlinedTextField(
                    value = examDate, onValueChange = { examDate = it },
                    label = { Text("Exam Date (YYYY-MM-DD)") }, singleLine = true, modifier = Modifier.fillMaxWidth()
                )
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    AcademyBranch.entries.forEach { br ->
                        FilterChip(selected = branch == br, onClick = { branch = br }, label = { Text(br.shortLabel) })
                    }
                }
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    AcademicBoard.entries.forEach { b ->
                        FilterChip(selected = board == b, onClick = { board = b }, label = { Text(b.shortLabel) })
                    }
                }
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    (6..12).forEach { g ->
                        FilterChip(selected = grade == g, onClick = { grade = g }, label = { Text("${g}th") })
                    }
                }
                HorizontalDivider()
                Text("Enter Marks (Leave blank to skip)", style = MaterialTheme.typography.labelMedium)
                if (filteredStudents.isEmpty()) {
                    Text("No students enrolled yet.", style = MaterialTheme.typography.bodySmall)
                } else {
                    filteredStudents.forEach { s ->
                        Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                Text(s.fullName, style = MaterialTheme.typography.bodyMedium, modifier = Modifier.weight(1f))
                                OutlinedTextField(
                                    value = marksMap[s.id] ?: "",
                                    onValueChange = { marksMap[s.id] = it.filter { c -> c.isDigit() || c == '.' } },
                                    placeholder = { Text("0") },
                                    singleLine = true,
                                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                                    modifier = Modifier.width(80.dp)
                                )
                            }
                            OutlinedTextField(
                                value = remarksMap[s.id] ?: "",
                                onValueChange = { remarksMap[s.id] = it },
                                placeholder = { Text("Optional remark") },
                                singleLine = true,
                                modifier = Modifier.fillMaxWidth()
                            )
                        }
                    }
                }
                if (error != null) ErrorNoticeCard(error!!)
            }
        },
        confirmButton = {
            Button(
                onClick = {
                    val max = maxMarksText.toDoubleOrNull() ?: 0.0
                    val entries = filteredStudents.mapNotNull { s ->
                        val raw = marksMap[s.id]?.trim().orEmpty()
                        val score = raw.toDoubleOrNull()
                        if (raw.isNotEmpty() && score != null) {
                            Triple(s, score.coerceIn(0.0, max), remarksMap[s.id].orEmpty())
                        } else null
                    }
                    when {
                        testTitle.trim().length < 2 -> error = "Enter test name."
                        max <= 0.0 -> error = "Enter max marks > 0."
                        !AcademyFormat.isValidIsoDate(examDate) -> error = "Date must be YYYY-MM-DD."
                        entries.isEmpty() -> error = "Enter marks for at least one student."
                        else -> onPublish(testTitle, subject, matchedBatch?.id ?: "", board, grade, stream, max, examDate, entries)
                    }
                },
                enabled = !busy
            ) {
                if (busy) CircularProgressIndicator(Modifier.size(18.dp), strokeWidth = 2.dp)
                else Text("Publish")
            }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Cancel") } }
    )
}

@Composable
fun PostExamUpdateDialog(
    busy: Boolean,
    onDismiss: () -> Unit,
    onPost: (
        title: String,
        message: String,
        category: UpdateCategory,
        targetBoard: String,
        targetGrade: Int,
        targetStream: String,
        examDate: String,
        important: Boolean
    ) -> Unit
) {
    var title by remember { mutableStateOf("") }
    var message by remember { mutableStateOf("") }
    var category by remember { mutableStateOf(UpdateCategory.EXAM_SCHEDULE) }
    var targetBoard by remember { mutableStateOf("ALL") }
    var targetGrade by remember { mutableIntStateOf(0) }
    var examDate by remember { mutableStateOf(AcademyFormat.todayIso()) }
    var important by remember { mutableStateOf(true) }
    var error by remember { mutableStateOf<String?>(null) }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Broadcast Exam Update", style = MaterialTheme.typography.headlineSmall) },
        text = {
            Column(
                modifier = Modifier
                    .heightIn(max = 460.dp)
                    .verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                OutlinedTextField(
                    value = title, onValueChange = { title = it; error = null },
                    label = { Text("Headline *") }, singleLine = true,
                    modifier = Modifier.fillMaxWidth().testTag("update_title_input")
                )
                OutlinedTextField(
                    value = message, onValueChange = { message = it; error = null },
                    label = { Text("Announcement Message *") }, minLines = 3, maxLines = 5,
                    modifier = Modifier.fillMaxWidth()
                )
                Text("Category", style = MaterialTheme.typography.labelMedium)
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    listOf(
                        UpdateCategory.EXAM_SCHEDULE,
                        UpdateCategory.TIMETABLE_CHANGE,
                        UpdateCategory.RESULT_PUBLISHED,
                        UpdateCategory.GENERAL
                    ).forEach { cat ->
                        FilterChip(selected = category == cat, onClick = { category = cat }, label = { Text(cat.label) })
                    }
                }
                Text("Target Board", style = MaterialTheme.typography.labelMedium)
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    FilterChip(selected = targetBoard == "ALL", onClick = { targetBoard = "ALL" }, label = { Text("All Boards") })
                    AcademicBoard.entries.forEach { b ->
                        FilterChip(selected = targetBoard == b.name, onClick = { targetBoard = b.name }, label = { Text(b.shortLabel) })
                    }
                }
                Text("Target Class", style = MaterialTheme.typography.labelMedium)
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    FilterChip(selected = targetGrade == 0, onClick = { targetGrade = 0 }, label = { Text("All") })
                    (6..12).forEach { g ->
                        FilterChip(selected = targetGrade == g, onClick = { targetGrade = g }, label = { Text("${g}th") })
                    }
                }
                OutlinedTextField(
                    value = examDate, onValueChange = { examDate = it },
                    label = { Text("Exam Date (Optional YYYY-MM-DD)") }, singleLine = true,
                    modifier = Modifier.fillMaxWidth()
                )
                Row(verticalAlignment = Alignment.CenterVertically, modifier = Modifier.fillMaxWidth()) {
                    Text("Mark as Important Alert", style = MaterialTheme.typography.bodyMedium, modifier = Modifier.weight(1f))
                    Switch(checked = important, onCheckedChange = { important = it })
                }
                if (error != null) ErrorNoticeCard(error!!)
            }
        },
        confirmButton = {
            Button(
                onClick = {
                    when {
                        title.trim().length < 2 -> error = "Enter update headline."
                        message.trim().length < 2 -> error = "Enter announcement details."
                        else -> onPost(title, message, category, targetBoard, targetGrade, "ALL", examDate, important)
                    }
                },
                enabled = !busy
            ) {
                if (busy) CircularProgressIndicator(Modifier.size(18.dp), strokeWidth = 2.dp)
                else Text("Broadcast")
            }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Cancel") } }
    )
}

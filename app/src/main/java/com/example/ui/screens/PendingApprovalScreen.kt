package com.example.ui.screens

import androidx.compose.foundation.background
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
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.Logout
import androidx.compose.material.icons.rounded.Block
import androidx.compose.material.icons.rounded.HourglassTop
import androidx.compose.material.icons.rounded.MailOutline
import androidx.compose.material.icons.rounded.MenuBook
import androidx.compose.material.icons.rounded.Person
import androidx.compose.material.icons.rounded.Shield
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.example.data.AcademyFormat
import com.example.data.RoleStatus
import com.example.data.UserProfile
import com.example.ui.components.AcademyCard
import com.example.ui.components.AcademyHeroBanner
import com.example.ui.components.StatusPill
import com.example.ui.theme.AcademyTheme
import com.example.ui.theme.ThemeModeIconButton

@Composable
fun PendingApprovalScreen(
    profile: UserProfile,
    onSignOut: () -> Unit
) {
    val isRejected = profile.roleStatusEnum == RoleStatus.REJECTED
    val statusColor = if (isRejected) AcademyTheme.semantic.danger else AcademyTheme.semantic.warning
    val statusContainer = if (isRejected) AcademyTheme.semantic.dangerContainer else AcademyTheme.semantic.warningContainer
    val statusIcon = if (isRejected) Icons.Rounded.Block else Icons.Rounded.HourglassTop

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .windowInsetsPadding(WindowInsets.safeDrawing)
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp, vertical = 16.dp),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Column(modifier = Modifier.widthIn(max = 560.dp)) {
            AcademyHeroBanner(
                eyebrow = "Faculty Access Verification",
                title = if (isRejected) "Access Not Approved" else "Awaiting Admin Approval",
                subtitle = if (isRejected) {
                    "Your request for the Teacher Dashboard was declined."
                } else {
                    "Your account is protected until the Main Admin approves access."
                },
                trailing = {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        ThemeModeIconButton(tint = Color.White)
                        IconButton(onClick = onSignOut) {
                            Icon(
                                imageVector = Icons.AutoMirrored.Rounded.Logout,
                                contentDescription = "Sign out",
                                tint = Color.White
                            )
                        }
                    }
                }
            )

            Spacer(Modifier.height(20.dp))

            AcademyCard(modifier = Modifier.fillMaxWidth()) {
                Column(
                    modifier = Modifier.padding(20.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(14.dp)
                ) {
                    Box(
                        modifier = Modifier
                            .size(64.dp)
                            .clip(CircleShape)
                            .background(statusContainer),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = statusIcon,
                            contentDescription = if (isRejected) "Access declined" else "Pending approval",
                            tint = statusColor,
                            modifier = Modifier.size(32.dp)
                        )
                    }

                    StatusPill(
                        text = if (isRejected) "DECLINED" else "PENDING APPROVAL",
                        color = statusColor,
                        containerColor = statusContainer
                    )

                    Text(
                        text = if (isRejected) {
                            "Teacher Dashboard Access Declined"
                        } else {
                            "Waiting for Main Admin Permission"
                        },
                        style = MaterialTheme.typography.titleLarge,
                        color = MaterialTheme.colorScheme.onSurface
                    )

                    Text(
                        text = if (isRejected) {
                            "The academy administrator has not granted faculty dashboard access to this Google account. Contact the Main Admin if you believe this is a mistake."
                        } else {
                            "To keep student records, fees, and attendance private, only the Main Admin can unlock the Teacher Dashboard. This screen will open automatically the moment your request is approved."
                        },
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )

                    Surface(
                        shape = RoundedCornerShape(14.dp),
                        color = AcademyTheme.semantic.goldContainer.copy(alpha = 0.7f),
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        Row(
                            modifier = Modifier.padding(14.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Icon(
                                imageVector = Icons.Rounded.Shield,
                                contentDescription = null,
                                tint = AcademyTheme.semantic.goldAccent,
                                modifier = Modifier.size(20.dp)
                            )
                            Spacer(Modifier.width(10.dp))
                            Column {
                                Text(
                                    text = "Main Admin Approver",
                                    style = MaterialTheme.typography.labelMedium,
                                    color = AcademyTheme.semantic.goldAccent
                                )
                                Text(
                                    text = AcademyFormat.MAIN_ADMIN_EMAIL,
                                    style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.SemiBold),
                                    color = MaterialTheme.colorScheme.onSurface
                                )
                            }
                        }
                    }

                    HorizontalDivider(color = AcademyTheme.semantic.cardBorder)

                    Column(
                        modifier = Modifier.fillMaxWidth(),
                        verticalArrangement = Arrangement.spacedBy(10.dp)
                    ) {
                        RequestDetailRow(
                            icon = Icons.Rounded.Person,
                            label = "Applicant Name",
                            value = profile.displayName.ifBlank { "Faculty Applicant" }
                        )
                        if (profile.email.isNotBlank()) {
                            val isUsernameLogin = profile.email.endsWith(
                                "@${AcademyFormat.USERNAME_EMAIL_DOMAIN}",
                                ignoreCase = true
                            )
                            RequestDetailRow(
                                icon = Icons.Rounded.MailOutline,
                                label = if (isUsernameLogin) "Username" else "Google Account",
                                value = AcademyFormat.formatAccountLabel(profile.email)
                            )
                        }
                        if (profile.subjects.isNotBlank()) {
                            RequestDetailRow(
                                icon = Icons.Rounded.MenuBook,
                                label = "Subjects Requested",
                                value = profile.subjects
                            )
                        }
                    }

                    Spacer(Modifier.height(4.dp))

                    OutlinedButton(
                        onClick = onSignOut,
                        shape = RoundedCornerShape(14.dp),
                        colors = ButtonDefaults.outlinedButtonColors(contentColor = MaterialTheme.colorScheme.primary),
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(50.dp)
                            .testTag("pending_sign_out_button")
                    ) {
                        Icon(
                            imageVector = Icons.AutoMirrored.Rounded.Logout,
                            contentDescription = null,
                            modifier = Modifier.size(18.dp)
                        )
                        Spacer(Modifier.width(8.dp))
                        Text("Sign Out", fontWeight = FontWeight.SemiBold)
                    }
                }
            }
        }
    }
}

@Composable
private fun RequestDetailRow(
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    label: String,
    value: String
) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Icon(
            imageVector = icon,
            contentDescription = null,
            tint = MaterialTheme.colorScheme.onSurfaceVariant,
            modifier = Modifier.size(18.dp)
        )
        Spacer(Modifier.width(10.dp))
        Column {
            Text(
                text = label,
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
            Text(
                text = value,
                style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.Medium),
                color = MaterialTheme.colorScheme.onSurface
            )
        }
    }
}

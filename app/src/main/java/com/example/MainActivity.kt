package com.example

import android.content.Context
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Button
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.credentials.CredentialManager
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewmodel.initializer
import androidx.lifecycle.viewmodel.viewModelFactory
import com.example.auth.signOut
import com.example.data.AcademyFormat
import com.example.data.AcademyRepository
import com.example.data.RoleStatus
import com.example.data.UiState
import com.example.data.UserRole
import com.example.ui.components.ErrorNoticeCard
import com.example.ui.components.LoadingCenter
import com.example.ui.screens.AuthScreen
import com.example.ui.screens.OnboardingScreen
import com.example.ui.screens.PendingApprovalScreen
import com.example.ui.screens.StudentPortal
import com.example.ui.screens.TeacherPortal
import com.example.ui.theme.AnadkatAcademyTheme
import com.example.util.ExamNotificationHelper
import com.example.viewmodel.ProfileViewModel
import com.example.viewmodel.StudentViewModel
import com.example.viewmodel.TeacherViewModel
import com.google.firebase.Firebase
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.auth.GoogleAuthProvider
import com.google.firebase.auth.auth

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        ExamNotificationHelper.ensureChannel(this)
        val prefs = getSharedPreferences("academy_theme_prefs", Context.MODE_PRIVATE)
        setContent {
            val systemDark = isSystemInDarkTheme()
            var darkModeOverride by remember {
                mutableStateOf(
                    if (prefs.contains("dark_mode")) prefs.getBoolean("dark_mode", systemDark) else null
                )
            }
            val effectiveDark = darkModeOverride ?: systemDark
            AnadkatAcademyTheme(
                darkTheme = effectiveDark,
                onSetDark = { dark ->
                    darkModeOverride = dark
                    prefs.edit().putBoolean("dark_mode", dark).apply()
                }
            ) {
                Surface(modifier = Modifier.fillMaxSize()) {
                    AcademyAppRoot()
                }
            }
        }
    }
}

@Composable
private fun AcademyAppRoot() {
    var currentUser by remember { mutableStateOf(Firebase.auth.currentUser) }
    DisposableEffect(Unit) {
        val listener = FirebaseAuth.AuthStateListener { auth -> currentUser = auth.currentUser }
        Firebase.auth.addAuthStateListener(listener)
        onDispose { Firebase.auth.removeAuthStateListener(listener) }
    }

    val user = currentUser
    if (user == null) {
        AuthScreen(onAuthSuccess = { currentUser = Firebase.auth.currentUser })
    } else {
        key(user.uid) {
            val isGoogleSignedIn = user.providerData.any { it.providerId == GoogleAuthProvider.PROVIDER_ID }
            AuthenticatedAcademyShell(
                uid = user.uid,
                email = user.email.orEmpty(),
                emailVerified = user.isEmailVerified,
                isGoogleSignedIn = isGoogleSignedIn,
                defaultDisplayName = if (user.email.orEmpty().endsWith("@${AcademyFormat.USERNAME_EMAIL_DOMAIN}", ignoreCase = true)) {
                    ""
                } else {
                    user.displayName.orEmpty()
                }
            )
        }
    }
}

@Composable
private fun AuthenticatedAcademyShell(
    uid: String,
    email: String,
    emailVerified: Boolean,
    isGoogleSignedIn: Boolean,
    defaultDisplayName: String
) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    val credentialManager = remember(context) { CredentialManager.create(context) }
    val repository = remember(context) { AcademyRepository(context.applicationContext) }
    val isMainAdmin = email.equals(AcademyFormat.MAIN_ADMIN_EMAIL, ignoreCase = true) && emailVerified && isGoogleSignedIn

    val profileViewModel: ProfileViewModel = viewModel(
        key = "profile_$uid",
        factory = viewModelFactory {
            initializer { ProfileViewModel(uid, repository) }
        }
    )

    val profileState by profileViewModel.profileState.collectAsStateWithLifecycle()
    val batchesState by profileViewModel.batchesState.collectAsStateWithLifecycle()
    val profileBusy by profileViewModel.busy.collectAsStateWithLifecycle()
    val profileFeedback by profileViewModel.feedback.collectAsStateWithLifecycle()

    val performSignOut: () -> Unit = {
        signOut(credentialManager = credentialManager, scope = scope)
    }

    when (val state = profileState) {
        is UiState.Loading -> LoadingCenter(modifier = Modifier.fillMaxSize())
        is UiState.Error -> {
            Column(
                modifier = Modifier.fillMaxSize().padding(24.dp),
                verticalArrangement = Arrangement.Center,
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                ErrorNoticeCard(message = state.message)
                Spacer(Modifier.height(16.dp))
                Button(onClick = performSignOut) {
                    Text("Sign Out")
                }
            }
        }
        is UiState.Success -> {
            val profile = state.data
            if (profile == null || !profile.profileComplete) {
                OnboardingScreen(
                    defaultDisplayName = defaultDisplayName,
                    isMainAdmin = isMainAdmin,
                    batches = (batchesState as? UiState.Success)?.data.orEmpty(),
                    busy = profileBusy,
                    errorMessage = profileFeedback,
                    onSaveTeacher = { name, phone, subjects, branch ->
                        profileViewModel.saveTeacher(name, phone, subjects, branch, isUpdate = profile != null)
                    },
                    onSaveStudent = { name, sPhone, pPhone, pName, addr, board, grade, stream, branch, roll, batchId ->
                        profileViewModel.saveStudent(
                            name, sPhone, pPhone, pName, addr, board, grade, stream, branch, roll, batchId,
                            isUpdate = profile != null
                        )
                    },
                    onSignOut = performSignOut
                )
            } else if (profile.roleEnum == UserRole.TEACHER) {
                if (!isMainAdmin && profile.roleStatusEnum != RoleStatus.APPROVED) {
                    PendingApprovalScreen(
                        profile = profile,
                        onSignOut = performSignOut
                    )
                } else {
                    val teacherViewModel: TeacherViewModel = viewModel(
                        key = "teacher_${uid}_$isMainAdmin",
                        factory = viewModelFactory {
                            initializer { TeacherViewModel(repository, isMainAdmin = isMainAdmin) }
                        }
                    )
                    TeacherPortal(
                        profile = profile,
                        isMainAdmin = isMainAdmin,
                        viewModel = teacherViewModel,
                        onSignOut = performSignOut
                    )
                }
            } else {
                val studentViewModel: StudentViewModel = viewModel(
                    key = "student_$uid",
                    factory = viewModelFactory {
                        initializer { StudentViewModel(uid, repository) }
                    }
                )
                StudentPortal(
                    profile = profile,
                    profileViewModel = profileViewModel,
                    viewModel = studentViewModel,
                    onSignOut = performSignOut
                )
            }
        }
    }
}

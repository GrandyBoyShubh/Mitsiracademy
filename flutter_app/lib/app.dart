import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'auth/auth_service.dart';
import 'data/academy_repository.dart';
import 'models/academy_models.dart';
import 'providers/academy_providers.dart';
import 'screens/auth_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/pending_approval_screen.dart';
import 'screens/student_portal.dart';
import 'screens/teacher_portal.dart';
import 'theme/academy_theme.dart';
import 'widgets/academy_components.dart';

class AnadkatAcademyApp extends StatelessWidget {
  const AnadkatAcademyApp({
    super.key,
    required this.firebaseReady,
    required this.themeController,
  });

  final bool firebaseReady;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ThemeController>.value(
      value: themeController,
      child: Consumer<ThemeController>(
        builder: (context, theme, _) {
          return MaterialApp(
            title: 'Anadkat Academy',
            debugShowCheckedModeBanner: false,
            theme: buildAcademyLightTheme(),
            darkTheme: buildAcademyDarkTheme(),
            themeMode: theme.themeMode,
            home: firebaseReady
                ? const _AcademyAuthRoot()
                : AuthScreen(
                    authService: null,
                    enableAutoSignIn: false,
                    onAuthSuccess: () {},
                  ),
          );
        },
      ),
    );
  }
}

class _AcademyAuthRoot extends StatefulWidget {
  const _AcademyAuthRoot();

  @override
  State<_AcademyAuthRoot> createState() => _AcademyAuthRootState();
}

class _AcademyAuthRootState extends State<_AcademyAuthRoot> {
  late final AuthService _authService;

  @override
  void initState() {
    super.initState();
    _authService = AuthService();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      initialData: _authService.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (user == null) {
          return AuthScreen(
            authService: _authService,
            onAuthSuccess: () => setState(() {}),
          );
        }
        return _AuthenticatedShell(
          key: ValueKey(user.uid),
          user: user,
          authService: _authService,
        );
      },
    );
  }
}

class _AuthenticatedShell extends StatefulWidget {
  const _AuthenticatedShell({
    super.key,
    required this.user,
    required this.authService,
  });

  final User user;
  final AuthService authService;

  @override
  State<_AuthenticatedShell> createState() => _AuthenticatedShellState();
}

class _AuthenticatedShellState extends State<_AuthenticatedShell> {
  late final AcademyRepository _repository;
  late final ProfileController _profileController;
  TeacherController? _teacherController;
  StudentController? _studentController;

  @override
  void initState() {
    super.initState();
    _repository = AcademyRepository();
    _profileController = ProfileController(
      uid: widget.user.uid,
      repository: _repository,
    );
  }

  @override
  void dispose() {
    _teacherController?.dispose();
    _studentController?.dispose();
    _profileController.dispose();
    super.dispose();
  }

  bool get _isGoogleSignedIn =>
      widget.user.providerData.any((p) => p.providerId == 'google.com');

  bool get _isMainAdmin {
    final email = widget.user.email ?? '';
    return email.toLowerCase() == AcademyFormat.mainAdminEmail.toLowerCase() &&
        widget.user.emailVerified &&
        _isGoogleSignedIn;
  }

  String get _defaultDisplayName {
    final email = widget.user.email ?? '';
    if (email
        .toLowerCase()
        .endsWith('@${AcademyFormat.usernameEmailDomain}')) {
      return '';
    }
    return widget.user.displayName ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _profileController,
      builder: (context, _) {
        final state = _profileController.profileState;
        if (state is AsyncLoading<UserProfile?>) {
          return const Scaffold(body: LoadingCenter());
        }
        if (state is AsyncError<UserProfile?>) {
          return Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ErrorNoticeCard(message: state.message),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: widget.authService.signOut,
                    child: const Text('Sign Out'),
                  ),
                ],
              ),
            ),
          );
        }

        final profile = (state as AsyncData<UserProfile?>).data;
        if (profile == null || !profile.profileComplete) {
          final batches =
              _profileController.batchesState.valueOrNull ?? const [];
          return OnboardingScreen(
            defaultDisplayName: _defaultDisplayName,
            isMainAdmin: _isMainAdmin,
            batches: batches,
            busy: _profileController.busy,
            errorMessage: _profileController.feedback,
            onSaveTeacher: (name, phone, subjects, branch) {
              _profileController.saveTeacher(
                fullName: name,
                phone: phone,
                subjects: subjects,
                branch: branch,
                isUpdate: profile != null,
              );
            },
            onSaveStudent: ({
              required String fullName,
              required String studentPhone,
              required String parentPhone,
              required String parentName,
              required String address,
              required AcademicBoard board,
              required int grade,
              required AcademicStream stream,
              required AcademyBranch branch,
              required String rollNumber,
              required String batchId,
            }) {
              _profileController.saveStudent(
                fullName: fullName,
                studentPhone: studentPhone,
                parentPhone: parentPhone,
                parentName: parentName,
                address: address,
                board: board,
                grade: grade,
                stream: stream,
                branch: branch,
                rollNumber: rollNumber,
                batchId: batchId,
                isUpdate: profile != null,
              );
            },
            onSignOut: widget.authService.signOut,
          );
        }

        if (profile.roleEnum == UserRole.teacher) {
          if (!_isMainAdmin && profile.roleStatusEnum != RoleStatus.approved) {
            return PendingApprovalScreen(
              profile: profile,
              onSignOut: widget.authService.signOut,
            );
          }
          _teacherController ??= TeacherController(
            repository: _repository,
            isMainAdmin: _isMainAdmin,
          );
          return TeacherPortal(
            profile: profile,
            isMainAdmin: _isMainAdmin,
            controller: _teacherController!,
            onSignOut: widget.authService.signOut,
          );
        }

        _studentController ??= StudentController(
          uid: widget.user.uid,
          repository: _repository,
        );
        return StudentPortal(
          profile: profile,
          profileController: _profileController,
          controller: _studentController!,
          onSignOut: widget.authService.signOut,
        );
      },
    );
  }
}

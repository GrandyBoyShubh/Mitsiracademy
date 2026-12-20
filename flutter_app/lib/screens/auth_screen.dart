import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../auth/auth_service.dart';
import '../theme/academy_colors.dart';
import '../theme/academy_theme.dart';
import '../widgets/academy_components.dart';
import 'about_academy_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.authService,
    required this.onAuthSuccess,
    this.enableAutoSignIn = true,
  });

  final AuthService? authService;
  final VoidCallback onAuthSuccess;
  final bool enableAutoSignIn;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isRegisterMode = false;
  bool _passwordVisible = false;
  bool _isSubmitting = false;
  bool _isGoogleLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.enableAutoSignIn && widget.authService != null) {
      widget.authService!.attemptAutoSignIn().then((signedIn) {
        if (signedIn && mounted) {
          widget.onAuthSuccess();
        }
      });
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submitCredentials() async {
    FocusScope.of(context).unfocus();
    final service = widget.authService;
    if (service == null) {
      setState(() {
        _errorMessage =
            'Firebase is not configured yet. Add GoogleService-Info.plist / google-services.json and run flutterfire configure.';
      });
      return;
    }

    setState(() {
      _errorMessage = null;
      _isSubmitting = true;
    });

    final result = _isRegisterMode
        ? await service.registerWithUsernamePassword(
            username: _usernameController.text,
            password: _passwordController.text,
            confirmPassword: _confirmController.text,
          )
        : await service.signInWithUsernamePassword(
            username: _usernameController.text,
            password: _passwordController.text,
          );

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (result.isSuccess) {
      widget.onAuthSuccess();
    } else if (!result.cancelled) {
      setState(() => _errorMessage = result.errorMessage);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    FocusScope.of(context).unfocus();
    final service = widget.authService;
    if (service == null) {
      setState(() {
        _errorMessage =
            'Firebase is not configured yet. Add GoogleService-Info.plist / google-services.json and run flutterfire configure.';
      });
      return;
    }

    setState(() {
      _errorMessage = null;
      _isGoogleLoading = true;
    });

    final result = await service.signInWithGoogle();
    if (!mounted) return;
    setState(() => _isGoogleLoading = false);
    if (result.isSuccess) {
      widget.onAuthSuccess();
    } else if (!result.cancelled) {
      setState(() => _errorMessage = result.errorMessage);
    }
  }

  InputDecoration _darkFieldDecoration({
    required String label,
    String? hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.30)),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.72)),
      floatingLabelStyle: const TextStyle(color: AcademyColors.amberBright),
      hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.40)),
      prefixIcon: Icon(prefixIcon, color: AcademyColors.amberBright),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AcademyColors.navyDeep.withValues(alpha: 0.32),
      enabledBorder: border,
      border: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AcademyColors.amberBright,
          width: 1.6,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AcademyColors.navyDeep,
              AcademyColors.navy,
              Color(0xFF05181C),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    // Campus Hero Banner
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: SizedBox(
                        height: 176,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/images/img_auth_hero.jpg',
                              fit: BoxFit.cover,
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    AcademyColors.navyDeep
                                        .withValues(alpha: 0.88),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AcademyColors.navyDeep
                                      .withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const ThemeModeIconButton(
                                  color: AcademyColors.amberBright,
                                ),
                              ),
                            ),
                            Positioned(
                              left: 16,
                              bottom: 16,
                              right: 16,
                              child: Row(
                                children: [
                                  Container(
                                    width: 54,
                                    height: 54,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.25),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                    padding: const EdgeInsets.all(3),
                                    child: Image.asset(
                                      'assets/images/ic_academy_mark.png',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'AHMEDABAD • EST. 2010',
                                          style: context.text.labelSmall
                                              ?.copyWith(
                                            color: AcademyColors.amberBright,
                                            letterSpacing: 1.0,
                                          ),
                                        ),
                                        Text(
                                          'Classes 6–12 • All Boards',
                                          style: context.text.titleSmall
                                              ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Text(
                      "MIT SIR'S",
                      style: context.text.labelMedium?.copyWith(
                        color: AcademyColors.amberBright,
                        letterSpacing: 3.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Anadkat Academy',
                      style: context.text.displayLarge?.copyWith(
                        color: Colors.white,
                        fontSize: 32,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Sign in with a username & password or continue with Google.',
                      style: context.text.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.78),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),

                    // Username & Password Auth Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Column(
                        children: [
                          // Sign In / Create Account toggle
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color:
                                  AcademyColors.navyDeep.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _AuthModeTab(
                                    key: const Key('auth_mode_sign_in'),
                                    label: 'Sign In',
                                    selected: !_isRegisterMode,
                                    onTap: () => setState(() {
                                      _isRegisterMode = false;
                                      _errorMessage = null;
                                    }),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: _AuthModeTab(
                                    key: const Key('auth_mode_register'),
                                    label: 'Create Account',
                                    selected: _isRegisterMode,
                                    onTap: () => setState(() {
                                      _isRegisterMode = true;
                                      _errorMessage = null;
                                    }),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          TextField(
                            key: const Key('username_input'),
                            controller: _usernameController,
                            style: const TextStyle(color: Colors.white),
                            cursorColor: AcademyColors.amberBright,
                            autocorrect: false,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[a-zA-Z0-9._-]'),
                              ),
                              LengthLimitingTextInputFormatter(24),
                            ],
                            onChanged: (_) {
                              if (_errorMessage != null) {
                                setState(() => _errorMessage = null);
                              }
                            },
                            decoration: _darkFieldDecoration(
                              label: 'Username',
                              hint: 'e.g. aarav.patel',
                              prefixIcon: Icons.alternate_email_rounded,
                            ),
                          ),
                          const SizedBox(height: 12),

                          TextField(
                            key: const Key('password_input'),
                            controller: _passwordController,
                            style: const TextStyle(color: Colors.white),
                            cursorColor: AcademyColors.amberBright,
                            obscureText: !_passwordVisible,
                            textInputAction: _isRegisterMode
                                ? TextInputAction.next
                                : TextInputAction.done,
                            onSubmitted: (_) {
                              if (!_isRegisterMode && !_isSubmitting) {
                                _submitCredentials();
                              }
                            },
                            onChanged: (_) {
                              if (_errorMessage != null) {
                                setState(() => _errorMessage = null);
                              }
                            },
                            decoration: _darkFieldDecoration(
                              label: 'Password',
                              hint: 'Min 6 characters',
                              prefixIcon: Icons.lock_rounded,
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                  () => _passwordVisible = !_passwordVisible,
                                ),
                                icon: Icon(
                                  _passwordVisible
                                      ? Icons.visibility_off_rounded
                                      : Icons.visibility_rounded,
                                  color: Colors.white.withValues(alpha: 0.72),
                                ),
                              ),
                            ),
                          ),

                          if (_isRegisterMode) ...[
                            const SizedBox(height: 12),
                            TextField(
                              key: const Key('confirm_password_input'),
                              controller: _confirmController,
                              style: const TextStyle(color: Colors.white),
                              cursorColor: AcademyColors.amberBright,
                              obscureText: !_passwordVisible,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) {
                                if (!_isSubmitting) _submitCredentials();
                              },
                              onChanged: (_) {
                                if (_errorMessage != null) {
                                  setState(() => _errorMessage = null);
                                }
                              },
                              decoration: _darkFieldDecoration(
                                label: 'Confirm Password',
                                prefixIcon: Icons.lock_rounded,
                              ),
                            ),
                          ],

                          if (_errorMessage != null) ...[
                            const SizedBox(height: 12),
                            ErrorNoticeCard(message: _errorMessage!),
                          ],

                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: FilledButton(
                              key: const Key('username_auth_submit_button'),
                              onPressed:
                                  _isSubmitting ? null : _submitCredentials,
                              style: FilledButton.styleFrom(
                                backgroundColor: AcademyColors.amberBright,
                                foregroundColor: AcademyColors.navyDeep,
                                disabledBackgroundColor: AcademyColors
                                    .amberBright
                                    .withValues(alpha: 0.6),
                              ),
                              child: _isSubmitting
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: AcademyColors.navyDeep,
                                      ),
                                    )
                                  : Text(
                                      _isRegisterMode
                                          ? 'Create Account'
                                          : 'Sign In',
                                    ),
                            ),
                          ),

                          if (_isRegisterMode) ...[
                            const SizedBox(height: 10),
                            Text(
                              'No email required. Pick a unique username and fill in your full student profile after signing up.',
                              style: context.text.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.66),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'OR',
                            style: context.text.labelSmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.60),
                              letterSpacing: 1.4,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Google Sign-In Button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        key: const Key('google_sign_in_button'),
                        onPressed:
                            _isGoogleLoading ? null : _handleGoogleSignIn,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AcademyColors.navy,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(
                              color: AcademyColors.scholarBorder,
                            ),
                          ),
                        ),
                        child: _isGoogleLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AcademyColors.navy,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  GoogleGLogo(size: 20),
                                  SizedBox(width: 12),
                                  Text(
                                    'Continue with Google',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.verified_user_rounded,
                          size: 16,
                          color:
                              AcademyColors.amberBright.withValues(alpha: 0.85),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Role-gated portals • Main Admin via Google Sign-In',
                            style: context.text.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.65),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),
                    TextButton.icon(
                      key: const Key('auth_about_academy_button'),
                      onPressed: () => showAboutAcademyScreen(context),
                      icon: const Icon(
                        Icons.info_rounded,
                        size: 18,
                        color: AcademyColors.amberBright,
                      ),
                      label: Text(
                        "About MIT Sir's Anadkat Academy",
                        style: context.text.labelLarge?.copyWith(
                          color: AcademyColors.amberBright,
                        ),
                      ),
                    ),

                    Text(
                      'City Square Mall, Godrej Garden City, Jagatpur, Ahmedabad',
                      style: context.text.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthModeTab extends StatelessWidget {
  const _AuthModeTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AcademyColors.amberBright : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Center(
            child: Text(
              label,
              style: context.text.labelLarge?.copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? AcademyColors.navyDeep
                    : Colors.white.withValues(alpha: 0.72),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../models/academy_models.dart';
import '../theme/academy_colors.dart';
import '../theme/academy_theme.dart';
import '../widgets/academy_components.dart';

class PendingApprovalScreen extends StatelessWidget {
  const PendingApprovalScreen({
    super.key,
    required this.profile,
    required this.onSignOut,
  });

  final UserProfile profile;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final isRejected = profile.roleStatusEnum == RoleStatus.rejected;
    final statusColor =
        isRejected ? context.semantic.danger : context.semantic.warning;
    final statusContainer = isRejected
        ? context.semantic.dangerContainer
        : context.semantic.warningContainer;
    final statusIcon =
        isRejected ? Icons.block_rounded : Icons.hourglass_top_rounded;
    final isUsernameLogin = profile.email
        .toLowerCase()
        .endsWith('@${AcademyFormat.usernameEmailDomain}');

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  AcademyHeroBanner(
                    eyebrow: 'Faculty Access Verification',
                    title: isRejected
                        ? 'Access Not Approved'
                        : 'Awaiting Admin Approval',
                    subtitle: isRejected
                        ? 'Your request for the Teacher Dashboard was declined.'
                        : 'Your account is protected until the Main Admin approves access.',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const ThemeModeIconButton(color: Colors.white),
                        IconButton(
                          tooltip: 'Sign out',
                          onPressed: onSignOut,
                          icon: const Icon(
                            Icons.logout_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  AcademyCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: statusContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            statusIcon,
                            size: 32,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(height: 14),
                        StatusPill(
                          text: isRejected ? 'DECLINED' : 'PENDING APPROVAL',
                          color: statusColor,
                          containerColor: statusContainer,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          isRejected
                              ? 'Teacher Dashboard Access Declined'
                              : 'Waiting for Main Admin Permission',
                          style: context.text.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          isRejected
                              ? 'The academy administrator has not granted faculty dashboard access to this account. Contact the Main Admin if you believe this is a mistake.'
                              : 'To keep student records, fees, and attendance private, only the Main Admin can unlock the Teacher Dashboard. This screen will open automatically the moment your request is approved.',
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: context.semantic.goldContainer
                                .withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.shield_rounded,
                                size: 20,
                                color: context.semantic.goldAccent,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Main Admin Approver',
                                      style: context.text.labelMedium?.copyWith(
                                        color: context.semantic.goldAccent,
                                      ),
                                    ),
                                    Text(
                                      AcademyFormat.mainAdminEmail,
                                      style: context.text.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Divider(),
                        const SizedBox(height: 14),
                        _DetailRow(
                          icon: Icons.person_rounded,
                          label: 'Applicant Name',
                          value: profile.displayName.isNotEmpty
                              ? profile.displayName
                              : 'Faculty Applicant',
                        ),
                        if (profile.email.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _DetailRow(
                            icon: Icons.mail_outline_rounded,
                            label:
                                isUsernameLogin ? 'Username' : 'Google Account',
                            value:
                                AcademyFormat.formatAccountLabel(profile.email),
                          ),
                        ],
                        if (profile.subjects.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _DetailRow(
                            icon: Icons.menu_book_rounded,
                            label: 'Subjects Requested',
                            value: profile.subjects,
                          ),
                        ],
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            key: const Key('pending_sign_out_button'),
                            onPressed: onSignOut,
                            icon: const Icon(Icons.logout_rounded, size: 18),
                            label: const Text('Sign Out'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: context.colors.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: context.text.labelSmall),
              Text(
                value,
                style: context.text.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

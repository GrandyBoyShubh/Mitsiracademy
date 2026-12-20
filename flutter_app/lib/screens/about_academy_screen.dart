import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/academy_models.dart';
import '../theme/academy_colors.dart';
import '../theme/academy_theme.dart';
import '../widgets/academy_components.dart';

Future<void> showAboutAcademyScreen(BuildContext context) {
  return Navigator.of(context).push(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => const AboutAcademyScreen(),
    ),
  );
}

class AboutAcademyScreen extends StatelessWidget {
  const AboutAcademyScreen({super.key});

  Future<void> _openExternal(
    BuildContext context,
    String urlString,
    String fallbackMsg,
  ) async {
    try {
      final uri = Uri.parse(urlString);
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(fallbackMsg)));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(fallbackMsg)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        title: Text('About the Academy', style: context.text.titleLarge),
        actions: const [ThemeModeIconButton()],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hero Identity Card
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [AcademyColors.navyDeep, AcademyColors.navy],
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Opacity(
                              opacity: 0.55,
                              child: Image.asset(
                                'assets/images/img_header_crest.jpg',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(22),
                            child: SizedBox(
                              width: double.infinity,
                              child: Column(
                                children: [
                                  Container(
                                    width: 84,
                                    height: 84,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.25),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    padding: const EdgeInsets.all(6),
                                    child: Image.asset(
                                      'assets/images/ic_academy_mark.png',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'EST. 2010 • AHMEDABAD',
                                    style: context.text.labelSmall?.copyWith(
                                      color: AcademyColors.amberBright,
                                      letterSpacing: 1.6,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "MIT Sir's Anadkat Academy",
                                    style: context.text.headlineLarge
                                        ?.copyWith(color: Colors.white),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Founded & Led by Mit Anadkat (Mit Sir)',
                                    style: context.text.bodyMedium?.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.85),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    alignment: WrapAlignment.center,
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      const StatusPill(
                                        text: 'CLASSES 6–12',
                                        color: AcademyColors.navyDeep,
                                        containerColor:
                                            AcademyColors.amberBright,
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.16),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.star_rounded,
                                              size: 14,
                                              color: AcademyColors.amberBright,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '4.5+ Parent Rated',
                                              style: context.text.labelSmall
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
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Story & Mission
                  AcademyCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionHeading(
                          icon: Icons.school_rounded,
                          title: 'Our Story & Mission',
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Established in 2010 in Ahmedabad, MIT Sir's Anadkat Academy is a dedicated coaching institute with 3 branches serving Godrej Garden City (GGC), Gota, and New Ranip.",
                          style: context.text.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'We focus on deep conceptual clarity, disciplined study habits, regular assessments, and personal mentorship from Mit Sir and faculty—helping students build lasting confidence for both school exams and board success.',
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Boards & Streams
                  AcademyCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionHeading(
                          icon: Icons.menu_book_rounded,
                          title: 'Boards, Classes & Streams',
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Education Boards',
                          style: context.text.labelLarge?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: const [
                            'CBSE',
                            'ICSE / ISC',
                            'IGCSE',
                            'IB',
                            'GSEB',
                          ]
                              .map(
                                (b) => StatusPill(
                                  text: b,
                                  color: context.colors.primary,
                                  containerColor:
                                      context.colors.primaryContainer,
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Streams & Programs',
                          style: context.text.labelLarge?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: const [
                            'Foundation (6th–10th)',
                            'Science (11th–12th)',
                            'Commerce (11th–12th)',
                            'Humanities (11th–12th)',
                            'Board Exam Prep',
                          ]
                              .map(
                                (p) => StatusPill(
                                  text: p,
                                  color: context.semantic.goldAccent,
                                  containerColor:
                                      context.semantic.goldContainer,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Highlights
                  AcademyCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        _SectionHeading(
                          icon: Icons.auto_graph_rounded,
                          title: 'Why Students & Parents Trust Us',
                        ),
                        SizedBox(height: 10),
                        _HighlightRow(
                          'Conceptual teaching focused on strong fundamentals rather than rote memorization.',
                        ),
                        SizedBox(height: 8),
                        _HighlightRow(
                          'Structured study materials, worksheets, and digital homework PDF reviews.',
                        ),
                        SizedBox(height: 8),
                        _HighlightRow(
                          'Regular test series with individual marks tracking and exam alerts.',
                        ),
                        SizedBox(height: 8),
                        _HighlightRow(
                          'Small-batch attention and approachable, personalized mentorship by Mit Sir.',
                        ),
                        SizedBox(height: 8),
                        _HighlightRow(
                          'Transparent parent connection with live attendance and fee receipts.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 3 Ahmedabad Branches
                  AcademyCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionHeading(
                          icon: Icons.location_on_rounded,
                          title: 'Our 3 Ahmedabad Branches',
                        ),
                        const SizedBox(height: 12),
                        for (var i = 0;
                            i < AcademyBranch.values.length;
                            i++) ...[
                          if (i > 0) ...[
                            const SizedBox(height: 14),
                            const Divider(),
                            const SizedBox(height: 14),
                          ],
                          _BranchBlock(
                            branch: AcademyBranch.values[i],
                            onCall: () => _openExternal(
                              context,
                              AcademyBranch.values[i].telUri,
                              'Unable to open phone dialer',
                            ),
                            onMaps: () => _openExternal(
                              context,
                              AcademyBranch.values[i].mapsUrl,
                              'Unable to open Maps',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Official Links
                  AcademyCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionHeading(
                          icon: Icons.link_rounded,
                          title: 'Official Links',
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _openExternal(
                                  context,
                                  AcademyFormat.linktreeUrl,
                                  'Unable to open link',
                                ),
                                icon: const Icon(Icons.link_rounded, size: 18),
                                label: const Text('Social Hub'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _openExternal(
                                  context,
                                  AcademyFormat.youtubeUrl,
                                  'Unable to open YouTube',
                                ),
                                icon: const Icon(
                                  Icons.play_circle_outline_rounded,
                                  size: 18,
                                ),
                                label: const Text('YouTube'),
                              ),
                            ),
                          ],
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

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: context.semantic.goldContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: context.semantic.goldAccent),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(title, style: context.text.titleMedium)),
      ],
    );
  }
}

class _HighlightRow extends StatelessWidget {
  const _HighlightRow(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(
            Icons.check_circle_rounded,
            size: 18,
            color: context.semantic.success,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: context.text.bodySmall)),
      ],
    );
  }
}

class _BranchBlock extends StatelessWidget {
  const _BranchBlock({
    required this.branch,
    required this.onCall,
    required this.onMaps,
  });

  final AcademyBranch branch;
  final VoidCallback onCall;
  final VoidCallback onMaps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                branch.label,
                style: context.text.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            StatusPill(
              text: branch.badgeLabel,
              color: context.colors.primary,
              containerColor: context.colors.primaryContainer,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                Icons.groups_rounded,
                size: 16,
                color: context.semantic.goldAccent,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(branch.address, style: context.text.bodySmall)),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                Icons.schedule_rounded,
                size: 16,
                color: context.semantic.goldAccent,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(branch.timings, style: context.text.bodySmall)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: onCall,
                icon: const Icon(Icons.call_rounded, size: 16),
                label: const Text('Call'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onMaps,
                icon: const Icon(Icons.location_on_rounded, size: 16),
                label: const Text('Maps'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

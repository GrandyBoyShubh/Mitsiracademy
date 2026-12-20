import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/academy_colors.dart';
import '../theme/academy_theme.dart';

class AcademyHeroBanner extends StatelessWidget {
  const AcademyHeroBanner({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: double.infinity,
        color: AcademyColors.navy,
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0.92,
                child: Image.asset(
                  'assets/images/img_header_crest.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AcademyColors.navyDeep.withValues(alpha: 0.88),
                      AcademyColors.navy.withValues(alpha: 0.45),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          eyebrow.toUpperCase(),
                          style: context.text.labelSmall?.copyWith(
                            color: AcademyColors.amberBright,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          title,
                          style: context.text.headlineLarge?.copyWith(
                            color: Colors.white,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: context.text.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.82),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 12),
                    trailing!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AcademyCard extends StatelessWidget {
  const AcademyCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final inner = padding != null ? Padding(padding: padding!, child: child) : child;
    return Material(
      color: context.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: context.semantic.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap != null ? InkWell(onTap: onTap, child: inner) : inner,
    );
  }
}

class KpiMetricCard extends StatelessWidget {
  const KpiMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.caption,
    required this.icon,
    required this.accent,
    required this.accentContainer,
  });

  final String label;
  final String value;
  final String caption;
  final IconData icon;
  final Color accent;
  final Color accentContainer;

  @override
  Widget build(BuildContext context) {
    return AcademyCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: accentContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: accent),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: kMonoMetricStyle.copyWith(color: context.colors.onSurface),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: context.text.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.text,
    required this.color,
    required this.containerColor,
  });

  final String text;
  final Color color;
  final Color containerColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: context.text.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class AttendanceDonutRing extends StatelessWidget {
  const AttendanceDonutRing({
    super.key,
    required this.percentage,
    this.size = 84,
    this.trackColor,
    this.progressColor = AcademyColors.amberBright,
    this.textColor = Colors.white,
  });

  final int percentage;
  final double size;
  final Color? trackColor;
  final Color progressColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final target = percentage.clamp(0, 100) / 100.0;
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: target),
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) {
          return CustomPaint(
            painter: _DonutPainter(
              progress: value,
              trackColor: trackColor ?? Colors.white.withValues(alpha: 0.2),
              progressColor: progressColor,
            ),
            child: Center(
              child: Text(
                '$percentage%',
                style: kMonoMetricStyle.copyWith(
                  fontSize: size * 0.23,
                  color: textColor,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * 0.12;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}

class BarChartDatum {
  const BarChartDatum({
    required this.label,
    required this.value,
    this.maxValue = 100,
    required this.color,
  });

  final String label;
  final double value;
  final double maxValue;
  final Color color;
}

class BarComparisonChart extends StatelessWidget {
  const BarComparisonChart({
    super.key,
    required this.data,
    this.chartHeight = 150,
  });

  final List<BarChartDatum> data;
  final double chartHeight;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return SizedBox(
        height: chartHeight,
        child: Center(
          child: Text(
            'Add student records or scores to see analytics',
            style: context.text.bodySmall,
          ),
        ),
      );
    }
    final gridColor = context.semantic.cardBorder;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: chartHeight,
          child: CustomPaint(
            painter: _BarChartPainter(data: data, gridColor: gridColor),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: data.map((item) {
            return Expanded(
              child: Column(
                children: [
                  Text(
                    '${item.value.toInt()}%',
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    item.label,
                    style: context.text.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter({required this.data, required this.gridColor});

  final List<BarChartDatum> data;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final level in const [0.25, 0.5, 0.75, 1.0]) {
      final y = size.height * (1 - level);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final count = data.length;
    final gap = size.width * 0.06;
    final totalGap = gap * (count + 1);
    final barWidth = math.max(12.0, (size.width - totalGap) / count);

    for (var i = 0; i < count; i++) {
      final item = data[i];
      final ratio = item.maxValue <= 0
          ? 0.0
          : (item.value / item.maxValue).clamp(0.0, 1.0);
      final barHeight = math.max(4.0, size.height * ratio);
      final x = gap + i * (barWidth + gap);
      final y = size.height - barHeight;
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, barWidth, barHeight),
        const Radius.circular(8),
      );
      canvas.drawRRect(rrect, Paint()..color = item.color);
    }
  }

  @override
  bool shouldRepaint(_BarChartPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.gridColor != gridColor;
}

class ScoreTrendPoint {
  const ScoreTrendPoint(this.label, this.percentage);
  final String label;
  final double percentage;
}

class ScoreTrendLineChart extends StatelessWidget {
  const ScoreTrendLineChart({
    super.key,
    required this.points,
    this.chartHeight = 140,
  });

  final List<ScoreTrendPoint> points;
  final double chartHeight;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: chartHeight,
          child: CustomPaint(
            painter: _TrendPainter(
              points: points,
              lineColor: context.colors.primary,
              dotColor: context.semantic.goldAccent,
              gridColor: context.semantic.cardBorder,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: points.map((pt) {
            return Expanded(
              child: Column(
                children: [
                  Text(
                    '${pt.percentage.toInt()}%',
                    style: context.text.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: context.colors.onSurface,
                    ),
                  ),
                  Text(
                    pt.label,
                    style: context.text.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.points,
    required this.lineColor,
    required this.dotColor,
    required this.gridColor,
  });

  final List<ScoreTrendPoint> points;
  final Color lineColor;
  final Color dotColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    const padH = 16.0;
    const padV = 10.0;
    final usableW = math.max(1.0, size.width - padH * 2);
    final usableH = math.max(1.0, size.height - padV * 2);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final level in const [0.0, 0.5, 1.0]) {
      final y = padV + usableH * (1 - level);
      canvas.drawLine(Offset(padH, y), Offset(size.width - padH, y), gridPaint);
    }

    final offsets = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? size.width / 2
          : padH + (i / (points.length - 1)) * usableW;
      final pct = (points[i].percentage / 100.0).clamp(0.0, 1.0);
      final y = padV + usableH * (1 - pct);
      offsets.add(Offset(x, y));
    }

    if (offsets.length >= 2) {
      final fillPath = Path()..moveTo(offsets.first.dx, size.height - padV);
      for (final p in offsets) {
        fillPath.lineTo(p.dx, p.dy);
      }
      fillPath
        ..lineTo(offsets.last.dx, size.height - padV)
        ..close();
      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [dotColor.withValues(alpha: 0.25), Colors.transparent],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
      );

      final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (var i = 1; i < offsets.length; i++) {
        linePath.lineTo(offsets[i].dx, offsets[i].dy);
      }
      canvas.drawPath(
        linePath,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    for (final p in offsets) {
      canvas.drawCircle(p, 5.5, Paint()..color = dotColor);
      canvas.drawCircle(p, 2.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_TrendPainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.lineColor != lineColor;
}

class FeeCollectionProgressBar extends StatelessWidget {
  const FeeCollectionProgressBar({
    super.key,
    required this.collected,
    required this.total,
  });

  final int collected;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ratio = total <= 0 ? 0.0 : (collected / total).clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 10,
        width: double.infinity,
        color: context.colors.surfaceContainer,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: ratio),
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      context.semantic.success,
                      context.semantic.goldAccent,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class AttachmentPreviewChip extends StatelessWidget {
  const AttachmentPreviewChip({
    super.key,
    required this.fileName,
    required this.mimeType,
    required this.sizeLabel,
    required this.onTap,
    this.subtitle = 'Tap to open',
  });

  final String fileName;
  final String mimeType;
  final String sizeLabel;
  final VoidCallback onTap;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final isImage = mimeType.startsWith('image/');
    final iconBg = isImage
        ? context.semantic.infoContainer
        : context.semantic.dangerContainer;
    final iconColor =
        isImage ? context.semantic.info : context.semantic.danger;
    return Material(
      color: context.colors.surfaceContainer.withValues(alpha: 0.7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: context.semantic.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isImage ? Icons.image_rounded : Icons.description_rounded,
                  size: 20,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fileName,
                      style: context.text.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '$sizeLabel • $subtitle',
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.inbox_rounded,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return AcademyCard(
      padding: const EdgeInsets.all(28),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: context.semantic.goldContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: context.semantic.goldAccent),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: context.text.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: context.text.bodySmall,
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class LoadingCenter extends StatelessWidget {
  const LoadingCenter({
    super.key,
    this.label = 'Syncing with Anadkat Academy...',
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(strokeWidth: 3),
            const SizedBox(height: 12),
            Text(label, style: context.text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class ErrorNoticeCard extends StatelessWidget {
  const ErrorNoticeCard({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.semantic.dangerContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 20,
            color: context.semantic.danger,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: context.text.bodySmall?.copyWith(
                color: context.semantic.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Crisp 4-color Google "G" mark drawn with the exact Android vector coordinates.
class GoogleGLogo extends StatelessWidget {
  const GoogleGLogo({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleGPainter()),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);

    // Blue segment
    final blue = Path()
      ..moveTo(22.56, 12.25)
      ..cubicTo(22.56, 11.47, 22.49, 10.72, 22.36, 10.0)
      ..lineTo(12, 10)
      ..lineTo(12, 14.26)
      ..lineTo(17.92, 14.26)
      ..cubicTo(17.66, 15.63, 16.88, 16.79, 15.71, 17.57)
      ..lineTo(15.71, 20.34)
      ..lineTo(19.28, 20.34)
      ..cubicTo(21.36, 18.42, 22.56, 15.60, 22.56, 12.25)
      ..close();
    canvas.drawPath(blue, Paint()..color = const Color(0xFF4285F4));

    // Green segment
    final green = Path()
      ..moveTo(12, 23)
      ..cubicTo(14.97, 23, 17.46, 22.02, 19.28, 20.34)
      ..lineTo(15.71, 17.57)
      ..cubicTo(14.73, 18.23, 13.48, 18.63, 12, 18.63)
      ..cubicTo(9.14, 18.63, 6.71, 16.70, 5.84, 14.10)
      ..lineTo(2.18, 14.10)
      ..lineTo(2.18, 16.94)
      ..cubicTo(3.99, 20.53, 7.70, 23, 12, 23)
      ..close();
    canvas.drawPath(green, Paint()..color = const Color(0xFF34A853));

    // Yellow segment
    final yellow = Path()
      ..moveTo(5.84, 14.09)
      ..cubicTo(5.62, 13.43, 5.49, 12.73, 5.49, 12)
      ..cubicTo(5.49, 11.27, 5.62, 10.57, 5.84, 9.91)
      ..lineTo(5.84, 7.07)
      ..lineTo(2.18, 7.07)
      ..cubicTo(1.43, 8.55, 1, 10.22, 1, 12)
      ..cubicTo(1, 13.78, 1.43, 15.45, 2.18, 16.93)
      ..lineTo(5.03, 14.71)
      ..lineTo(5.84, 14.09)
      ..close();
    canvas.drawPath(yellow, Paint()..color = const Color(0xFFFBBC05));

    // Red segment
    final red = Path()
      ..moveTo(12, 5.38)
      ..cubicTo(13.62, 5.38, 15.06, 5.94, 16.21, 7.02)
      ..lineTo(19.36, 3.87)
      ..cubicTo(17.45, 2.09, 14.97, 1, 12, 1)
      ..cubicTo(7.70, 1, 3.99, 3.47, 2.18, 7.07)
      ..lineTo(5.84, 9.91)
      ..cubicTo(6.71, 7.31, 9.14, 5.38, 12, 5.38)
      ..close();
    canvas.drawPath(red, Paint()..color = const Color(0xFFEA4335));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

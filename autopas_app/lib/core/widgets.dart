import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import 'theme.dart';

class AutoPasWordmark extends StatelessWidget {
  const AutoPasWordmark({
    super.key,
    this.onDark = true,
    this.size = 20,
  });

  final bool onDark;
  final double size;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: headingStyle(
          size: size,
          weight: FontWeight.w800,
          color: onDark ? AutoPasColors.onDark : AutoPasColors.textPrimary,
        ),
        children: const [
          TextSpan(text: 'Auto'),
          TextSpan(text: 'Pas', style: TextStyle(color: AutoPasColors.crimson)),
        ],
      ),
    );
  }
}

class DarkScreenHeader extends StatelessWidget {
  const DarkScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.topRow,
    this.bottom,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 16),
  });

  final Widget? topRow;
  final String title;
  final String? subtitle;
  final Widget? bottom;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AutoPasColors.carbon,
        border: Border(
          bottom: BorderSide(color: AutoPasColors.crimson, width: 2),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (topRow != null) ...[topRow!, const SizedBox(height: 12)],
              Text(
                title,
                style: headingStyle(
                  size: 22,
                  weight: FontWeight.w800,
                  color: AutoPasColors.onDark,
                  height: 1.15,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: bodyStyle(
                    size: 12.5,
                    color: AutoPasColors.onDarkMuted,
                    height: 1.35,
                  ),
                ),
              ],
              if (bottom != null) ...[const SizedBox(height: 12), bottom!],
            ],
          ),
        ),
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color = AutoPasColors.surface,
    this.borderColor = AutoPasColors.border,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: borderColor),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class PlateBadge extends StatelessWidget {
  const PlateBadge(this.plateNo, {super.key, this.onDark = false});

  final String plateNo;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: onDark ? AutoPasColors.carbonSurface : AutoPasColors.canvas,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: onDark ? AutoPasColors.carbonBorder : AutoPasColors.borderStrong,
        ),
      ),
      child: Text(
        plateNo.toUpperCase(),
        style: headingStyle(
          size: 11.5,
          weight: FontWeight.w700,
          color: onDark ? AutoPasColors.onDark : AutoPasColors.textPrimary,
          tabular: true,
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.icon,
  });

  factory StatusPill.safe(String label, {Key? key}) => StatusPill(
        key: key,
        label: label,
        backgroundColor: AutoPasColors.safeBg,
        foregroundColor: AutoPasColors.safeFg,
        icon: Icons.check_circle_outline_rounded,
      );

  factory StatusPill.warn(String label, {Key? key}) => StatusPill(
        key: key,
        label: label,
        backgroundColor: AutoPasColors.warnBg,
        foregroundColor: AutoPasColors.warnFg,
        icon: Icons.schedule_rounded,
      );

  /// Strict Red Anti-Collision: tinted #FEE2E2 + #991B1B + warning triangle.
  factory StatusPill.overdue(String label, {Key? key}) => StatusPill(
        key: key,
        label: label,
        backgroundColor: AutoPasColors.dangerBg,
        foregroundColor: AutoPasColors.dangerFg,
        icon: Icons.warning_amber_rounded,
      );

  factory StatusPill.working(String label, {Key? key}) => StatusPill(
        key: key,
        label: label,
        backgroundColor: AutoPasColors.infoBg,
        foregroundColor: AutoPasColors.infoFg,
        icon: Icons.build_rounded,
      );

  factory StatusPill.waiting(String label, {Key? key}) => StatusPill(
        key: key,
        label: label,
        backgroundColor: AutoPasColors.canvas,
        foregroundColor: AutoPasColors.textSecondary,
        icon: Icons.hourglass_top_rounded,
      );

  factory StatusPill.gold(String label, {Key? key}) => StatusPill(
        key: key,
        label: label,
        backgroundColor: AutoPasColors.gold,
        foregroundColor: AutoPasColors.carbon,
      );

  factory StatusPill.fromOilStatus(OilStatus status, String label) =>
      switch (status) {
        OilStatus.safe => StatusPill.safe(label),
        OilStatus.warn => StatusPill.warn(label),
        OilStatus.overdue => StatusPill.overdue(label),
      };

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foregroundColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: headingStyle(
                size: 10.5,
                weight: FontWeight.w800,
                color: foregroundColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OilProgressGauge extends StatelessWidget {
  const OilProgressGauge({
    super.key,
    required this.distanceProgress,
    required this.timeProgress,
    required this.status,
    required this.distanceLabel,
    required this.timeLabel,
    this.onDark = false,
  });

  final double distanceProgress;
  final double timeProgress;
  final OilStatus status;
  final String distanceLabel;
  final String timeLabel;
  final bool onDark;

  Color get _barColor => switch (status) {
        OilStatus.safe => const Color(0xFF16A34A),
        OilStatus.warn => const Color(0xFFD97706),
        OilStatus.overdue => AutoPasColors.dangerStripe,
      };

  @override
  Widget build(BuildContext context) {
    final trackColor =
        onDark ? AutoPasColors.carbonBorder : AutoPasColors.canvas;
    final labelColor =
        onDark ? AutoPasColors.onDarkMuted : AutoPasColors.textSecondary;
    final valColor =
        onDark ? AutoPasColors.onDark : AutoPasColors.textPrimary;

    Widget bar(String title, String value, double progress) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: bodyStyle(size: 11, color: labelColor),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    value,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: headingStyle(
                      size: 11.5,
                      weight: FontWeight.w700,
                      color: valColor,
                      tabular: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 7,
                backgroundColor: trackColor,
                valueColor: AlwaysStoppedAnimation(_barColor),
              ),
            ),
          ],
        );

    return Column(
      children: [
        bar('Batas Jarak (km)', distanceLabel, distanceProgress),
        const SizedBox(height: 10),
        bar('Batas Waktu', timeLabel, timeProgress),
      ],
    );
  }
}

enum _ButtonVariant { primary, carbon, outline, whatsapp }

class AutoPasButton extends StatelessWidget {
  const AutoPasButton._({
    super.key,
    required this.label,
    required this.onPressed,
    required this._variant,
    this.icon,
    this.expand = true,
  });

  factory AutoPasButton.primary({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    bool expand = true,
  }) =>
      AutoPasButton._(
        key: key,
        label: label,
        onPressed: onPressed,
        variant: _ButtonVariant.primary,
        icon: icon,
        expand: expand,
      );

  factory AutoPasButton.carbon({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    bool expand = true,
  }) =>
      AutoPasButton._(
        key: key,
        label: label,
        onPressed: onPressed,
        variant: _ButtonVariant.carbon,
        icon: icon,
        expand: expand,
      );

  factory AutoPasButton.outline({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    bool expand = true,
  }) =>
      AutoPasButton._(
        key: key,
        label: label,
        onPressed: onPressed,
        variant: _ButtonVariant.outline,
        icon: icon,
        expand: expand,
      );

  factory AutoPasButton.whatsapp({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    IconData? icon = Icons.chat_rounded,
    bool expand = true,
  }) =>
      AutoPasButton._(
        key: key,
        label: label,
        onPressed: onPressed,
        variant: _ButtonVariant.whatsapp,
        icon: icon,
        expand: expand,
      );

  final String label;
  final VoidCallback? onPressed;
  final _ButtonVariant _variant;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final bg = switch (_variant) {
      _ButtonVariant.primary => AutoPasColors.crimson,
      _ButtonVariant.carbon => AutoPasColors.carbon,
      _ButtonVariant.outline => AutoPasColors.surface,
      _ButtonVariant.whatsapp => AutoPasColors.safeFg,
    };
    final fg = _variant == _ButtonVariant.outline
        ? AutoPasColors.textPrimary
        : Colors.white;
    final side = _variant == _ButtonVariant.outline
        ? const BorderSide(color: AutoPasColors.borderStrong)
        : BorderSide.none;

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: headingStyle(size: 14, weight: FontWeight.w700, color: fg),
          ),
        ),
      ],
    );

    final style = ElevatedButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: fg,
      disabledBackgroundColor: AutoPasColors.border,
      disabledForegroundColor: AutoPasColors.textMuted,
      elevation: 0,
      minimumSize: Size(expand ? double.infinity : 0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: side,
      ),
    );

    return ElevatedButton(onPressed: onPressed, style: style, child: child);
  }
}

class UrgentAlertCard extends StatelessWidget {
  const UrgentAlertCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AutoPasColors.dangerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 4, color: AutoPasColors.dangerStripe),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: AutoPasColors.dangerFg,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  title,
                                  style: headingStyle(
                                    size: 13.5,
                                    weight: FontWeight.w700,
                                    color: AutoPasColors.dangerFg,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  subtitle,
                                  style: bodyStyle(
                                    size: 12,
                                    color: AutoPasColors.dangerFg,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (trailing != null) ...[
                            const SizedBox(width: 8),
                            trailing!,
                          ],
                        ],
                      ),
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

class AutoPasNavItem {
  const AutoPasNavItem({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

class AutoPasBottomNav extends StatelessWidget {
  const AutoPasBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AutoPasNavItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AutoPasColors.surface,
        border: Border(top: BorderSide(color: AutoPasColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          items[i].icon,
                          size: 22,
                          color: i == currentIndex
                              ? AutoPasColors.crimson
                              : AutoPasColors.textMuted,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          items[i].label,
                          style: headingStyle(
                            size: 11,
                            weight: i == currentIndex
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: i == currentIndex
                                ? AutoPasColors.crimson
                                : AutoPasColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppInputField extends StatelessWidget {
  const AppInputField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.prefixText,
    this.keyboardType,
    this.errorText,
    this.maxLines = 1,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? prefixText;
  final TextInputType? keyboardType;
  final String? errorText;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: headingStyle(
            size: 11,
            weight: FontWeight.w700,
            color: AutoPasColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          onChanged: onChanged,
          style: bodyStyle(
            size: 14,
            weight: FontWeight.w600,
            color: AutoPasColors.textPrimary,
            tabular: keyboardType == TextInputType.number ||
                keyboardType == TextInputType.phone,
          ),
          decoration: InputDecoration(
            hintText: hint,
            prefixText: prefixText,
            prefixStyle: bodyStyle(
              size: 14,
              weight: FontWeight.w600,
              color: AutoPasColors.textPrimary,
              tabular: true,
            ),
            errorText: errorText,
          ),
        ),
      ],
    );
  }
}

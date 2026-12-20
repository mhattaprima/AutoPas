import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import 'theme.dart';

class AutoPasWordmark extends StatelessWidget {
  const AutoPasWordmark({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: headingStyle(
          size: size,
          weight: FontWeight.w700,
          color: AutoPasColors.ink,
        ),
        children: const [
          TextSpan(text: 'Auto'),
          TextSpan(text: 'Pas', style: TextStyle(color: AutoPasColors.crimson)),
        ],
      ),
    );
  }
}

class Hairline extends StatelessWidget {
  const Hairline({super.key, this.anchor = false});

  final bool anchor;

  @override
  Widget build(BuildContext context) => Container(
        height: 1,
        width: double.infinity,
        color: anchor ? AutoPasColors.ink : AutoPasColors.hairline,
      );
}

class V2TopBar extends StatelessWidget {
  const V2TopBar({
    super.key,
    required this.title,
    this.showBack = false,
    this.trailing,
    this.showAnchor = true,
    this.bottom,
  });

  final Widget title;
  final bool showBack;
  final Widget? trailing;
  final bool showAnchor;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AutoPasColors.ground,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    if (showBack) ...[
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            size: 18, color: AutoPasColors.ink),
                        padding: EdgeInsets.zero,
                        constraints:
                            const BoxConstraints(minWidth: 36, minHeight: 36),
                      ),
                      const SizedBox(width: 4),
                    ],
                    Expanded(child: title),
                    if (trailing != null) ...[
                      const SizedBox(width: 8),
                      trailing!,
                    ],
                  ],
                ),
              ),
            ),
            ?bottom,
            Hairline(anchor: showAnchor),
          ],
        ),
      ),
    );
  }
}

class PlateBadge extends StatelessWidget {
  const PlateBadge(this.plateNo, {super.key, this.outlined = true});

  final String plateNo;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      plateNo.toUpperCase(),
      style: headingStyle(
        size: outlined ? 13.5 : 15,
        weight: FontWeight.w700,
        color: AutoPasColors.ink,
        tabular: true,
      ),
    );
    if (!outlined) return text;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AutoPasColors.surface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AutoPasColors.ink),
      ),
      child: text,
    );
  }
}

class StatusDotLabel extends StatelessWidget {
  const StatusDotLabel({
    super.key,
    required this.label,
    required this.color,
    this.dotSize = 7,
  });

  factory StatusDotLabel.fromOilStatus(OilStatus status, String label) =>
      StatusDotLabel(
        label: label,
        color: switch (status) {
          OilStatus.safe => AutoPasColors.safe,
          OilStatus.warn => AutoPasColors.warn,
          OilStatus.overdue => AutoPasColors.crimson,
        },
      );

  final String label;
  final Color color;
  final double dotSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: dotSize,
          height: dotSize,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: bodyStyle(
              size: 12,
              weight: FontWeight.w600,
              color: color,
              tabular: true,
            ),
          ),
        ),
      ],
    );
  }
}

class OilMeterTrack extends StatelessWidget {
  const OilMeterTrack({
    super.key,
    required this.label,
    required this.value,
    required this.progress,
    required this.status,
  });

  final String label;
  final String value;
  final double progress;
  final OilStatus status;

  Color get _barColor => switch (status) {
        OilStatus.safe => AutoPasColors.safe,
        OilStatus.warn => AutoPasColors.warn,
        OilStatus.overdue => AutoPasColors.crimson,
      };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: bodyStyle(
                  size: 12,
                  weight: FontWeight.w500,
                  color: AutoPasColors.textMuted,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                value,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: headingStyle(
                  size: 13.5,
                  weight: FontWeight.w700,
                  color: AutoPasColors.ink,
                  tabular: true,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 5,
            backgroundColor: AutoPasColors.track,
            valueColor: AlwaysStoppedAnimation(_barColor),
          ),
        ),
      ],
    );
  }
}

class V2UnderlineTabs extends StatelessWidget {
  const V2UnderlineTabs({
    super.key,
    required this.labels,
    required this.currentIndex,
    required this.onTap,
  });

  final List<String> labels;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => onTap(i),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      child: Text(
                        labels[i],
                        overflow: TextOverflow.ellipsis,
                        style: bodyStyle(
                          size: 12.5,
                          weight: i == currentIndex
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: i == currentIndex
                              ? AutoPasColors.ink
                              : AutoPasColors.textMuted,
                          tabular: true,
                        ),
                      ),
                    ),
                    Container(
                      height: 2,
                      color: i == currentIndex
                          ? AutoPasColors.crimson
                          : Colors.transparent,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

enum _ButtonVariant { primary, ink, outline, whatsapp }

class AutoPasButton extends StatelessWidget {
  const AutoPasButton._({
    super.key,
    required this.label,
    required this.onPressed,
    required this._variant,
    this.icon,
    this.expand = true,
    this.height = 48,
    this.radius = 8,
  });

  factory AutoPasButton.primary({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    bool expand = true,
    double height = 48,
  }) =>
      AutoPasButton._(
        key: key,
        label: label,
        onPressed: onPressed,
        variant: _ButtonVariant.primary,
        icon: icon,
        expand: expand,
        height: height,
        radius: height < 44 ? 6 : 8,
      );

  factory AutoPasButton.ink({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    bool expand = true,
    double height = 48,
  }) =>
      AutoPasButton._(
        key: key,
        label: label,
        onPressed: onPressed,
        variant: _ButtonVariant.ink,
        icon: icon,
        expand: expand,
        height: height,
        radius: height < 44 ? 6 : 8,
      );

  factory AutoPasButton.outline({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    bool expand = true,
    double height = 48,
    Color borderColor = AutoPasColors.ink,
  }) =>
      AutoPasButton._(
        key: key,
        label: label,
        onPressed: onPressed,
        variant: _ButtonVariant.outline,
        icon: icon,
        expand: expand,
        height: height,
        radius: height < 44 ? 6 : 8,
      );

  factory AutoPasButton.whatsapp({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    IconData? icon = Icons.chat_outlined,
    bool expand = true,
    double height = 48,
  }) =>
      AutoPasButton._(
        key: key,
        label: label,
        onPressed: onPressed,
        variant: _ButtonVariant.whatsapp,
        icon: icon,
        expand: expand,
        height: height,
        radius: height < 44 ? 6 : 8,
      );

  final String label;
  final VoidCallback? onPressed;
  final _ButtonVariant _variant;
  final IconData? icon;
  final bool expand;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final bg = switch (_variant) {
      _ButtonVariant.primary => AutoPasColors.crimson,
      _ButtonVariant.ink => AutoPasColors.ink,
      _ButtonVariant.outline => AutoPasColors.surface,
      _ButtonVariant.whatsapp => AutoPasColors.safe,
    };
    final fg = _variant == _ButtonVariant.outline
        ? AutoPasColors.ink
        : Colors.white;
    final side = _variant == _ButtonVariant.outline
        ? const BorderSide(color: AutoPasColors.ink)
        : BorderSide.none;

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 17),
          const SizedBox(width: 7),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: bodyStyle(
              size: height < 44 ? 12.5 : 14,
              weight: FontWeight.w600,
              color: fg,
            ),
          ),
        ),
      ],
    );

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        disabledBackgroundColor: AutoPasColors.hairline,
        disabledForegroundColor: AutoPasColors.textMuted,
        elevation: 0,
        minimumSize: Size(expand ? double.infinity : 0, height),
        padding: EdgeInsets.symmetric(
          horizontal: height < 44 ? 12 : 16,
          vertical: 0,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: side,
        ),
      ),
      child: child,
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
        border: Border(top: BorderSide(color: AutoPasColors.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Container(
                          width: 36,
                          height: 2,
                          color: i == currentIndex
                              ? AutoPasColors.crimson
                              : Colors.transparent,
                        ),
                        const Spacer(),
                        Icon(
                          items[i].icon,
                          size: 21,
                          color: i == currentIndex
                              ? AutoPasColors.crimson
                              : AutoPasColors.textMuted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[i].label,
                          style: bodyStyle(
                            size: 11,
                            weight: i == currentIndex
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: i == currentIndex
                                ? AutoPasColors.crimson
                                : AutoPasColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 8),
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
    final isNumeric = keyboardType == TextInputType.number ||
        keyboardType == TextInputType.phone;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: bodyStyle(
            size: 12.5,
            weight: FontWeight.w600,
            color: AutoPasColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          onChanged: onChanged,
          style: isNumeric
              ? headingStyle(
                  size: 16,
                  weight: FontWeight.w700,
                  color: AutoPasColors.ink,
                  tabular: true,
                )
              : bodyStyle(
                  size: 14,
                  weight: FontWeight.w500,
                  color: AutoPasColors.ink,
                ),
          decoration: InputDecoration(
            hintText: hint,
            prefixText: prefixText,
            prefixStyle: headingStyle(
              size: 15,
              weight: FontWeight.w700,
              color: AutoPasColors.textMuted,
              tabular: true,
            ),
            errorText: errorText,
          ),
        ),
      ],
    );
  }
}

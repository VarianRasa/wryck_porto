import 'package:flutter/material.dart';

import '../theme/moru_tokens.dart';
import '../theme/quiet_editorial_theme.dart';
import 'motion.dart';
import 'neumorphic_surface.dart';

double _surfaceCornerRadius(BuildContext context, double legacyRadius) =>
    Theme.of(context).extension<QuietEditorialTokens>() == null
    ? legacyRadius
    : 2;

/// Small, theme-aware controls that match the app's tactile soft-surface style.
class NeumorphicTag extends StatelessWidget {
  const NeumorphicTag({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
  });

  final String label;
  final IconData? icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: MoruSpacing.md,
        vertical: MoruSpacing.sm,
      ),
      decoration: NeumorphicTokens.decoration(
        context,
        radius: MoruRadius.control,
        depth: 2,
        inset: selected,
        color: selected ? theme.colorScheme.primaryContainer : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 14,
              color: selected ? accent : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: MoruSpacing.xs),
          ],
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: selected
                  ? theme.colorScheme.onPrimaryContainer
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class NeumorphicChoice extends StatefulWidget {
  const NeumorphicChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  State<NeumorphicChoice> createState() => _NeumorphicChoiceState();
}

class _NeumorphicChoiceState extends State<NeumorphicChoice> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSelected = widget.selected;
    final radius = _surfaceCornerRadius(context, MoruRadius.control);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Semantics(
        button: true,
        selected: isSelected,
        label: widget.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => widget.onSelected(!isSelected),
            borderRadius: BorderRadius.circular(radius),
            child: AnimatedContainer(
              duration: motionDuration(context, MoruMotion.fast),
              constraints: const BoxConstraints(
                minHeight: MoruControlSize.choiceRow,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: MoruSpacing.md,
                vertical: MoruSpacing.sm,
              ),
              decoration: NeumorphicTokens.decoration(
                context,
                radius: MoruRadius.control,
                depth: isSelected || _hovered ? 2 : 3,
                inset: isSelected,
                color: isSelected ? theme.colorScheme.primaryContainer : null,
              ),
              child: Text(
                widget.label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isSelected
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NeumorphicAction extends StatefulWidget {
  const NeumorphicAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool primary;

  @override
  State<NeumorphicAction> createState() => _NeumorphicActionState();
}

class _NeumorphicActionState extends State<NeumorphicAction> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = _surfaceCornerRadius(context, MoruRadius.control);
    final color = widget.primary
        ? theme.colorScheme.primary
        : theme.colorScheme.surface;
    final labelColor = widget.primary
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onSurface;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(radius),
          child: InkWell(
            onTap: widget.onPressed,
            borderRadius: BorderRadius.circular(radius),
            child: AnimatedContainer(
              duration: motionDuration(context, MoruMotion.fast),
              constraints: const BoxConstraints(
                minHeight: MoruControlSize.touch,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: MoruSpacing.lg,
                vertical: MoruSpacing.md,
              ),
              decoration: NeumorphicTokens.decoration(
                context,
                radius: MoruRadius.control,
                depth: _pressed || _hovered ? 2 : 4,
                inset: _pressed,
                color: color,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: 16, color: labelColor),
                    const SizedBox(width: MoruSpacing.sm),
                  ],
                  Text(
                    widget.label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: labelColor,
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

class NeumorphicIconButton extends StatefulWidget {
  const NeumorphicIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = MoruControlSize.touch,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final double size;

  @override
  State<NeumorphicIconButton> createState() => _NeumorphicIconButtonState();
}

class _NeumorphicIconButtonState extends State<NeumorphicIconButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quietEditorial = theme.extension<QuietEditorialTokens>() != null;
    final shape = quietEditorial
        ? RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              _surfaceCornerRadius(context, widget.size / 2),
            ),
          )
        : const CircleBorder();
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: Material(
            color: Colors.transparent,
            shape: shape,
            child: InkWell(
              onTap: widget.onPressed,
              customBorder: shape,
              child: AnimatedContainer(
                duration: motionDuration(context, MoruMotion.fast),
                width: widget.size,
                height: widget.size,
                decoration: NeumorphicTokens.decoration(
                  context,
                  radius: widget.size / 2,
                  depth: _pressed || _hovered ? 2 : 4,
                  inset: _pressed,
                ),
                child: Icon(
                  widget.icon,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import 'pixel_art.dart';

/// Hauptknopf als Block: helle Oberkante, dunkle Unterkante.
/// Beim Drücken sinkt die Fläche in die Kante ein.
class BlockButton extends StatefulWidget {
  const BlockButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.danger = false,
    this.busy = false,
    this.height = 60,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool danger;
  final bool busy;
  final double height;

  @override
  State<BlockButton> createState() => _BlockButtonState();
}

class _BlockButtonState extends State<BlockButton> {
  bool pressed = false;
  bool focused = false;

  bool get enabled => widget.onPressed != null && !widget.busy;

  void press(bool value) {
    if (enabled && pressed != value) setState(() => pressed = value);
  }

  void trigger() {
    if (!enabled) return;
    HapticFeedback.lightImpact();
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final face = !enabled && !widget.busy
        ? c.raised
        : widget.danger
        ? c.redstone
        : c.grass;
    final edge = !enabled && !widget.busy
        ? c.line
        : widget.danger
        ? c.redstoneEdge
        : c.grassEdge;
    final highlight = !enabled && !widget.busy
        ? Colors.transparent
        : Colors.white.withValues(alpha: .28);
    final foreground = !enabled && !widget.busy
        ? c.muted
        : widget.danger
        ? c.onRedstone
        : c.onGrass;
    final sink = pressed ? Bevel.edge - Bevel.pressed : 0.0;
    final duration = Duration(milliseconds: pressed ? 40 : 120);

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (value) => setState(() => focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => trigger(),
          ),
        },
        child: GestureDetector(
          onTapDown: (_) => press(true),
          onTapUp: (_) => press(false),
          onTapCancel: () => press(false),
          onTap: trigger,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Radii.block),
              border: focused ? Border.all(color: c.text, width: 2) : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Radii.block),
              child: ColoredBox(
                color: edge,
                child: Stack(
                  children: [
                    AnimatedPositioned(
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      left: 0,
                      right: 0,
                      top: sink,
                      bottom: Bevel.edge - sink,
                      child: ColoredBox(
                        color: face,
                        child: Stack(
                          children: [
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 0,
                              height: Bevel.light,
                              child: ColoredBox(color: highlight),
                            ),
                            Center(
                              child: widget.busy
                                  ? PixelLoader(color: foreground, size: 9)
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          widget.icon,
                                          color: foreground,
                                          size: 22,
                                        ),
                                        const SizedBox(width: Space.s),
                                        Text(
                                          widget.label,
                                          style: AppType.pixel(
                                            18,
                                            weight: FontWeight.w700,
                                            color: foreground,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                      ],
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
          ),
        ),
      ),
    );
  }
}

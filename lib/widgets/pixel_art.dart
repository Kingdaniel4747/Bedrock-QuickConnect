import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// Kleiner Grasblock aus 8×8 Pixeln: Standardsymbol für Server.
class GrassBlockIcon extends StatelessWidget {
  const GrassBlockIcon({super.key, this.size = 24});
  final double size;

  static const _map = [
    'LGGGLGGG',
    'GGLGGGGL',
    'GgGGgGGG',
    'gDgDDgDg',
    'DDDdDDDD',
    'DdDDDDdD',
    'DDDDDdDD',
    'DDdDDDDD',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CustomPaint(
      size: Size.square(size),
      painter: _PixelMapPainter(_map, {
        'L': c.grassLight,
        'G': c.grass,
        'g': c.grassEdge,
        'D': c.dirt,
        'd': c.dirtDark,
      }),
    );
  }
}

class _PixelMapPainter extends CustomPainter {
  const _PixelMapPainter(this.rows, this.palette);
  final List<String> rows;
  final Map<String, Color> palette;

  @override
  void paint(Canvas canvas, Size size) {
    final px = size.width / rows.first.length;
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        final color = palette[rows[y][x]];
        if (color == null) continue;
        paint.color = color;
        canvas.drawRect(Rect.fromLTWH(x * px, y * px, px + .5, px + .5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_PixelMapPainter old) => old.palette != palette;
}

/// Graskante mit Pixeltropfen: obere Kante der Verbindungskarte.
class GrassEdge extends StatelessWidget {
  const GrassEdge({super.key, this.pixel = 5});
  final double pixel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: pixel * 5,
      width: double.infinity,
      child: CustomPaint(
        painter: _GrassEdgePainter(pixel, c.grass, c.grassLight, c.grassEdge),
      ),
    );
  }
}

class _GrassEdgePainter extends CustomPainter {
  const _GrassEdgePainter(this.px, this.grass, this.light, this.edge);
  final double px;
  final Color grass, light, edge;

  // Fester Pseudozufall pro Spalte, damit die Kante bei jedem Bild gleich bleibt.
  static int _noise(int i) => ((i * 7919) ^ (i * 104729 >> 3)) & 0xff;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    final columns = (size.width / px).ceil();
    for (var x = 0; x < columns; x++) {
      final n = _noise(x + 3);
      final drip = n % 5 == 0 ? 3 : (n % 3 == 0 ? 2 : (n % 2 == 0 ? 1 : 0));
      final left = x * px;
      for (var y = 0; y < 2 + drip; y++) {
        final isLast = y == 1 + drip && drip > 0;
        paint.color = y == 0 && n % 4 == 1
            ? light
            : isLast
            ? edge
            : grass;
        canvas.drawRect(Rect.fromLTWH(left, y * px, px + .5, px + .5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_GrassEdgePainter old) =>
      old.grass != grass || old.px != px;
}

/// Drei Blöcke, die nacheinander aufleuchten: zeigt Warten an.
class PixelLoader extends StatefulWidget {
  const PixelLoader({super.key, required this.color, this.size = 7});
  final Color color;
  final double size;

  @override
  State<PixelLoader> createState() => _PixelLoaderState();
}

class _PixelLoaderState extends State<PixelLoader>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.stop();
    } else if (!controller.isAnimating) {
      controller.repeat();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final step = (controller.value * 3).floor();
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                width: widget.size,
                height: widget.size,
                margin: EdgeInsets.only(left: i == 0 ? 0 : widget.size * .5),
                color: widget.color.withValues(alpha: i == step ? 1 : .3),
              ),
          ],
        );
      },
    ),
  );
}

/// Quadratischer Statuspunkt in Pixeloptik.
class PixelDot extends StatelessWidget {
  const PixelDot({super.key, required this.color, this.size = 9});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ColoredBox(color: color),
  );
}

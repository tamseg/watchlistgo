import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class FloatingSurface extends StatelessWidget {
  final CustomClipper<Path> shape;
  final bool glow;
  final Widget? child;

  const FloatingSurface({
    required this.shape,
    this.glow = false,
    this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return CustomPaint(
      painter: _ShadowPainter(
        shape,
        glow ? colors.navShadow : colors.floatingShadow,
      ),
      foregroundPainter: _OutlinePainter(shape, colors.floatingOutline),
      child: ClipPath(
        clipper: shape,
        child: ColoredBox(color: colors.raised, child: child),
      ),
    );
  }
}

class PillShape extends CustomClipper<Path> {
  const PillShape();

  @override
  Path getClip(Size size) => Path()
    ..addRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(size.height / 2),
      ),
    );

  @override
  bool shouldReclip(PillShape oldClipper) => false;
}

bool _shapeChanged(CustomClipper<Path> shape, CustomClipper<Path> old) =>
    shape.runtimeType != old.runtimeType || shape.shouldReclip(old);

class _ShadowPainter extends CustomPainter {
  final CustomClipper<Path> shape;
  final BoxShadow shadow;

  const _ShadowPainter(this.shape, this.shadow);

  @override
  void paint(Canvas canvas, Size size) {
    final path = shape.getClip(size);
    final outside = Path.combine(
      PathOperation.difference,
      Path()..addRect((Offset.zero & size).inflate(48)),
      path,
    );
    canvas
      ..save()
      ..clipPath(outside)
      ..drawPath(path.shift(shadow.offset), shadow.toPaint())
      ..restore();
  }

  @override
  bool shouldRepaint(_ShadowPainter old) =>
      old.shadow != shadow || _shapeChanged(shape, old.shape);
}

class _OutlinePainter extends CustomPainter {
  final CustomClipper<Path> shape;
  final Color color;

  const _OutlinePainter(this.shape, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      shape.getClip(size),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_OutlinePainter old) =>
      old.color != color || _shapeChanged(shape, old.shape);
}

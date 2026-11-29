import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class FloatingSurface extends StatelessWidget {
  final CustomClipper<Path> shape;
  final Widget? child;

  const FloatingSurface({required this.shape, this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ShadowPainter(shape),
      foregroundPainter: _OutlinePainter(shape),
      child: ClipPath(
        clipper: shape,
        child: ColoredBox(color: AppTheme.floatingSurfaceColor, child: child),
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

  const _ShadowPainter(this.shape);

  @override
  void paint(Canvas canvas, Size size) {
    final path = shape.getClip(size);
    final outside = Path.combine(
      PathOperation.difference,
      Path()..addRect((Offset.zero & size).inflate(32)),
      path,
    );
    canvas
      ..save()
      ..clipPath(outside)
      ..drawPath(
        path.shift(const Offset(0, 4)),
        Paint()
          ..color = AppTheme.floatingShadowColor
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ShadowPainter old) => _shapeChanged(shape, old.shape);
}

class _OutlinePainter extends CustomPainter {
  final CustomClipper<Path> shape;

  const _OutlinePainter(this.shape);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      shape.getClip(size),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppTheme.floatingOutlineColor,
    );
  }

  @override
  bool shouldRepaint(_OutlinePainter old) => _shapeChanged(shape, old.shape);
}

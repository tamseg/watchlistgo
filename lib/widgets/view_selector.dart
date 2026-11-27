import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

enum ViewSelectorSize {
  small(height: 40, fontSize: 15, gap: 24, underline: 2),
  large(height: 52, fontSize: 20, gap: 32, underline: 3);

  final double height;
  final double fontSize;
  final double gap;
  final double underline;

  const ViewSelectorSize({
    required this.height,
    required this.fontSize,
    required this.gap,
    required this.underline,
  });
}

class ViewSelector extends StatelessWidget {
  final List<String> labels;
  final List<int>? counts;
  final int selected;
  final ValueChanged<int> onSelected;
  final ViewSelectorSize size;

  const ViewSelector({
    super.key,
    required this.labels,
    this.counts,
    required this.selected,
    required this.onSelected,
    this.size = ViewSelectorSize.small,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size.height,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            _ViewTab(
              label: labels[i],
              count: counts?[i],
              selected: i == selected,
              size: size,
              onTap: () => onSelected(i),
            ),
        ],
      ),
    );
  }
}

class _ViewTab extends StatelessWidget {
  final String label;
  final int? count;
  final bool selected;
  final ViewSelectorSize size;
  final VoidCallback onTap;

  const _ViewTab({
    required this.label,
    required this.count,
    required this.selected,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppTheme.darkTextColor : AppTheme.metaIconColor;
    final count = this.count;
    final text = TextSpan(
      children: [
        TextSpan(
          text: label,
          style: TextStyle(
            fontSize: size.fontSize,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: color,
          ),
        ),
        if (count != null)
          TextSpan(
            text: '  $count',
            style: TextStyle(
              fontSize: size.fontSize - 2,
              color: AppTheme.metaIconColor,
            ),
          ),
      ],
    );
    return Semantics(
      button: true,
      selected: selected,
      label: count == null ? label : '$label, $count',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.only(right: size.gap),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: selected ? 1 : 0),
                duration: const Duration(milliseconds: 300),
                builder: (context, progress, child) => CustomPaint(
                  foregroundPainter: _UnderlinePainter(
                    progress: progress,
                    fromLeft: selected,
                    thickness: size.underline,
                  ),
                  child: child,
                ),
                child: Padding(
                  padding: EdgeInsets.only(bottom: size.underline + 2),
                  child: Text.rich(text),
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnderlinePainter extends CustomPainter {
  final double progress;
  final bool fromLeft;
  final double thickness;

  const _UnderlinePainter({
    required this.progress,
    required this.fromLeft,
    required this.thickness,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final width = size.width * progress;
    final left = fromLeft ? 0.0 : size.width - width;
    canvas.drawRRect(
      RRect.fromLTRBR(
        left,
        size.height - thickness,
        left + width,
        size.height,
        Radius.circular(thickness / 2),
      ),
      Paint()..color = AppTheme.navActiveColor,
    );
  }

  @override
  bool shouldRepaint(_UnderlinePainter old) =>
      old.progress != progress ||
      old.fromLeft != fromLeft ||
      old.thickness != thickness;
}

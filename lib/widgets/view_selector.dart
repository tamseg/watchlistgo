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

class ViewSelector extends StatefulWidget {
  final List<String> labels;
  final List<int>? counts;
  final int selected;
  final ValueChanged<int> onSelected;
  final ViewSelectorSize size;
  final double inset;

  const ViewSelector({
    super.key,
    required this.labels,
    this.counts,
    required this.selected,
    required this.onSelected,
    this.size = ViewSelectorSize.small,
    this.inset = 0,
  });

  @override
  State<ViewSelector> createState() => _ViewSelectorState();
}

class _ViewSelectorState extends State<ViewSelector> {
  final _scroll = ScrollController();
  final _rowKey = GlobalKey();
  late List<GlobalKey> _tabKeys = _keysFor(widget.labels);

  static List<GlobalKey> _keysFor(List<String> labels) => [
    for (final _ in labels) GlobalKey(),
  ];

  @override
  void didUpdateWidget(ViewSelector old) {
    super.didUpdateWidget(old);
    if (widget.labels.length != old.labels.length) {
      _tabKeys = _keysFor(widget.labels);
    }
    if (widget.selected != old.selected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealSelected());
    }
  }

  void _revealSelected() {
    final tab = _tabKeys[widget.selected].currentContext?.findRenderObject();
    final row = _rowKey.currentContext?.findRenderObject();
    if (!_scroll.hasClients || tab is! RenderBox || row is! RenderBox) {
      return;
    }
    final position = _scroll.position;
    final start =
        tab.localToGlobal(Offset.zero, ancestor: row).dx + widget.inset;
    final end = start + tab.size.width;
    double? target;
    if (start - widget.inset < position.pixels) {
      target = start - widget.inset;
    } else if (end > position.pixels + position.viewportDimension) {
      target = end + widget.inset - position.viewportDimension;
    }
    if (target == null) return;
    _scroll.animateTo(
      target.clamp(0.0, position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: widget.size.height,
      child: SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: widget.inset),
        child: Row(
          key: _rowKey,
          children: [
            for (var i = 0; i < widget.labels.length; i++)
              _ViewTab(
                key: _tabKeys[i],
                label: widget.labels[i],
                count: widget.counts?[i],
                selected: i == widget.selected,
                size: widget.size,
                onTap: () => widget.onSelected(i),
              ),
          ],
        ),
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
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.text : colors.mutedIcon;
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
              color: colors.mutedIcon,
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
                    thickness: size.underline,
                    color: colors.accent,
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
  final double thickness;
  final Color color;

  const _UnderlinePainter({
    required this.progress,
    required this.thickness,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final width = size.width * progress;
    final left = (size.width - width) / 2;
    canvas.drawRRect(
      RRect.fromLTRBR(
        left,
        size.height - thickness,
        left + width,
        size.height,
        Radius.circular(thickness / 2),
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_UnderlinePainter old) =>
      old.progress != progress ||
      old.thickness != thickness ||
      old.color != color;
}

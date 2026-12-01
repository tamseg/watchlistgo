import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import 'card_highlight.dart';

class ActionMenuItem {
  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;
  final bool destructive;
  final bool separated;

  const ActionMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.destructive = false,
    this.separated = false,
  });

  const ActionMenuItem.remove(VoidCallback onTap, {bool separated = false})
    : this(
        icon: Icons.delete_outline,
        label: 'Remove',
        onTap: onTap,
        destructive: true,
        separated: separated,
      );
}

const double _separatorHeight = 6;

class ActionMenu extends StatefulWidget {
  final List<ActionMenuItem> items;

  const ActionMenu({super.key, required this.items});

  @override
  State<ActionMenu> createState() => _ActionMenuState();
}

class _ActionMenuState extends State<ActionMenu>
    with SingleTickerProviderStateMixin {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;
  bool _isOpen = false;
  ValueNotifier<bool>? _cardLight;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _removeOverlay();
    _animationController.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    if (_isOpen) {
      _closeMenu();
    } else {
      _openMenu();
    }
  }

  void _openMenu() {
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
    _animationController.forward();
    _cardLight = CardHighlight.maybeOf(context)?..value = true;
    setState(() => _isOpen = true);
  }

  Future<void> _closeMenu() async {
    _cardLight?.value = false;
    _cardLight = null;
    await _animationController.reverse();
    _removeOverlay();
    if (mounted) setState(() => _isOpen = false);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  bool get _fitsBelow {
    final box = context.findRenderObject() as RenderBox;
    final buttonBottom = box.localToGlobal(Offset(0, box.size.height)).dy;
    final screenBottom =
        MediaQuery.sizeOf(context).height -
        MediaQuery.paddingOf(context).bottom;
    final menuHeight = widget.items.fold<double>(
      0,
      (sum, item) =>
          sum +
          (item.subtitle == null ? 50 : 68) +
          (item.separated ? _separatorHeight : 0),
    );
    return buttonBottom + menuHeight / 2 < screenBottom;
  }

  OverlayEntry _createOverlayEntry() {
    final below = _fitsBelow;
    final topBar = MediaQuery.paddingOf(context).top + kToolbarHeight;
    return OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: topBar,
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) => _closeMenu(),
            ),
          ),
          Positioned.fill(
            top: topBar,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _closeMenu,
              child: Container(color: Colors.transparent),
            ),
          ),
          Positioned(
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.centerLeft,
              followerAnchor: below
                  ? Alignment.centerRight
                  : Alignment.bottomRight,
              offset: Offset(4, below ? 14 : 0),
              child: ScaleTransition(
                scale: _expandAnimation,
                alignment: below ? Alignment.topRight : Alignment.bottomRight,
                child: FadeTransition(
                  opacity: _expandAnimation,
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 200,
                        maxWidth: 300,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.raised,
                        borderRadius: BorderRadius.circular(
                          AppTheme.cardRadius,
                        ),
                        border: Border.all(
                          color: context.colors.floatingOutline,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 15,
                            spreadRadius: 2,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          AppTheme.cardRadius,
                        ),
                        child: IntrinsicWidth(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final item in widget.items) ...[
                                if (item.separated)
                                  Divider(
                                    height: _separatorHeight,
                                    thickness: 1,
                                    indent: 16,
                                    endIndent: 16,
                                    color: context.colors.outline,
                                  ),
                                _buildItem(item),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(ActionMenuItem item) {
    final colors = context.colors;
    final color = item.destructive ? colors.destructive : colors.text;
    return InkWell(
      onTap: () => _closeMenu().then((_) => item.onTap()),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Row(
          children: [
            Icon(item.icon, color: color, size: 20),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.label,
                    style: TextStyle(
                      color: color,
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  if (item.subtitle case final subtitle?)
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: colors.secondaryText,
                        fontSize: 13,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(
          Icons.more_vert,
          color: _isOpen ? context.colors.text : context.colors.secondaryText,
        ),
        onPressed: _toggleMenu,
      ),
    );
  }
}

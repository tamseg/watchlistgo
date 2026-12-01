import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final List<String> lines;

  const EmptyState({required this.icon, required this.lines, super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.colors.mutedIcon;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: color.withValues(alpha: 0.5)),
          for (final line in lines) ...[
            const SizedBox(height: 8),
            Text(
              line,
              textAlign: TextAlign.center,
              style: TextStyle(color: color, fontSize: 16),
            ),
          ],
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../theme/app_theme.dart';
import 'logo_widget.dart';
import 'skeleton.dart';

class DetailBackdrop extends StatelessWidget {
  final String? backdropUrl;
  final (String url, bool isSvg)? logo;
  final String title;
  final bool cache;

  const DetailBackdrop({
    required this.backdropUrl,
    required this.logo,
    required this.title,
    this.cache = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final backdropUrl = this.backdropUrl;
    final logo = this.logo;
    final maxLogoWidth =
        MediaQuery.sizeOf(context).width * AppTheme.detailLogoMaxWidthFactor;

    return SizedBox(
      height: AppTheme.backdropHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (backdropUrl != null)
            DecoratedBox(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: networkImage(backdropUrl, cache: cache),
                  fit: BoxFit.cover,
                ),
              ),
            )
          else
            Skeleton.leaf(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: colors.headerGradient),
              ),
            ),
          if (logo != null)
            Positioned(
              left: 16,
              bottom: 16,
              width: maxLogoWidth,
              height: AppTheme.detailLogoHeight,
              child: LogoWidget(
                logoUrl: logo.$1,
                isSvg: logo.$2,
                backdropUrl: backdropUrl,
                fallbackTitle: title,
                maxWidth: maxLogoWidth,
                maxHeight: AppTheme.detailLogoHeight,
                cache: cache,
              ),
            )
          else
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: colors.text,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

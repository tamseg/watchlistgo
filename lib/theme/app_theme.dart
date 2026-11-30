import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class AppColors extends ThemeExtension<AppColors> {
  final Color page;
  final Color surface;
  final Color raised;
  final Color text;
  final Color bodyText;
  final Color secondaryText;
  final Color mutedIcon;
  final Color accent;
  final Color onAccent;
  final Color accentContainer;
  final Color info;
  final Color seriesTag;
  final Color movieTag;
  final Color destructive;
  final Color outline;
  final Color floatingOutline;
  final Color cardBorder;
  final Color litCardBorder;
  final Color placeholder;
  final Color skeletonBase;
  final Color skeletonHighlight;
  final Color scrolledUnderShadow;
  final Color scrolledUnderEdge;
  final Color headerStart;
  final Color headerEnd;
  final BoxShadow cardShadow;
  final BoxShadow litCardShadow;
  final BoxShadow floatingShadow;
  final BoxShadow navShadow;

  const AppColors({
    required this.page,
    required this.surface,
    required this.raised,
    required this.text,
    required this.bodyText,
    required this.secondaryText,
    required this.mutedIcon,
    required this.accent,
    required this.onAccent,
    required this.accentContainer,
    required this.info,
    required this.seriesTag,
    required this.movieTag,
    required this.destructive,
    required this.outline,
    required this.floatingOutline,
    required this.cardBorder,
    required this.litCardBorder,
    required this.placeholder,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.scrolledUnderShadow,
    required this.scrolledUnderEdge,
    required this.headerStart,
    required this.headerEnd,
    required this.cardShadow,
    required this.litCardShadow,
    required this.floatingShadow,
    required this.navShadow,
  });

  static const _lightShadow = BoxShadow(
    color: Color(0x1F000000),
    offset: Offset(0, 4),
    blurRadius: 13,
  );

  static const _neonGlow = BoxShadow(color: Color(0x594DB8FF), blurRadius: 12);

  static const light = AppColors(
    page: Colors.white,
    surface: Colors.white,
    raised: Colors.white,
    text: Color(0xFF212121),
    bodyText: Color(0xFF616161),
    secondaryText: Color(0xFF6E6E73),
    mutedIcon: Color(0xFF9E9E9E),
    accent: Color(0xFF7A3FE0),
    onAccent: Colors.white,
    accentContainer: Color(0x1F7A3FE0),
    info: Color(0xFF007C88),
    seriesTag: Color(0xFF0277BD),
    movieTag: Color(0xFF1556B0),
    destructive: Color(0xFFF44336),
    outline: Color(0x4D9E9E9E),
    floatingOutline: Color(0x0F000000),
    cardBorder: Colors.transparent,
    litCardBorder: Color(0xCC4DB8FF),
    placeholder: Color(0xFFE0E0E0),
    skeletonBase: Color(0xFFE6E6E9),
    skeletonHighlight: Color(0xFFF4F4F6),
    scrolledUnderShadow: Color(0x66000000),
    scrolledUnderEdge: Colors.transparent,
    headerStart: Color(0xFFDDF3F5),
    headerEnd: Color(0xFFE9DDFB),
    cardShadow: BoxShadow(
      color: Color(0x1F000000),
      blurRadius: 8,
      spreadRadius: 1,
      offset: Offset(0, 2),
    ),
    litCardShadow: _neonGlow,
    floatingShadow: _lightShadow,
    navShadow: _lightShadow,
  );

  static const dark = AppColors(
    page: Color(0xFF0B0B10),
    surface: Color(0xFF16161E),
    raised: Color(0xFF292836),
    text: Color(0xFFF3F1F8),
    bodyText: Color(0xFFCFCBDA),
    secondaryText: Color(0xFFB5B1C2),
    mutedIcon: Color(0xFF8F8B9E),
    accent: Color(0xFFB98CFF),
    onAccent: Color(0xFF211632),
    accentContainer: Color(0xFF382B53),
    info: Color(0xFF4FD8E0),
    seriesTag: Color(0xFF8DD3FF),
    movieTag: Color(0xFF4A9DFF),
    destructive: Color(0xFFFF928F),
    outline: Color(0xFF3B394A),
    floatingOutline: Color(0xFF3B394A),
    cardBorder: Color(0x24A8D8FF),
    litCardBorder: Color(0xCCA8D8FF),
    placeholder: Color(0xFF2A2935),
    skeletonBase: Color(0xFF242330),
    skeletonHighlight: Color(0xFF302F3D),
    scrolledUnderShadow: Color(0xCC000000),
    scrolledUnderEdge: Color(0xFF3B394A),
    headerStart: Color(0xFF0F2329),
    headerEnd: Color(0xFF1E1530),
    cardShadow: BoxShadow(color: Colors.transparent),
    litCardShadow: _neonGlow,
    floatingShadow: BoxShadow(
      color: Color(0x66000000),
      offset: Offset(0, 4),
      blurRadius: 13,
    ),
    navShadow: BoxShadow(color: Color(0x59B98CFF), blurRadius: 24),
  );

  BoxDecoration cardDecoration({bool lit = false}) => BoxDecoration(
    color: surface,
    borderRadius: BorderRadius.circular(12.0),
    border: Border.all(color: lit ? litCardBorder : cardBorder),
    boxShadow: [lit ? litCardShadow : cardShadow],
  );

  LinearGradient get headerGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [headerStart, headerEnd],
  );

  Border headerEdge({required bool scrolledUnder}) => Border(
    bottom: BorderSide(
      color: scrolledUnder ? scrolledUnderEdge : Colors.transparent,
    ),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    BoxShadow s(BoxShadow a, BoxShadow b) => BoxShadow.lerp(a, b, t)!;
    return AppColors(
      page: c(page, other.page),
      surface: c(surface, other.surface),
      raised: c(raised, other.raised),
      text: c(text, other.text),
      bodyText: c(bodyText, other.bodyText),
      secondaryText: c(secondaryText, other.secondaryText),
      mutedIcon: c(mutedIcon, other.mutedIcon),
      accent: c(accent, other.accent),
      onAccent: c(onAccent, other.onAccent),
      accentContainer: c(accentContainer, other.accentContainer),
      info: c(info, other.info),
      seriesTag: c(seriesTag, other.seriesTag),
      movieTag: c(movieTag, other.movieTag),
      destructive: c(destructive, other.destructive),
      outline: c(outline, other.outline),
      floatingOutline: c(floatingOutline, other.floatingOutline),
      cardBorder: c(cardBorder, other.cardBorder),
      litCardBorder: c(litCardBorder, other.litCardBorder),
      placeholder: c(placeholder, other.placeholder),
      skeletonBase: c(skeletonBase, other.skeletonBase),
      skeletonHighlight: c(skeletonHighlight, other.skeletonHighlight),
      scrolledUnderShadow: c(scrolledUnderShadow, other.scrolledUnderShadow),
      scrolledUnderEdge: c(scrolledUnderEdge, other.scrolledUnderEdge),
      headerStart: c(headerStart, other.headerStart),
      headerEnd: c(headerEnd, other.headerEnd),
      cardShadow: s(cardShadow, other.cardShadow),
      litCardShadow: s(litCardShadow, other.litCardShadow),
      floatingShadow: s(floatingShadow, other.floatingShadow),
      navShadow: s(navShadow, other.navShadow),
    );
  }
}

extension AppColorsOf on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}

class AppTheme {
  static SystemUiOverlayStyle _statusBarFor(Color background) {
    final isLightBackground =
        ThemeData.estimateBrightnessForColor(background) == Brightness.light;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isLightBackground
          ? Brightness.dark
          : Brightness.light,
      statusBarBrightness: isLightBackground
          ? Brightness.light
          : Brightness.dark,
    );
  }

  static const double floatingSideMargin = 6.0;
  static const double scrolledUnderElevation = 3.0;
  static const Color ratingStarColor = Colors.amber;

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment(-0.5, -3.0),
    end: Alignment(0.5, 3.0),
    colors: [
      Color(0xFF4acbde),
      Color(0xFF429ae0),
      Color(0xFF5488e6),
      Color(0xFF7d6dec),
    ],
    stops: [0.10, 0.40, 0.60, 0.9],
  );

  static ThemeData get lightTheme => _build(Brightness.light, AppColors.light);

  static ThemeData get darkTheme => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors colors) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.accent,
        brightness: brightness,
        primary: colors.accent,
        onPrimary: colors.onAccent,
        error: colors.destructive,
      ),
      scaffoldBackgroundColor: colors.page,
      extensions: [colors],
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: colors.page,
        foregroundColor: colors.text,
        elevation: 0,
        systemOverlayStyle: _statusBarFor(colors.page),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
          color: colors.text,
        ),
        headlineMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: colors.text,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: colors.bodyText,
        ),
        labelMedium: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: colors.secondaryText,
        ),
      ),
    );
  }

  // ─── Layout Constants ────────────────────────────────────────────

  static const double appBarBottomHeight = 80.0;
  static const EdgeInsets appBarBottomPadding = EdgeInsets.only(
    top: 28.0,
    bottom: 12.0,
  );
  static const double tabContainerHeight = 40.0;
  static const double tabContainerWidth = 250.0;
  static const EdgeInsets tabIndicatorPadding = EdgeInsets.all(4.0);
  static const double detailLogoHeight = 60.0;
  static const double detailLogoMaxWidthFactor =
      0.55; // fraction of screen width
  static const double backdropHeight = 300.0;
  static const double cardHeight = 88.0;
}

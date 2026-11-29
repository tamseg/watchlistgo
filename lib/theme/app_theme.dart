import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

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

  // ─── Floating Surfaces (nav bar, snackbar) ───────────────────────
  static const Color floatingSurfaceColor = Colors.white;
  static const Color floatingShadowColor = Color(0x1F000000);
  static const Color floatingOutlineColor = Color(0x0F000000);
  static const double floatingSideMargin = 24.0;

  // ─── Loading Skeletons ───────────────────────────────────────────
  static const Color skeletonBaseColor = Color(0xFFE6E6E9);
  static const Color skeletonHighlightColor = Color(0xFFF4F4F6);

  // ─── Semantic Colors ─────────────────────────────────────────────
  // Change these in one place to update the entire app.

  // Brand
  static const Color primaryColor = Colors.cyan;
  static const Color navActiveColor = Color(0xFF1E88E5);
  static const Color darkTextColor = Color(0xFF212121); // grey[900]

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

  // Backgrounds
  static const Color scaffoldColor = Colors.white;
  static const Color placeholderColor = Color(0xFFE0E0E0); // grey[300]
  static final Color tabTrackColor = Colors.grey[200]!;

  // Detail Pages
  static const Color ratingStarColor = Colors.amber;
  static const Color secondaryTextColor = Color(0xFF8E8E93); // grey[500]
  static const Color metaIconColor = Colors.grey;
  static const Color fallbackTitleColor = Colors.black;
  static const Color shadowColor = Color(0x0D000000);
  static const Color detailAppBarIconColor = Colors.white;

  // Pinned headers with content scrolled under them
  static const double scrolledUnderElevation = 3.0;
  static const Color scrolledUnderShadowColor = Color(0x66000000);

  // Backdrop Gradient
  static const Color backdropOverlayDark = Colors.black;
  static const Color backdropOverlayLight = Colors.white;

  // Episode Badge (Series Detail)
  static const Color episodeBadgeColor = Colors.blue;

  // ─── Theme Data ──────────────────────────────────────────────────

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(
          0xFF5edde0,
        ), // Using exact electric cyan for the seed
        primary: const Color(
          0xFF5edde0,
        ), // Using exact electric cyan for primary
      ),
      scaffoldBackgroundColor: scaffoldColor,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: scaffoldColor,
        elevation: 0,
        systemOverlayStyle: _statusBarFor(scaffoldColor),
      ),
      tabBarTheme: TabBarThemeData(
        indicator: tabPillDecoration,
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorColor: primaryColor,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: darkTextColor,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
      textTheme: TextTheme(
        headlineLarge: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
          color: darkTextColor,
        ),
        headlineMedium: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: darkTextColor,
        ),
        bodyMedium: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF616161),
        ),
        labelMedium: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: secondaryTextColor.withValues(alpha: 0.7),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(
          0xFF5edde0,
        ), // Using exact electric cyan for the seed
        primary: const Color(
          0xFF5edde0,
        ), // Using exact electric cyan for primary
      ),
      scaffoldBackgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: scaffoldColor,
        elevation: 0,
        systemOverlayStyle: _statusBarFor(
          const Color.fromARGB(255, 255, 255, 255),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        indicator: tabPillDecoration,
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorColor: primaryColor,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: darkTextColor,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
      textTheme: TextTheme(
        headlineLarge: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
          color: darkTextColor,
        ),
        headlineMedium: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: darkTextColor,
        ),
        bodyMedium: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF616161),
        ),
        labelMedium: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: secondaryTextColor.withValues(alpha: 0.7),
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

  // ─── Custom Decorations ──────────────────────────────────────────

  static const double tabBorderRadius = 4.0;

  static final BoxDecoration tabTrackDecoration = BoxDecoration(
    color: tabTrackColor,
    borderRadius: BorderRadius.circular(tabBorderRadius),
  );

  static final BoxDecoration tabPillDecoration = BoxDecoration(
    borderRadius: BorderRadius.circular(tabBorderRadius),
    color: primaryColor,
  );

  static final BoxShadow cardShadow = BoxShadow(
    color: Colors.black.withValues(alpha: 0.12),
    blurRadius: 8,
    spreadRadius: 1,
    offset: const Offset(0, 2),
  );

  static final BoxDecoration cardDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12.0),
    boxShadow: [cardShadow],
  );

  // ─── Text Styles ─────────────────────────────────────────────────

  static const TextStyle appBarTitleStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.5,
  );

  static const TextStyle watchlistPartStyle = TextStyle(
    color: darkTextColor,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle goPartStyle = TextStyle(
    color: primaryColor,
    fontWeight: FontWeight.bold,
  );

  // ─── Helper Methods ──────────────────────────────────────────────

  /// Builds the gradient overlay used on backdrop images in detail pages.
  static List<Color> get backdropGradientColors => [
    backdropOverlayDark.withValues(alpha: 0.2),
    Colors.transparent,
    Colors.transparent,
    backdropOverlayLight.withValues(alpha: 0.5),
    backdropOverlayLight,
  ];

  static const List<double> backdropGradientStops = [0.0, 0.1, 0.6, 0.85, 1.0];
}

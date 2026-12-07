import 'package:flutter/material.dart';

/// Cream paper, deep forest and a restrained clay accent — the flat, editorial
/// palette used across the approved Iwosan screen pack.
abstract final class AppColors {
  static const forest = Color(0xFF1E4D3B);
  static const forestDeep = Color(0xFF123326);
  static const forestSoft = Color(0xFFE7EFE9);
  static const sage = Color(0xFF7FA98F);
  static const sageLight = Color(0xFFC0D8C7);
  static const sageSoft = Color(0xFFEEF4EF);
  static const cream = Color(0xFFF7F3E8);
  static const paper = Color(0xFFFFFFFF);
  static const clay = Color(0xFFA0522F);
  static const claySoft = Color(0xFFF8E6D8);
  static const gold = Color(0xFFC9A227);
  static const goldSoft = Color(0xFFF7E9C9);
  static const ink = Color(0xFF1B2A22);
  static const body = Color(0xFF56665C);
  static const muted = Color(0xFF7B8A80);
  static const line = Color(0xFFE4DFD2);
  static const danger = Color(0xFFB3453C);
  static const dangerSoft = Color(0xFFFBEDEA);
  static const amber = Color(0xFF8A5C18);
  static const amberSoft = Color(0xFFFCF2DF);
  static const success = Color(0xFF2F7554);

  /// Luminous versions of the accents for large, low-opacity background
  /// washes. These stay soft even when the text-safe accents get deeper.
  static const glowSage = Color(0xFFA3C2AD);
  static const glowClay = Color(0xFFDCA07A);
  static const glowGold = Color(0xFFE9C47C);

  static const _moodTones = <Color>[
    Color(0xFFA95342),
    Color(0xFF94601F),
    Color(0xFF836728),
    Color(0xFF4B785D),
    Color(0xFF2F624C),
  ];

  /// A calm, non-clinical colour scale for the five-point daily controls.
  /// Every tone is dark enough for white text.
  static Color moodTone(int value) {
    final index = value < 1 ? 0 : (value > 5 ? 4 : value - 1);
    return _moodTones[index];
  }

  /// A soft wash of the same tone for ambient backgrounds. Kept light so the
  /// page still reads as cream, not as a colour-coded score.
  static Color moodGlow(int value) {
    return Color.lerp(moodTone(value), cream, 0.58)!;
  }
}

abstract final class AppGradients {
  /// Primary action surface. Kept flat to match the approved screen pack.
  static const button = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.forest, AppColors.forest],
  );

  /// Deep brand panel, retained for the wordmark and rare dark surfaces.
  static const forest = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.forest, AppColors.forestDeep],
  );

  /// A barely-there paper wash behind the app. The pack reads as one calm
  /// cream field, so the variation stays within a few points of lightness.
  static const screen = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF9F5EC), AppColors.cream],
  );
}

/// Shared timing and curves. Motion is always one-shot: nothing loops in the
/// background, and reduced-motion preferences collapse durations to zero.
abstract final class AppMotion {
  static const quick = Duration(milliseconds: 160);
  static const standard = Duration(milliseconds: 260);
  static const page = Duration(milliseconds: 380);
  static const slow = Duration(milliseconds: 720);

  static const ease = Curves.easeOutCubic;
  static const emphasize = Curves.easeOutBack;

  static bool reduced(BuildContext context) {
    return MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  }

  static Duration of(BuildContext context, Duration duration) {
    return reduced(context) ? Duration.zero : duration;
  }

  /// Delay for the nth item in a quiet page entrance. Capped so long pages do
  /// not keep the person waiting.
  static Duration stagger(int index, {int stepMs = 55, int maxSteps = 6}) {
    final step = index < 0 ? 0 : (index > maxSteps ? maxSteps : index);
    return Duration(milliseconds: step * stepMs);
  }
}

/// A quiet fade-and-rise used when a pushed screen enters.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.reduced(context)) return child;

    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.012, 0.018),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

abstract final class AppTheme {
  static const List<FontVariation> _displayVariations = [
    FontVariation('wght', 700),
  ];

  /// Screen headings follow the approved design pack: a tight, confident
  /// grotesque rather than an editorial serif.
  static TextStyle display(
    double size, {
    double height = 1.15,
    FontWeight weight = FontWeight.w700,
    double letterSpacing = -0.4,
    Color color = AppColors.ink,
  }) {
    return TextStyle(
      fontFamily: 'Manrope',
      fontSize: size,
      height: height,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: color,
      fontVariations: _displayVariations,
    );
  }

  /// Reserved for the wordmark, where the serif voice is part of the brand.
  static TextStyle brand(
    double size, {
    double height = 1,
    FontWeight weight = FontWeight.w600,
    double letterSpacing = -0.4,
    Color color = AppColors.ink,
  }) {
    return TextStyle(
      fontFamily: 'Fraunces',
      fontSize: size,
      height: height,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: color,
      fontVariations: const [
        FontVariation('wght', 600),
        FontVariation('opsz', 72),
      ],
    );
  }

  static TextStyle sans(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double height = 1.5,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: 'Manrope',
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Manrope',
    );

    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.forest,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.forest,
          onPrimary: AppColors.paper,
          primaryContainer: AppColors.forestSoft,
          onPrimaryContainer: AppColors.forestDeep,
          secondary: AppColors.clay,
          onSecondary: AppColors.paper,
          secondaryContainer: AppColors.claySoft,
          onSecondaryContainer: AppColors.ink,
          tertiary: AppColors.gold,
          surface: AppColors.paper,
          onSurface: AppColors.ink,
          error: AppColors.danger,
          onError: AppColors.paper,
          outline: AppColors.line,
          outlineVariant: AppColors.line,
          surfaceContainerHighest: AppColors.sageSoft,
        );

    final textTheme = TextTheme(
      displayLarge: display(48, height: 1.05, letterSpacing: -1.2),
      displayMedium: display(40, height: 1.08, letterSpacing: -0.9),
      displaySmall: display(32, height: 1.1, letterSpacing: -0.6),
      headlineLarge: display(28, height: 1.15, letterSpacing: -0.4),
      headlineMedium: display(24, height: 1.18, letterSpacing: -0.3),
      headlineSmall: display(21, height: 1.2, letterSpacing: -0.2),
      titleLarge: sans(
        20,
        weight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.2,
      ),
      titleMedium: sans(16, weight: FontWeight.w700, height: 1.35),
      titleSmall: sans(14, weight: FontWeight.w700, height: 1.3),
      bodyLarge: sans(16, height: 1.6),
      bodyMedium: sans(14.5, color: AppColors.body, height: 1.55),
      bodySmall: sans(12.5, color: AppColors.muted, height: 1.5),
      labelLarge: sans(15, weight: FontWeight.w700, height: 1.2),
      labelMedium: sans(
        12,
        weight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.2,
      ),
      labelSmall: sans(
        11,
        weight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 1.4,
      ),
    );

    return base.copyWith(
      colorScheme: scheme,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.iOS: AppPageTransitionsBuilder(),
          TargetPlatform.macOS: AppPageTransitionsBuilder(),
          TargetPlatform.windows: AppPageTransitionsBuilder(),
          TargetPlatform.linux: AppPageTransitionsBuilder(),
          TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
        },
      ),
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: textTheme,
      primaryTextTheme: textTheme.apply(
        bodyColor: AppColors.paper,
        displayColor: AppColors.paper,
      ),
      iconTheme: const IconThemeData(color: AppColors.body, size: 22),
      dividerColor: AppColors.line,
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.paper,
        hintStyle: sans(15, color: AppColors.muted),
        labelStyle: sans(14, color: AppColors.body),
        helperStyle: sans(12, color: AppColors.muted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.forest, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              backgroundColor: AppColors.forest,
              foregroundColor: AppColors.paper,
              disabledBackgroundColor: AppColors.line,
              disabledForegroundColor: AppColors.muted,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: sans(15, weight: FontWeight.w700),
              elevation: 0,
            ).copyWith(
              elevation: const WidgetStatePropertyAll(0),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.forest,
          textStyle: sans(14, weight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.forest;
          }
          return Colors.transparent;
        }),
        checkColor: const WidgetStatePropertyAll(AppColors.paper),
        side: const BorderSide(color: AppColors.line, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: AppColors.line,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: display(24, height: 1.1),
        contentTextStyle: sans(14.5, color: AppColors.body, height: 1.55),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.forestDeep,
        contentTextStyle: sans(13.5, color: AppColors.paper, height: 1.4),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        insetPadding: const EdgeInsets.all(18),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.forest,
        linearTrackColor: AppColors.line,
      ),
    );
  }
}

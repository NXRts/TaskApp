import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Modern Editorial Productivity × Premium Minimalism Design System
/// Inspired by Things 3, Linear, and Notion.
class AppTheme {
  // --- PALETTE TOKENS ---
  
  // Light Canvas (Warm paper / Editorial ivory)
  static const Color lightBg = Color(0xFFFBFBF9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFEAEAEC);
  static const Color lightBorderSubtle = Color(0xFFF1F1F3);
  static const Color lightTextPrimary = Color(0xFF18181B); // Zinc 900
  static const Color lightTextSecondary = Color(0xFF71717A); // Zinc 500
  static const Color lightTextMuted = Color(0xFFA1A1AA); // Zinc 400

  // Dark Canvas (Warm Obsidian / Linear Charcoal)
  static const Color darkBg = Color(0xFF0E0F12);
  static const Color darkSurface = Color(0xFF16181D);
  static const Color darkSurfaceElevated = Color(0xFF1E2128);
  static const Color darkBorder = Color(0xFF23262F);
  static const Color darkBorderSubtle = Color(0xFF1B1D23);
  static const Color darkTextPrimary = Color(0xFFF4F4F5); // Zinc 100
  static const Color darkTextSecondary = Color(0xFF9CA3AF); // Zinc 400
  static const Color darkTextMuted = Color(0xFF6B7280); // Zinc 500

  // Primary Editorial Accent (Deep Obsidian in light, Crisp Electric Cobalt in dark)
  static const Color lightAccent = Color(0xFF0F172A); // Slate 900
  static const Color darkAccent = Color(0xFF3B82F6); // Blue 500
  static const Color brandCobalt = Color(0xFF2563EB); // Royal Blue

  // Restrained Semantic Accents
  static const Color urgentRose = Color(0xFFE11D48); // Red/Rose 600
  static const Color warningOchre = Color(0xFFD97706); // Amber 600
  static const Color successSage = Color(0xFF059669); // Emerald 600
  static const Color infoSlate = Color(0xFF64748B); // Slate 500

  // --- SYSTEM UI OVERLAY ---

  static SystemUiOverlayStyle systemOverlayStyle(bool isDark) {
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: isDark ? darkSurface : lightSurface,
      systemNavigationBarDividerColor: isDark ? darkBorder : lightBorder,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
  }

  /// Returns the height obstructed at the bottom of the window by either
  /// the Android system navigation bar (3-button / gesture bar in edge-to-edge mode)
  /// or the on-screen soft keyboard (`viewInsets.bottom`), without double-counting.
  static double bottomSystemAndKeyboardInset(BuildContext context) {
    final mq = MediaQuery.of(context);
    final systemNavBottom = math.max(
      mq.padding.bottom,
      mq.viewPadding.bottom,
    );
    return math.max(mq.viewInsets.bottom, systemNavBottom);
  }

  /// Computes safe bottom padding for bottom sheets and bottom panels so interactive
  /// buttons never sit behind the phone's navigation bar or keyboard.
  static double bottomSheetSafePadding(
    BuildContext context, {
    double extra = 20,
  }) {
    return bottomSystemAndKeyboardInset(context) + extra;
  }

  static final Map<String, Timer> _snackBarDismissTimers = {};

  /// Displays a high-contrast editorial floating [SnackBar] with a guaranteed
  /// wall-clock auto-dismiss timer so Android accessibility services (`accessibleNavigation`)
  /// never cause a snackbar with an action button (e.g. "Urungkan") to stick indefinitely.
  static void showEditorialSnackBar(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
  }) {
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgCol = isDark ? darkSurfaceElevated : lightTextPrimary;
    final borderCol = isDark ? darkBorder : const Color(0xFF27272A);
    final actionBg = isDark
        ? darkAccent.withValues(alpha: 0.18)
        : Colors.white.withValues(alpha: 0.14);
    final actionTextCol = isDark ? const Color(0xFF60A5FA) : const Color(0xFF93C5FD);

    final timerKey = identityHashCode(messenger).toString();
    _snackBarDismissTimers.remove(timerKey)?.cancel();
    messenger.removeCurrentSnackBar();

    late final ScaffoldFeatureController<SnackBar, SnackBarClosedReason> controller;
    controller = messenger.showSnackBar(
      SnackBar(
        elevation: 6,
        backgroundColor: bgCol,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        duration: duration,
        dismissDirection: DismissDirection.horizontal,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: borderCol, width: 0.9),
        ),
        content: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  height: 1.35,
                ),
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(width: 10),
              Material(
                color: actionBg,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    _snackBarDismissTimers.remove(timerKey)?.cancel();
                    try {
                      controller.close();
                    } catch (_) {
                      messenger.hideCurrentSnackBar();
                    }
                    onAction();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    child: Text(
                      actionLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: actionTextCol,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    final timer = Timer(duration, () {
      _snackBarDismissTimers.remove(timerKey);
      try {
        controller.close();
      } catch (_) {}
    });
    _snackBarDismissTimers[timerKey] = timer;
    controller.closed.whenComplete(() {
      if (_snackBarDismissTimers[timerKey] == timer) {
        _snackBarDismissTimers.remove(timerKey)?.cancel();
      }
    });
  }

  // --- THEME DATA ---

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: lightBg,
    colorScheme: const ColorScheme.light(
      surface: lightSurface,
      primary: lightAccent,
      secondary: brandCobalt,
      onPrimary: Colors.white,
      onSurface: lightTextPrimary,
    ),
    dividerTheme: const DividerThemeData(
      color: lightBorder,
      thickness: 1,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: lightSurface,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: lightBorder, width: 1),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: lightBg,
      foregroundColor: lightTextPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: systemOverlayStyle(false),
      titleTextStyle: const TextStyle(
        color: lightTextPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: lightSurface,
      selectedItemColor: lightTextPrimary,
      unselectedItemColor: lightTextMuted,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: lightSurface,
      elevation: 0,
      height: 64,
      indicatorColor: lightBorderSubtle,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: lightTextPrimary,
          );
        }
        return const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: lightTextMuted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: lightTextPrimary, size: 22);
        }
        return const IconThemeData(color: lightTextMuted, size: 22);
      }),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: lightBorderSubtle,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: lightBorder, width: 0.8),
      ),
      labelStyle: const TextStyle(
        fontSize: 12,
        color: lightTextSecondary,
        fontWeight: FontWeight.w500,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: lightTextPrimary,
      contentTextStyle: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      ),
      actionTextColor: const Color(0xFF93C5FD),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: darkBg,
    colorScheme: const ColorScheme.dark(
      surface: darkSurface,
      primary: darkAccent,
      secondary: brandCobalt,
      onPrimary: Colors.white,
      onSurface: darkTextPrimary,
    ),
    dividerTheme: const DividerThemeData(
      color: darkBorder,
      thickness: 1,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: darkSurface,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: darkBorder, width: 1),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: darkBg,
      foregroundColor: darkTextPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: systemOverlayStyle(true),
      titleTextStyle: const TextStyle(
        color: darkTextPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: darkSurface,
      elevation: 0,
      height: 64,
      indicatorColor: darkSurfaceElevated,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: darkTextPrimary,
          );
        }
        return const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: darkTextMuted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: darkTextPrimary, size: 22);
        }
        return const IconThemeData(color: darkTextMuted, size: 22);
      }),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: darkSurfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: darkBorder, width: 0.8),
      ),
      labelStyle: const TextStyle(
        fontSize: 12,
        color: darkTextSecondary,
        fontWeight: FontWeight.w500,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: darkSurfaceElevated,
      contentTextStyle: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        color: darkTextPrimary,
      ),
      actionTextColor: const Color(0xFF60A5FA),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: darkBorder, width: 0.8),
      ),
    ),
  );
}

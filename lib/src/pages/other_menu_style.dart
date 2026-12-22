import 'package:flutter/material.dart';

/// Visual theme for screens opened from the Others dashboard menu.
class OtherMenuStyle {
  static const Color primary = Color(0xFFFF8C69);
  static const Color light = Color(0xFFFFF4E6);
  static const Color accent = Color(0xFFFFB347);
  static const Color dark = Color(0xFFE07B39);
  static const Color background = Color(0xFFFFFAF5);
  static const Color card = Color(0xFFFFF8F0);
  static const Color shadow = Color(0x20FF8C69);

  static Widget wrap(BuildContext context, Widget child) {
    final base = Theme.of(context);
    return Theme(
      data: base.copyWith(
        scaffoldBackgroundColor: background,
        primaryColor: primary,
        colorScheme:
            base.colorScheme.copyWith(primary: primary, secondary: accent),
        cardColor: card,
        canvasColor: background,
        dividerColor: accent.withOpacity(0.35),
        iconTheme: const IconThemeData(color: primary),
        appBarTheme: const AppBarTheme(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 2,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        textSelectionTheme: const TextSelectionThemeData(cursorColor: primary),
        listTileTheme: const ListTileThemeData(
          iconColor: primary,
          textColor: Color(0xFF3A332F),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: accent.withOpacity(0.45)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: accent.withOpacity(0.45)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primary, width: 1.8),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            elevation: 0,
            side: BorderSide.none,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            textStyle: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        progressIndicatorTheme:
            const ProgressIndicatorThemeData(color: primary),
        dialogTheme: DialogThemeData(
          backgroundColor: card,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          titleTextStyle: const TextStyle(
            color: dark,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
      child: child,
    );
  }
}

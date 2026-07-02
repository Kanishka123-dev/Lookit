

import 'package:flutter/material.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';


class AppTheme {
  AppTheme._();

  // ─────────────────────────────────────────────────────────────────────────
  // LIGHT
  // ─────────────────────────────────────────────────────────────────────────
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        primaryColor: AppColor.colorPrimary,
        scaffoldBackgroundColor: AppColor.colorWhite,
        colorScheme: const ColorScheme.light(
          primary: AppColor.colorPrimary,
          secondary: AppColor.colorsecondPrimary,
          surface: AppColor.colorWhite,
          background: AppColor.colorWhite,
          onPrimary: AppColor.colorWhite,
          onSurface: AppColor.colorTextDark,
        ),

        // ── AppBar ──────────────────────────────────────────────────────────
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColor.colorWhite,
          foregroundColor: AppColor.colorTextDark,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColor.colorTextDark),
          titleTextStyle: TextStyle(
            color: AppColor.appbartitlecolor, // your purple title
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        // ── Text ────────────────────────────────────────────────────────────
        // titleLarge   → page/section titles
        // titleMedium  → card titles
        // titleSmall   → small headings
        // bodyLarge    → primary body / subtitle
        // bodyMedium   → secondary subtitle
        // bodySmall    → captions / hints
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            color: AppColor.colorTextDark, // 0xFF2C2C2C
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          titleMedium: TextStyle(
            color: AppColor.colorTextMedium, // 0xFF4A4A4A
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          titleSmall: TextStyle(
            color: AppColor.colorTextNormal, // 0xFF575757
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          bodyLarge: TextStyle(
            color: AppColor.colorTextNormal, // 0xFF575757  ← subtitle
            fontSize: 14,
          ),
          bodyMedium: TextStyle(
            color: AppColor.colorTextLight, // 0xFF535460  ← secondary subtitle
            fontSize: 13,
          ),
          bodySmall: TextStyle(
            color: AppColor.colorAppHint, // 0xFF8D8C8C  ← hint/caption
            fontSize: 12,
          ),
          labelLarge: TextStyle(
            color: AppColor.colorPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),

        // ── Divider ─────────────────────────────────────────────────────────
        dividerColor: AppColor.colorGrayLight,

        // ── Icon ────────────────────────────────────────────────────────────
        iconTheme: const IconThemeData(color: AppColor.colorTextDark),

        // ── Checkbox ────────────────────────────────────────────────────────
        checkboxTheme: CheckboxThemeData(
          fillColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected))
              return AppColor.colorPrimary;
            return AppColor.colorWhite;
          }),
          checkColor: MaterialStateProperty.all(AppColor.colorWhite),
        ),

        // ── Radio ───────────────────────────────────────────────────────────
        radioTheme: RadioThemeData(
          fillColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected))
              return AppColor.colorPrimary;
            return AppColor.colorGray;
          }),
        ),
      );

  // ─────────────────────────────────────────────────────────────────────────
  // DARK
  // ─────────────────────────────────────────────────────────────────────────
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        primaryColor: AppColor.colorPrimary,
        scaffoldBackgroundColor: AppColor.colorLightBlack, // 0xFF141414
        colorScheme: const ColorScheme.dark(
          primary: AppColor.colorPrimary,
          secondary: AppColor.colorsecondPrimary,
          surface: AppColor.colorLightBlack,
          background: AppColor.colorLightBlack,
          onPrimary: AppColor.colorWhite,
          onSurface: AppColor.colorWhite,
        ),

        // ── AppBar ──────────────────────────────────────────────────────────
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColor.colorLightBlack,
          foregroundColor: AppColor.colorWhite,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColor.colorWhite),
          titleTextStyle: TextStyle(
            color: AppColor.colorViolet, // 0xFFAE79FB — your purple in dark
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        // ── Text ────────────────────────────────────────────────────────────
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            color: AppColor.colorWhite, // pure white titles
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          titleMedium: TextStyle(
            color: AppColor.silverLight, // 0xFFF5F5F5
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          titleSmall: TextStyle(
            color: AppColor.silverLight,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          bodyLarge: TextStyle(
            color: AppColor.lightblack, // 0xFFE1E1E1 ← subtitle dark
            fontSize: 14,
          ),
          bodyMedium: TextStyle(
            color: AppColor.silver, // 0xFFC5C5C5 ← secondary subtitle
            fontSize: 13,
          ),
          bodySmall: TextStyle(
            color: AppColor.silverLight, // 0xFF858585 ← hint/caption
            fontSize: 12,
          ),
          labelLarge: TextStyle(
            color: AppColor.colorViolet,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),

        // ── Divider ─────────────────────────────────────────────────────────
        dividerColor: AppColor.colorGrayDark,

        // ── Icon ────────────────────────────────────────────────────────────
        iconTheme: const IconThemeData(color: AppColor.colorWhite),

        // ── Checkbox ────────────────────────────────────────────────────────
        checkboxTheme: CheckboxThemeData(
          fillColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected))
              return AppColor.colorPrimary;
            return AppColor.colorGrayDark;
          }),
          checkColor: MaterialStateProperty.all(AppColor.colorWhite),
        ),

        // ── Radio ───────────────────────────────────────────────────────────
        radioTheme: RadioThemeData(
          fillColor: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected))
              return AppColor.colorPrimary;
            return AppColor.colorGray;
          }),
        ),
      );
}

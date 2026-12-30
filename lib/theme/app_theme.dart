import 'package:flutter/material.dart';

/// Original brand constants. Kept so existing screens still compile.
class AppColors {
  static const forest = Color(0xFF0B4F3A);
  static const accent = Color(0xFF1FA06E);
  static const mint = Color(0xFFE6F5EE);
  static const mintLight = Color(0xFFF4FBF8);
  static const field = Color(0xFFF6F8F7);
  static const border = Color(0xFFE3E8E5);
  static const ink = Color(0xFF14201B);
  static const muted = Color(0xFF6B7772);
}

/// Theme-aware colors. Use them as `context.c.ink`, `context.c.surface`, ...
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bg,
    required this.surface,
    required this.field,
    required this.border,
    required this.ink,
    required this.muted,
    required this.brand,
    required this.onBrand,
    required this.brandSoft,
  });

  final Color bg; // page background
  final Color surface; // cards, sheets
  final Color field; // input fill
  final Color border;
  final Color ink; // main text
  final Color muted; // secondary text
  final Color brand; // buttons, links, active icons
  final Color onBrand; // text/icons on top of brand
  final Color brandSoft; // soft green chips and highlights

  static const light = AppPalette(
    bg: Color(0xFFF4FBF8),
    surface: Colors.white,
    field: Color(0xFFF6F8F7),
    border: Color(0xFFE3E8E5),
    ink: Color(0xFF14201B),
    muted: Color(0xFF6B7772),
    brand: Color(0xFF0B4F3A),
    onBrand: Colors.white,
    brandSoft: Color(0xFFE6F5EE),
  );

  static const dark = AppPalette(
    bg: Color(0xFF0A100E),
    surface: Color(0xFF121A17),
    field: Color(0xFF18221E),
    border: Color(0xFF26332D),
    ink: Color(0xFFE6EEEA),
    muted: Color(0xFF93A39B),
    brand: Color(0xFF3DD598),
    onBrand: Color(0xFF06231A),
    brandSoft: Color(0xFF16352A),
  );

  @override
  AppPalette copyWith({
    Color? bg,
    Color? surface,
    Color? field,
    Color? border,
    Color? ink,
    Color? muted,
    Color? brand,
    Color? onBrand,
    Color? brandSoft,
  }) =>
      AppPalette(
        bg: bg ?? this.bg,
        surface: surface ?? this.surface,
        field: field ?? this.field,
        border: border ?? this.border,
        ink: ink ?? this.ink,
        muted: muted ?? this.muted,
        brand: brand ?? this.brand,
        onBrand: onBrand ?? this.onBrand,
        brandSoft: brandSoft ?? this.brandSoft,
      );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      field: Color.lerp(field, other.field, t)!,
      border: Color.lerp(border, other.border, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get c => Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

class AppTheme {
  static OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c, width: w),
      );

  static ThemeData get light => _build(
        ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.forest,
            primary: AppColors.forest,
            surface: Colors.white,
          ),
          scaffoldBackgroundColor: AppColors.mintLight,
        ),
        AppPalette.light,
        dark: false,
      );

  static ThemeData get dark => _build(
        ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.forest,
            brightness: Brightness.dark,
            primary: AppPalette.dark.brand,
            onPrimary: AppPalette.dark.onBrand,
            surface: AppPalette.dark.surface,
          ),
          scaffoldBackgroundColor: AppPalette.dark.bg,
        ),
        AppPalette.dark,
        dark: true,
      );

  static ThemeData _build(ThemeData base, AppPalette p, {required bool dark}) {
    final errorColor = dark ? const Color(0xFFFF8A80) : const Color(0xFFD9534F);
    return base.copyWith(
      extensions: [p],
      textTheme: base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink),
      appBarTheme: dark
          ? AppBarTheme(
              backgroundColor: p.bg,
              surfaceTintColor: Colors.transparent,
              foregroundColor: p.ink,
              elevation: 0,
            )
          : base.appBarTheme,
      bottomSheetTheme: dark
          ? BottomSheetThemeData(
              backgroundColor: p.surface,
              surfaceTintColor: Colors.transparent,
            )
          : base.bottomSheetTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.field,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        hintStyle: TextStyle(
            color: dark ? p.muted : const Color(0xFF8C9791), fontSize: 15),
        border: _border(p.border),
        enabledBorder: _border(p.border),
        focusedBorder: _border(p.brand, 1.5),
        errorBorder: _border(errorColor),
        focusedErrorBorder: _border(errorColor, 1.5),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.brand,
          foregroundColor: p.onBrand,
          disabledBackgroundColor: p.brand,
          disabledForegroundColor: p.onBrand,
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          minimumSize: const Size.fromHeight(54),
          side: BorderSide(color: p.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.brandSoft,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: s.contains(WidgetState.selected) ? p.brand : p.muted,
            )),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
              color: s.contains(WidgetState.selected) ? p.brand : p.muted,
            )),
      ),
    );
  }
}
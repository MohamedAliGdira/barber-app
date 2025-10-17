import 'package:flutter/material.dart';

@immutable
class AppGradient extends ThemeExtension<AppGradient> {
  final LinearGradient background;

  const AppGradient({required this.background});

  @override
  AppGradient copyWith({LinearGradient? background}) {
    return AppGradient(background: background ?? this.background);
  }

  @override
  AppGradient lerp(ThemeExtension<AppGradient>? other, double t) {
    if (other is! AppGradient) return this;
    return AppGradient(
      background: LinearGradient.lerp(background, other.background, t)!,
    );
  }
}

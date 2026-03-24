import 'package:flutter/material.dart';

/// WCAG 2.1 contrast ratio: (L_lighter + 0.05) / (L_darker + 0.05)
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

/// Linearly steps candidate toward white or black (whichever is achievable)
/// until contrast ratio >= minRatio. Returns original if already compliant.
///
/// Tries the direction that is geometrically reachable first:
/// - If background is very light (luminance >= 0.5), candidate must go toward
///   black to become darker.
/// - If background is very dark (luminance < 0.18), candidate must go toward
///   white to become lighter.
/// - Otherwise tries both directions and picks whichever converges first.
Color enforceMinContrast(
  Color candidate,
  Color background, {
  double minRatio = 3.0,
  int maxSteps = 50,
}) {
  if (contrastRatio(candidate, background) >= minRatio) return candidate;

  // Try toward black
  final darkResult = _stepToward(candidate, background, Colors.black, minRatio, maxSteps);
  // Try toward white
  final lightResult = _stepToward(candidate, background, Colors.white, minRatio, maxSteps);

  final darkRatio = contrastRatio(darkResult, background);
  final lightRatio = contrastRatio(lightResult, background);

  // Return whichever achieves the required ratio; prefer darker if both achieve it
  if (darkRatio >= minRatio) return darkResult;
  if (lightRatio >= minRatio) return lightResult;

  // Neither fully achieved it — return the one with better ratio
  return darkRatio >= lightRatio ? darkResult : lightResult;
}

Color _stepToward(Color current, Color background, Color target, double minRatio, int maxSteps) {
  for (int i = 0; i < maxSteps; i++) {
    current = Color.lerp(current, target, 0.1)!;
    if (contrastRatio(current, background) >= minRatio) return current;
  }
  return current;
}

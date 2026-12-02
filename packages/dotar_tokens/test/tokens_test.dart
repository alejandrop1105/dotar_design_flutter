import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The tokens hold the values the menu drew before they existed (PLAN.md §3),
/// so moving the menu onto them changes nothing on screen.
void main() {
  test('colors', () {
    expect(DotarColors.brandDefault, const Color(0xFF18549C));
    expect(DotarColors.surfaceDeep, const Color(0xFF1E1E2C));
    expect(DotarColors.gradientWarm, const Color(0xFF4A2010));
    expect(DotarColors.gradientCool, const Color(0xFF102030));
    expect(DotarColors.orbAccent, const Color(0xFF6C3BDB));
    expect(DotarColors.danger, Colors.redAccent);
    expect(DotarColors.darkModeAccent, Colors.amber);
    expect(DotarColors.onDark, Colors.white);
    expect(DotarColors.onDarkHigh, Colors.white70);
    expect(DotarColors.onDarkMuted, Colors.white54);
    expect(DotarColors.onDarkSubtle, Colors.white38);
    expect(DotarColors.onDarkFaint, Colors.white24);
    expect(DotarColors.avatarPlaceholder, Colors.grey.shade800);
  });

  test('opacities', () {
    expect(DotarOpacity.backdropOverlay, 0.15);
    expect(DotarOpacity.danger, 0.7);
    expect(DotarOpacity.selectedFill, 0.2);
    expect(DotarOpacity.selectedBorder, 0.6);
    expect(DotarOpacity.brandLightMix, 0.2);
    expect(DotarOpacity.darkModeTrack, 0.3);
  });

  test('typography', () {
    expect(DotarTypography.family, 'PlusJakartaSans');
    expect(DotarTypography.micro, 10);
    expect(DotarTypography.tiny, 11);
    expect(DotarTypography.caption, 12);
    expect(DotarTypography.body, 16);
    expect(DotarTypography.title, 18);
    expect(DotarTypography.display, 20);
  });

  test('spacing and sizes', () {
    expect(DotarSpacing.xxs, 4);
    expect(DotarSpacing.xs, 6);
    expect(DotarSpacing.sm, 8);
    expect(DotarSpacing.md, 10);
    expect(DotarSpacing.lg, 12);
    expect(DotarSpacing.xl, 16);
    expect(DotarSpacing.xxl, 24);
    expect(DotarSpacing.gap, 50);
    expect(DotarSizes.menuWidth, 240);
    expect(DotarSizes.avatar, 60);
    expect(DotarSizes.avatarBorder, 3);
    expect(DotarSizes.iconSmall, 18);
    expect(DotarSizes.icon, 28);
  });

  test('shape', () {
    expect(DotarRadii.selection, 12);
    expect(DotarRadii.shell, 30);
  });

  test('motion', () {
    expect(DotarMotion.menuToggle, const Duration(milliseconds: 300));
    expect(DotarMotion.menuToggleCurve, Curves.easeInOut);
    expect(DotarMotion.selection, const Duration(milliseconds: 300));
    expect(DotarMotion.backdropLoop, const Duration(seconds: 3));
    expect(DotarMotion.backdropBlur, 25);
  });

  test('shell geometry', () {
    expect(DotarShell.slide, 250);
    expect(DotarShell.lift, 30);
    expect(DotarShell.scale, 0.85);
    expect(DotarShell.rotation, 0.1745);
  });

  test('swipe to close the shell', () {
    expect(DotarShell.swipeCloseFraction, 0.5);
    expect(DotarShell.swipeCloseVelocity, 365);
  });

  test('bottom bars', () {
    expect(DotarColors.barShadow, const Color(0x1A0F172A));
    expect(DotarOpacity.inactive, 0.5);
    expect(DotarOpacity.actionShadow, 0.35);
    expect(DotarTypography.labelTracking, 1.0);
    expect(DotarSizes.curvedBar, 65);
    expect(DotarSizes.pillBar, 64);
    expect(DotarSizes.barIcon, 26);
    expect(DotarSizes.barAction, 56);
    expect(DotarRadii.pill, 999);
    expect(DotarMotion.barSelection, const Duration(milliseconds: 300));
    expect(DotarMotion.barSelectionCurve, Curves.easeOut);
    expect(DotarOpacity.softFill, 0.1);
    expect(DotarSpacing.barBottom, 14);
    expect(DotarElevation.barBlur, 30);
    expect(DotarElevation.barOffset, 10);
    expect(DotarElevation.actionBlur, 20);
    expect(DotarElevation.actionOffset, 8);
  });

  test('animated numbers', () {
    expect(DotarMotion.numberChange, const Duration(milliseconds: 400));
    expect(DotarMotion.numberChangeCurve, Curves.easeOutCubic);
    expect(DotarSizes.perCentimeter, closeTo(37.8, 0.01));
  });
}

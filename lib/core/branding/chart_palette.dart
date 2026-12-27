import 'package:flutter/material.dart';

/// The series colours after the brand's primary, shared by every brand
/// (mbe-ui#505): Material hues without red (alerts, falling figures) or green
/// (success).
///
/// The hues and their order were searched, not picked by eye: with either
/// brand's primary first, every two of the ten colours differ by an OKLab ΔE
/// of 12 or more, and any two that can be neighbours in a donut, the last
/// slice and the first included, by 11 or more under simulated protanopia and
/// deuteranopia (8 is the usual target). Changing one colour, or the order,
/// means checking them all again.
class ChartPalette {
  const ChartPalette._();

  static List<Color> of(Brightness brightness) =>
      brightness == Brightness.light ? light : dark;

  static const light = [
    Color(0xFF5E35B1), // violet
    Color(0xFFA1887F), // light brown
    Color(0xFFAB47BC), // purple
    Color(0xFF26C6DA), // light cyan
    Color(0xFF00838F), // cyan
    Color(0xFFB39DDB), // light violet
    Color(0xFF6D4C41), // brown
    Color(0xFF1E88E5), // blue
    Color(0xFFF06292), // pink
  ];

  static const dark = [
    Color(0xFF7986CB), // indigo
    Color(0xFFEF6C00), // orange
    Color(0xFF00ACC1), // cyan
    Color(0xFFAB47BC), // purple
    Color(0xFFA1887F), // brown
    Color(0xFF1565C0), // blue
    Color(0xFFF06292), // pink
    Color(0xFFFFF176), // yellow
    Color(0xFF546E7A), // blue grey
  ];
}

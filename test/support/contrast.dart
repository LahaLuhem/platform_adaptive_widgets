import 'dart:math';
import 'dart:ui' show Color;

/// WCAG's contrast ratio, 1 at its lowest.
double contrastBetween(Color colour, Color otherColour) {
  final (luminance, otherLuminance) = (colour.computeLuminance(), otherColour.computeLuminance());

  return (max(luminance, otherLuminance) + 0.05) / (min(luminance, otherLuminance) + 0.05);
}

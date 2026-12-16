import 'package:flutter/material.dart';

class WeatherCondition {
  const WeatherCondition(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Converts a WMO weather code (a number from the API) into text + icon.
WeatherCondition conditionFor(int code) {
  if (code == 0) return const WeatherCondition('Clear sky', Icons.wb_sunny);
  if (code <= 2) {
    return const WeatherCondition('Partly cloudy', Icons.wb_cloudy);
  }
  if (code == 3) return const WeatherCondition('Overcast', Icons.cloud);
  if (code == 45 || code == 48) {
    return const WeatherCondition('Fog', Icons.blur_on);
  }
  if (code >= 51 && code <= 57) {
    return const WeatherCondition('Drizzle', Icons.grain);
  }
  if (code >= 61 && code <= 67) {
    return const WeatherCondition('Rain', Icons.umbrella);
  }
  if (code >= 71 && code <= 77) {
    return const WeatherCondition('Snow', Icons.ac_unit);
  }
  if (code >= 80 && code <= 82) {
    return const WeatherCondition('Rain showers', Icons.water_drop);
  }
  if (code == 85 || code == 86) {
    return const WeatherCondition('Snow showers', Icons.ac_unit);
  }
  if (code >= 95) {
    return const WeatherCondition('Thunderstorm', Icons.thunderstorm);
  }
  return const WeatherCondition('Unknown', Icons.help_outline);
}

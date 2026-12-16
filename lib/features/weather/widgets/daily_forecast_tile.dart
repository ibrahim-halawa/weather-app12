import 'package:flutter/material.dart';

import '../models/weather_data.dart';
import '../weather_codes.dart';

/// One row of the 7 day forecast.
class DailyForecastTile extends StatelessWidget {
  const DailyForecastTile({
    super.key,
    required this.forecast,
    required this.isToday,
  });

  final DailyForecast forecast;
  final bool isToday;

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final condition = conditionFor(forecast.weatherCode);
    final dayName = isToday ? 'Today' : _weekdays[forecast.date.weekday - 1];

    return ListTile(
      leading: Icon(
        condition.icon,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text(dayName),
      subtitle: Text(condition.label),
      trailing: Text(
        '${forecast.maxTemp.round()}° / ${forecast.minTemp.round()}°',
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}

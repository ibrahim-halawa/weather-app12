import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error_message.dart';
import '../../core/widgets/error_view.dart';
import 'models/weather_data.dart';
import 'weather_codes.dart';
import 'weather_providers.dart';
import 'widgets/daily_forecast_tile.dart';
import 'widgets/metric_tile.dart';

/// Shows the weather for one city. The city data arrives through the route.
class CityDetailPage extends ConsumerWidget {
  const CityDetailPage({
    super.key,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.country = '',
  });

  final String name;
  final double latitude;
  final double longitude;
  final String country;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coordinates = (lat: latitude, lon: longitude);
    final weather = ref.watch(weatherProvider(coordinates));

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: weather.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => ErrorView(
          message: friendlyError(error),
          onRetry: () => ref.invalidate(weatherProvider(coordinates)),
        ),
        data: (data) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(weatherProvider(coordinates));
            try {
              await ref.read(weatherProvider(coordinates).future);
            } catch (_) {
              // The error screen above shows the message.
            }
          },
          child: _WeatherContent(data: data, country: country),
        ),
      ),
    );
  }
}

class _WeatherContent extends StatelessWidget {
  const _WeatherContent({required this.data, required this.country});

  final WeatherData data;
  final String country;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final condition = conditionFor(data.weatherCode);

    return ListView(
      // Lets pull-to-refresh work even when the content is short.
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(condition.icon, size: 72, color: theme.colorScheme.primary),
                const SizedBox(height: 8),
                Text(
                  '${data.temperature.round()}°C',
                  style: theme.textTheme.displayLarge,
                ),
                Text(condition.label, style: theme.textTheme.titleMedium),
                if (country.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(country, style: theme.textTheme.bodyMedium),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: MetricTile(
                icon: Icons.thermostat,
                label: 'Feels like',
                value: '${data.feelsLike.round()}°C',
              ),
            ),
            Expanded(
              child: MetricTile(
                icon: Icons.water_drop_outlined,
                label: 'Humidity',
                value: '${data.humidity}%',
              ),
            ),
            Expanded(
              child: MetricTile(
                icon: Icons.air,
                label: 'Wind',
                value: '${data.windSpeed.round()} km/h',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('7-day forecast', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < data.daily.length; i++)
                DailyForecastTile(forecast: data.daily[i], isToday: i == 0),
            ],
          ),
        ),
      ],
    );
  }
}

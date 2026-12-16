import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/city.dart';
import 'models/weather_data.dart';
import 'weather_api.dart';

/// Latitude + longitude pair used to ask for a place's weather.
typedef Coordinates = ({double lat, double lon});

final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
});

final weatherApiProvider = Provider<WeatherApi>((ref) {
  return WeatherApi(ref.watch(dioProvider));
});

/// The text currently typed in the search box.
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

/// Search results for the typed text.
/// Rebuilds on every keystroke, but waits 400 ms first (debounce) so we
/// don't send a request for every single letter.
final citySearchProvider = FutureProvider.autoDispose<List<City>>((ref) async {
  final query = ref.watch(searchQueryProvider).trim();
  if (query.length < 2) return [];

  var cancelled = false;
  ref.onDispose(() => cancelled = true);

  await Future<void>.delayed(const Duration(milliseconds: 400));
  if (cancelled) return [];

  return ref.read(weatherApiProvider).searchCities(query);
});

/// Weather for one place. One cached result per coordinates pair.
final weatherProvider =
    FutureProvider.autoDispose.family<WeatherData, Coordinates>((
  ref,
  coordinates,
) {
  return ref
      .read(weatherApiProvider)
      .fetchWeather(coordinates.lat, coordinates.lon);
});

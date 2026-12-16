import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/error_message.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/message_view.dart';
import '../onboarding/user_name_provider.dart';
import 'models/city.dart';
import 'weather_providers.dart';

/// Search for a city, then tap a result to see its weather.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    // Keep the text if the user comes back to this tab.
    _controller = TextEditingController(text: ref.read(searchQueryProvider));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    ref.read(searchQueryProvider.notifier).set(value);
    setState(() {}); // refreshes the clear button
  }

  void _clear() {
    _controller.clear();
    _onChanged('');
  }

  /// Builds the route for a city. The data travels inside the URL.
  String _cityLocation(City city) {
    final name = Uri.encodeComponent(city.name);
    final country = Uri.encodeQueryComponent(city.country);
    return '/city/$name?lat=${city.latitude}&lon=${city.longitude}'
        '&country=$country';
  }

  Widget _buildResults(String query, AsyncValue<List<City>> results) {
    if (query.length < 2) {
      return const MessageView(
        icon: Icons.search,
        message: 'Type at least 2 letters to search for a city.',
      );
    }

    return results.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => ErrorView(
        message: friendlyError(error),
        onRetry: () => ref.invalidate(citySearchProvider),
      ),
      data: (cities) {
        if (cities.isEmpty) {
          return MessageView(
            icon: Icons.location_off_outlined,
            message: 'No cities found for "$query". Try another spelling.',
          );
        }
        return ListView.separated(
          itemCount: cities.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final city = cities[index];
            return ListTile(
              leading: const Icon(Icons.location_city),
              title: Text(city.name),
              subtitle: Text(city.subtitle),
              onTap: () => context.push(_cityLocation(city)),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = ref.watch(userNameProvider) ?? '';
    final query = ref.watch(searchQueryProvider).trim();
    final results = ref.watch(citySearchProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Now'),
        actions: [
          IconButton(
            tooltip: 'Change name',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(userNameProvider.notifier).clear(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hello, $name', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'Search for a city to see its forecast.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              onChanged: _onChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search city',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.clear),
                        onPressed: _clear,
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(child: _buildResults(query, results)),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _pageSizes = [10, 20, 50];
  static const _natCodes = ['us', 'gb', 'fr', 'de', 'es', 'dk', 'au', 'br'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, settings) {
          final cubit = context.read<SettingsCubit>();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Dark mode'),
                subtitle: const Text('Use dark theme across the app'),
                value: settings.darkMode,
                onChanged: (value) => cubit.setDarkMode(value),
              ),
              const Divider(height: 32),
              Text(
                'People per page',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final size in _pageSizes)
                    ChoiceChip(
                      label: Text('$size'),
                      selected: settings.pageSize == size,
                      onSelected: (selected) {
                        if (selected && settings.pageSize != size) {
                          cubit.setPageSize(size);
                        }
                      },
                    ),
                ],
              ),
              const Divider(height: 32),
              Text(
                'Nationalities',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                settings.nationalities.isEmpty
                    ? 'All nationalities included'
                    : 'Selected: ${settings.nationalities.map((c) => c.toUpperCase()).join(', ')}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final code in _natCodes)
                    FilterChip(
                      label: Text(code.toUpperCase()),
                      selected: settings.nationalities.contains(code),
                      onSelected: (_) => cubit.toggleNationality(code),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await cubit.reset();
                    if (context.mounted) {
                      context.read<PeopleCubit>().load();
                    }
                  },
                  icon: const Icon(Icons.restore),
                  label: const Text('Reset'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

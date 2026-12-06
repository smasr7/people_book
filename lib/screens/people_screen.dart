import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/people_cubit.dart';
import '../widgets/person_tile.dart';
import 'person_details_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('People'),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text('Favourites'),
          ),
          TextButton(
            onPressed: () {},
            child: const Text('Settings'),
          ),
        ],
      ),
      body: BlocBuilder<PeopleCubit, PeopleState>(
        builder: (context, state) {
          return switch (state) {
            PeopleLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            PeopleError(:final message) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(message, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => context.read<PeopleCubit>().load(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            PeopleLoaded(:final people, :final loadingMore) => RefreshIndicator(
                onRefresh: () => context.read<PeopleCubit>().refresh(),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: people.length + 1,
                  separatorBuilder: (_, index) => index < people.length - 1
                      ? const Divider(height: 1)
                      : const SizedBox.shrink(),
                  itemBuilder: (context, index) {
                    if (index == people.length) {
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: OutlinedButton(
                          onPressed: loadingMore
                              ? null
                              : () => context.read<PeopleCubit>().loadMore(),
                          child: loadingMore
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text('Load more (${people.length} shown)'),
                        ),
                      );
                    }

                    final person = people[index];
                    return PersonTile(
                      person: person,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => PersonDetailsScreen(person: person),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          };
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../widgets/note_dialog.dart';
import '../widgets/person_tile.dart';
import 'person_details_screen.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final state = context.read<FavouritesCubit>().state;
    if (state is FavouritesLoaded && state.query.isNotEmpty) {
      _searchController.text = state.query;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) {
        final count = state is FavouritesLoaded ? state.count : 0;
        return Scaffold(
          appBar: AppBar(title: Text('Favourites ($count)')),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {});
                    context.read<FavouritesCubit>().search(value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Search by first or last name',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                              context.read<FavouritesCubit>().search('');
                            },
                          )
                        : null,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              Expanded(
                child: switch (state) {
                  FavouritesLoading() => const Center(
                      child: CircularProgressIndicator(),
                    ),
                  FavouritesLoaded(:final people, :final query) => people
                          .isEmpty
                      ? Center(
                          child: Text(
                            query.trim().isEmpty
                                ? 'No favourites saved yet.'
                                : 'No favourites match "$query".',
                          ),
                        )
                      : ListView.separated(
                          itemCount: people.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final person = people[index];
                            return Dismissible(
                              key: ValueKey(person.uuid),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: Theme.of(context).colorScheme.error,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: Icon(
                                  Icons.delete_outline,
                                  color: Theme.of(context).colorScheme.onError,
                                ),
                              ),
                              onDismissed: (_) {
                                context
                                    .read<FavouritesCubit>()
                                    .remove(person.uuid);
                              },
                              child: PersonTile(
                                person: person,
                                showNote: true,
                                trailing: IconButton(
                                  tooltip: 'Edit note',
                                  icon: const Icon(Icons.edit_note),
                                  onPressed: () =>
                                      showNoteDialog(context, person),
                                ),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          PersonDetailsScreen(person: person),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

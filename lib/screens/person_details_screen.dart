import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import '../widgets/note_dialog.dart';

class PersonDetailsScreen extends StatelessWidget {
  const PersonDetailsScreen({super.key, required this.person});

  final Person person;

  String _formatBirthday(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, favState) {
        var isFav = false;
        Person current = person;

        if (favState is FavouritesLoaded) {
          isFav = favState.uuids.contains(person.uuid);
          for (final p in favState.people) {
            if (p.uuid == person.uuid) {
              current = p;
              break;
            }
          }
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(current.fullName),
            actions: [
              IconButton(
                tooltip: isFav ? 'Remove favourite' : 'Add favourite',
                icon: Icon(
                  isFav ? Icons.star : Icons.star_border,
                  color: isFav ? Colors.amber.shade700 : null,
                ),
                onPressed: () =>
                    context.read<FavouritesCubit>().toggle(current),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: ClipOval(
                  child: Image.network(
                    current.picture,
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 120,
                      height: 120,
                      color:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                      alignment: Alignment.center,
                      child: const Icon(Icons.person_outline, size: 56),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                current.fullName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.email_outlined),
                title: const Text('Email'),
                subtitle: Text(current.email),
              ),
              ListTile(
                leading: const Icon(Icons.phone_outlined),
                title: const Text('Phone'),
                subtitle: Text(current.phone),
              ),
              ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: const Text('Address'),
                subtitle: Text(
                  '${current.city}, ${current.postcode}, ${current.country} (${current.nat})',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.cake_outlined),
                title: const Text('Birthday'),
                subtitle: Text(
                  '${_formatBirthday(current.birthday)} (age ${current.age})',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.map_outlined),
                title: const Text('Coordinates'),
                subtitle: Text('${current.latitude}, ${current.longitude}'),
              ),
              if (current.idValue != null && current.idValue!.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('ID'),
                  subtitle: Text(current.idValue!),
                ),
              if (isFav)
                ListTile(
                  leading: const Icon(Icons.sticky_note_2_outlined),
                  title: const Text('Note'),
                  subtitle: Text(
                    (current.note != null && current.note!.isNotEmpty)
                        ? current.note!
                        : 'Tap to add a note',
                  ),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => showNoteDialog(context, current),
                ),
            ],
          ),
        );
      },
    );
  }
}

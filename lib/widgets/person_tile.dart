import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.person,
    this.onTap,
    this.trailing,
    this.showNote = false,
  });

  final Person person;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showNote;

  @override
  Widget build(BuildContext context) {
    final hasNote =
        showNote && person.note != null && person.note!.trim().isNotEmpty;

    return ListTile(
      leading: ClipOval(
        child: Image.network(
          person.thumbnail,
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            width: 44,
            height: 44,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            alignment: Alignment.center,
            child: const Icon(Icons.person_outline),
          ),
        ),
      ),
      title: Text(
        person.fullName,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: hasNote
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${person.city}, ${person.country} · ${person.nat}'),
                const SizedBox(height: 2),
                Text(
                  'Note: ${person.note}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            )
          : Text('${person.city}, ${person.country} · ${person.nat}'),
      trailing: trailing ??
          BlocBuilder<FavouritesCubit, FavouritesState>(
            builder: (context, state) {
              final isFav =
                  state is FavouritesLoaded && state.uuids.contains(person.uuid);
              return IconButton(
                tooltip: isFav ? 'Remove favourite' : 'Add favourite',
                icon: Icon(
                  isFav ? Icons.star : Icons.star_border,
                  color: isFav ? Colors.amber.shade700 : null,
                ),
                onPressed: () =>
                    context.read<FavouritesCubit>().toggle(person),
              );
            },
          ),
      onTap: onTap,
    );
  }
}

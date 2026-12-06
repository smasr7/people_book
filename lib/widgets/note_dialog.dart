import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

Future<void> showNoteDialog(BuildContext context, Person person) async {
  final saved = await showDialog<String>(
    context: context,
    builder: (_) => _NoteDialog(
      firstName: person.firstName,
      initialNote: person.note ?? '',
    ),
  );

  if (saved != null && context.mounted) {
    await context.read<FavouritesCubit>().updateNote(person.uuid, saved);
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.firstName, required this.initialNote});

  final String firstName;
  final String initialNote;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Note for ${widget.firstName}'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 3,
        decoration: const InputDecoration(
          hintText: 'Write a short note...',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

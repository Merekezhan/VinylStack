import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../collection/collection_item.dart';
import '../collection/collection_notifier.dart';
import 'diary_entry.dart';
import 'diary_notifier.dart';
import 'listening_mood.dart';

class DiaryFormScreen extends StatefulWidget {
  const DiaryFormScreen({super.key, this.entry});

  final DiaryEntry? entry;

  @override
  State<DiaryFormScreen> createState() => _DiaryFormScreenState();
}

class _DiaryFormScreenState extends State<DiaryFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _notesController;

  CollectionItem? _selectedAlbum;

  late DateTime _date;
  late ListeningMood _mood;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    _date = widget.entry?.listenedAt ?? DateTime.now();

    _mood = widget.entry?.mood ?? ListeningMood.relaxed;

    _notesController = TextEditingController(text: widget.entry?.notes ?? '');
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final collection = context.watch<CollectionNotifier>();

    final albums = collection.items.where((item) => item.isOwned).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.entry == null ? 'New Listening Session' : 'Edit Memory',
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.entry == null)
                      DropdownButtonFormField<CollectionItem>(
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Choose a record',
                        ),
                        items: albums.map((album) {
                          return DropdownMenuItem(
                            value: album,
                            child: Text(
                              '${album.albumTitle} — ${album.artist}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: _saving
                            ? null
                            : (value) {
                                setState(() {
                                  _selectedAlbum = value;
                                });
                              },
                        validator: (value) {
                          return value == null ? 'Choose a record.' : null;
                        },
                      )
                    else
                      Text(
                        '${widget.entry?.albumTitle} — '
                        '${widget.entry?.artist}',
                        style: theme.textTheme.titleLarge,
                      ),

                    const SizedBox(height: 24),

                    Text('Listening date', style: theme.textTheme.titleMedium),

                    const SizedBox(height: 8),

                    OutlinedButton.icon(
                      onPressed: _saving ? null : _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        MaterialLocalizations.of(context)
                            .formatMediumDate(_date),
                      ),
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'How did you feel?',
                      style: theme.textTheme.titleMedium,
                    ),

                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ListeningMood.values.map((mood) {
                        return ChoiceChip(
                          label: Text('${mood.emoji} ${mood.label}'),
                          selected: _mood == mood,
                          onSelected: _saving
                              ? null
                              : (_) {
                                  setState(() {
                                    _mood = mood;
                                  });
                                },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 24),

                    TextFormField(
                      controller: _notesController,
                      maxLines: 5,
                      maxLength: 500,
                      decoration: const InputDecoration(
                        labelText: 'Your thoughts',
                        hintText: 'What did this record make you feel?',
                        alignLabelWithHint: true,
                      ),
                    ),

                    const SizedBox(height: 24),

                    FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: const Icon(Icons.check),
                      label: Text(_saving ? 'Saving...' : 'Save Memory'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (!mounted || selected == null) return;

    setState(() {
      _date = selected;
    });
  }

  Future<void> _save() async {
    if (_saving || _formKey.currentState?.validate() != true) {
      return;
    }

    final notifier = context.read<DiaryNotifier>();
    final existing = widget.entry;
    final album = _selectedAlbum;

    if (existing == null && album == null) return;

    final entry = DiaryEntry(
      id: existing?.id ?? '',
      collectionItemId: existing?.collectionItemId ?? album?.id ?? '',
      albumTitle: existing?.albumTitle ?? album?.albumTitle ?? '',
      artist: existing?.artist ?? album?.artist ?? '',
      coverUrl: existing?.coverUrl ?? album?.coverUrl,
      listenedAt: _date,
      mood: _mood,
      notes: _notesController.text.trim(),
    );

    setState(() {
      _saving = true;
    });

    final saved = existing == null
        ? await notifier.add(entry)
        : await notifier.update(entry);

    if (!mounted) return;

    setState(() {
      _saving = false;
    });

    if (saved) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(notifier.error?.message ?? 'Could not save memory.'),
        ),
      );
    }
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../artwork/itunes_artwork.dart';
import 'collection_item.dart';
import 'collection_notifier.dart';
import 'collection_status.dart';

class CollectionFormScreen extends StatefulWidget {
  const CollectionFormScreen({super.key, required this.item});

  final CollectionItem item;

  @override
  State<CollectionFormScreen> createState() => _CollectionFormScreenState();
}

class _CollectionFormScreenState extends State<CollectionFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _artistController;
  late final TextEditingController _yearController;
  late final TextEditingController _pressingController;
  late final TextEditingController _reviewController;

  late CollectionStatus _status;

  double? _rating;
  DateTime? _boughtAt;

  bool _isDirty = false;
  bool _allowPop = false;
  bool _saving = false;

  bool get _isEditing => widget.item.id.isNotEmpty;

  @override
  void initState() {
    super.initState();

    final item = widget.item;

    _titleController = TextEditingController(text: item.albumTitle);

    _artistController = TextEditingController(text: item.artist);

    _yearController = TextEditingController(text: item.releaseYear);

    _pressingController = TextEditingController(text: item.pressing);

    _reviewController = TextEditingController(text: item.review ?? '');

    _status = item.status;
    _rating = item.rating;
    _boughtAt = item.boughtAt;
  }

  void _markDirty() {
    if (!_isDirty) {
      setState(() {
        _isDirty = true;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _artistController.dispose();
    _yearController.dispose();
    _pressingController.dispose();
    _reviewController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final isBusy = _saving || context.watch<CollectionNotifier>().isSaving;

    return PopScope(
      canPop: _allowPop || (!_isDirty && !isBusy),
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop && !isBusy) {
          await _confirmDiscard();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Edit Record' : 'Add a Record'),
          centerTitle: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Form(
                  key: _formKey,
                  onChanged: _markDirty,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildPreview(context),

                      const SizedBox(height: 24),

                      _buildField(
                        label: 'Album title',
                        controller: _titleController,
                      ),

                      const SizedBox(height: 16),

                      _buildField(
                        label: 'Artist',
                        controller: _artistController,
                      ),

                      const SizedBox(height: 16),

                      _buildField(
                        label: 'Release year',
                        controller: _yearController,
                        keyboardType: TextInputType.number,
                        validator: _validateYear,
                      ),

                      const SizedBox(height: 16),

                      _buildField(
                        label: 'Pressing / Edition',
                        controller: _pressingController,
                      ),

                      const SizedBox(height: 20),

                      DropdownButtonFormField<CollectionStatus>(
                        initialValue: _status,
                        decoration: const InputDecoration(labelText: 'Status'),
                        isExpanded: true,
                        items: CollectionStatus.values.map((status) {
                          return DropdownMenuItem(
                            value: status,
                            child: Text(status.label),
                          );
                        }).toList(),
                        onChanged: isBusy
                            ? null
                            : (value) {
                                if (value == null) return;

                                setState(() {
                                  _status = value;
                                  _isDirty = true;
                                });
                              },
                      ),

                      const SizedBox(height: 24),

                      Text('Your rating', style: theme.textTheme.titleMedium),

                      const SizedBox(height: 8),

                      _buildRating(context),

                      const SizedBox(height: 20),

                      Text('Purchase date', style: theme.textTheme.titleMedium),

                      const SizedBox(height: 8),

                      OutlinedButton.icon(
                        onPressed: isBusy ? null : _pickDate,
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text(
                          _boughtAt == null
                              ? 'Select a date'
                              : MaterialLocalizations.of(
                                  context,
                                ).formatMediumDate(_boughtAt ?? DateTime.now()),
                        ),
                      ),

                      if (_boughtAt != null)
                        TextButton(
                          onPressed: isBusy
                              ? null
                              : () {
                                  setState(() {
                                    _boughtAt = null;
                                    _isDirty = true;
                                  });
                                },
                          child: const Text('Clear date'),
                        ),

                      const SizedBox(height: 20),

                      TextFormField(
                        controller: _reviewController,
                        maxLines: 4,
                        maxLength: 500,
                        decoration: const InputDecoration(
                          labelText: 'Personal notes',
                          hintText: 'What makes this record special?',
                          alignLabelWithHint: true,
                        ),
                      ),

                      const SizedBox(height: 24),

                      FilledButton.icon(
                        onPressed: isBusy ? null : _save,
                        icon: isBusy
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.check),
                        label: Text(isBusy ? 'Saving...' : 'Save Record'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPreview(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ItunesArtwork(
              title: widget.item.albumTitle,
              artist: widget.item.artist,
              size: 110,
              isFake:
                  widget.item.releaseId.startsWith('fake-') ||
                  widget.item.albumTitle.trim().isEmpty ||
                  widget.item.artist.trim().isEmpty,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.item.albumTitle.isEmpty
                        ? 'New Record'
                        : widget.item.albumTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(widget.item.artist),
                  Text(widget.item.releaseYear),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label),
      validator: validator ?? _required,
    );
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required.';
    }

    return null;
  }

  String? _validateYear(String? value) {
    if (value?.trim() == 'Unknown') {
      return null;
    }

    final year = int.tryParse(value?.trim() ?? '');

    if (year == null || year < 1800 || year > DateTime.now().year) {
      return 'Enter a valid release year.';
    }

    return null;
  }

  Widget _buildRating(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      children: List.generate(5, (index) {
        final value = index + 1;

        return IconButton(
          tooltip: '$value stars',
          onPressed: _saving
              ? null
              : () {
                  setState(() {
                    _rating = _rating == value ? null : value.toDouble();

                    _isDirty = true;
                  });
                },
          icon: Icon(
            (_rating ?? 0) >= value ? Icons.star : Icons.star_border,
            size: 32,
            color: Theme.of(context).colorScheme.secondary,
          ),
        );
      }),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: _boughtAt ?? now,
      firstDate: DateTime(1900),
      lastDate: now,
    );

    if (!mounted || date == null) {
      return;
    }

    setState(() {
      _boughtAt = date;
      _isDirty = true;
    });
  }

  Future<void> _save() async {
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    if (_saving) return;

    final notifier = context.read<CollectionNotifier>();

    setState(() {
      _saving = true;
    });

    final review = _reviewController.text.trim();

    final item = widget.item.copyWith(
      albumTitle: _titleController.text.trim(),
      artist: _artistController.text.trim(),
      releaseYear: _yearController.text.trim(),
      pressing: _pressingController.text.trim(),
      status: _status,
      rating: _rating,
      boughtAt: _boughtAt,
      review: review,
      clearRating: _rating == null,
      clearBoughtAt: _boughtAt == null,
      clearReview: review.isEmpty,
    );

    final saved = _isEditing
        ? await notifier.update(item)
        : await notifier.create(item);

    if (!mounted) return;

    setState(() {
      _saving = false;
    });

    if (saved == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(notifier.error?.message ?? 'Could not save record.'),
        ),
      );

      return;
    }

    _close(true);
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Unsaved changes'),
          content: const Text('Discard your changes?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Keep editing'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Discard'),
            ),
          ],
        );
      },
    );

    if (!mounted || discard != true) {
      return;
    }

    _close(false);
  }

  void _close(bool result) {
    setState(() {
      _allowPop = true;
      _isDirty = false;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pop(result);
      }
    });
  }
}

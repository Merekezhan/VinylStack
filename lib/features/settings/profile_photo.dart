import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

import '../../core/storage/profile_photo_storage.dart';
import 'settings_notifier.dart';

class ProfilePhoto extends StatefulWidget {
  const ProfilePhoto({super.key});

  @override
  State<ProfilePhoto> createState() => _ProfilePhotoState();
}

class _ProfilePhotoState extends State<ProfilePhoto> {
  final _picker = ImagePicker();

  bool _busy = false;

  String? _loadedPath;
  Future<Uint8List>? _imageFuture;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<SettingsNotifier>();

    final path = settings.photoPath;

    if (path != _loadedPath) {
      _loadedPath = path;

      _imageFuture = path == null ? null : ProfilePhotoStorage.read(path);
    }

    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          FutureBuilder<Uint8List>(
            future: _imageFuture,
            builder: (context, snapshot) {
              final bytes = snapshot.data;

              return CircleAvatar(
                radius: 56,
                backgroundColor: theme.colorScheme.primary,
                backgroundImage: bytes == null ? null : MemoryImage(bytes),
                child: bytes == null
                    ? Icon(
                        Icons.person_outline,
                        size: 64,
                        color: theme.colorScheme.onPrimary,
                      )
                    : null,
              );
            },
          ),

          Positioned(
            right: -4,
            bottom: -4,
            child: IconButton.filled(
              tooltip: 'Change profile photo',
              onPressed: _busy || settings.isSaving ? null : _showOptions,
              icon: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.camera_alt_outlined),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showOptions() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),

              Text(
                'Profile Photo',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),

              const SizedBox(height: 12),

              if (!kIsWeb &&
                  (defaultTargetPlatform == TargetPlatform.android ||
                      defaultTargetPlatform == TargetPlatform.iOS))
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text('Take a Photo'),
                  onTap: () {
                    Navigator.pop(sheetContext, 'camera');
                  },
                ),

              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(sheetContext, 'gallery');
                },
              ),

              if (_loadedPath != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('Remove Photo'),
                  onTap: () {
                    Navigator.pop(sheetContext, 'remove');
                  },
                ),

              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );

    if (!mounted || action == null) return;

    switch (action) {
      case 'camera':
        await _pickPhoto(ImageSource.camera);

      case 'gallery':
        await _pickPhoto(ImageSource.gallery);

      case 'remove':
        await _removePhoto();
    }
  }

  Future<bool> _checkPermission(ImageSource source) async {
    if (kIsWeb) return true;

    final platform = defaultTargetPlatform;

    Permission? permission;

    if (source == ImageSource.camera &&
        (platform == TargetPlatform.android ||
            platform == TargetPlatform.iOS)) {
      permission = Permission.camera;
    } else if (source == ImageSource.gallery &&
        platform == TargetPlatform.iOS) {
      permission = Permission.photos;
    }

    // Android gallery uses the system photo picker.
    if (permission == null) return true;

    final status = await permission.request();

    if (!mounted) return false;

    if (status.isGranted || status.isLimited) {
      return true;
    }

    if (status.isPermanentlyDenied) {
      final openSettings = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Permission Required'),
          content: const Text(
            'Enable the required permission '
            'in your device settings.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Open Settings'),
            ),
          ],
        ),
      );

      if (openSettings == true) {
        await openAppSettings();
      }

      return false;
    }

    if (status.isRestricted) {
      _showMessage('Access is restricted on this device.');
    } else {
      _showMessage('Permission denied.');
    }

    return false;
  }

  Future<void> _pickPhoto(ImageSource source) async {
    if (_busy) return;

    setState(() => _busy = true);

    final notifier = context.read<SettingsNotifier>();
    final oldPath = notifier.photoPath;

    String? newPath;
    var saved = false;

    try {
      final allowed = await _checkPermission(source);

      if (!allowed || !mounted) return;

      final image = await _picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      if (image == null || !mounted) return;

      final bytes = await image.readAsBytes();

      if (bytes.length > 1024 * 1024) {
        _showMessage('Please choose a smaller image.');
        return;
      }

      newPath = await ProfilePhotoStorage.save(bytes);

      if (!mounted) return;

      saved = await notifier.setPhotoPath(newPath);

      if (saved) {
        if (oldPath != null && oldPath != newPath) {
          try {
            await ProfilePhotoStorage.delete(oldPath);
          } on Exception {
            // The new photo is already saved.
          }
        }

        _showMessage('Profile photo updated!');
      } else {
        _showMessage('Could not save profile photo.');
      }
    } on Exception {
      _showMessage('Could not open or save the photo.');
    } finally {
      if (!saved && newPath != null) {
        try {
          await ProfilePhotoStorage.delete(newPath);
        } on Exception {
          // Ignore temporary file cleanup errors.
        }
      }

      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _removePhoto() async {
    if (_busy) return;

    setState(() => _busy = true);

    final notifier = context.read<SettingsNotifier>();
    final oldPath = notifier.photoPath;

    try {
      final saved = await notifier.removePhoto();

      if (saved) {
        if (oldPath != null) {
          await ProfilePhotoStorage.delete(oldPath);
        }

        _showMessage('Profile photo removed.');
      } else {
        _showMessage('Could not remove photo.');
      }
    } on Exception {
      _showMessage('Could not clean up the photo file.');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

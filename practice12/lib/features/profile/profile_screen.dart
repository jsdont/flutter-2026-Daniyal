import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.prefs});

  final SharedPreferencesAsync prefs;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _picker = ImagePicker();
  File? _avatar;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    unawaited(_restoreAvatar());
  }

  Future<void> _restoreAvatar() async {
    try {
      final path = await widget.prefs.getString('avatarPath') ?? '';
      if (!mounted) return;
      if (path.isNotEmpty) {
        final file = File(path);
        final exists = await file.exists();
        if (!mounted) return;
        if (exists) setState(() => _avatar = file);
      }
      if (Platform.isAndroid) {
        final lost = await _picker.retrieveLostData();
        if (!mounted) return;
        final files = lost.files ?? const <XFile>[];
        if (files.isNotEmpty) {
          await _saveAvatar(files.first);
        } else if (lost.exception != null) {
          _showMessage(
            'Could not restore the selected photo. Please try again.',
          );
        }
      }
    } catch (_) {
      _showMessage('Could not load the saved photo. Please choose it again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showSettingsDialog() async {
    final openSettings = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Camera permission'),
        content: const Text(
          'Camera access is blocked. Allow it in app settings to take a photo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (!mounted || openSettings != true) return;
    final opened = await openAppSettings();
    if (!mounted) return;
    if (!opened) _showMessage('Could not open app settings.');
  }

  Future<void> _pickPhoto(ImageSource source) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (source == ImageSource.camera) {
        final permission = await Permission.camera.request();
        if (!mounted) return;
        switch (permission) {
          case PermissionStatus.granted:
          case PermissionStatus.limited:
            break;
          case PermissionStatus.denied:
            _showMessage(
              'Camera access was denied. You can choose a photo instead.',
            );
            return;
          case PermissionStatus.permanentlyDenied:
            await _showSettingsDialog();
            return;
          case PermissionStatus.restricted:
          case PermissionStatus.provisional:
            _showMessage(
              'Camera access is restricted by your device settings.',
            );
            return;
        }
      }
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (!mounted || picked == null) return;
      await _saveAvatar(picked);
    } catch (_) {
      _showMessage('Could not save the photo. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveAvatar(XFile picked) async {
    final directory = await getApplicationDocumentsDirectory();
    if (!mounted) return;
    final temporary = await directory.createTemp('avatar-');
    try {
      if (!mounted) return;
      // Finish the copy before replacing the previous avatar.
      final pending = await File(picked.path)
          .copy('${temporary.path}/avatar.jpg');
      if (!mounted) return;
      final path = '${directory.path}/avatar.jpg';
      await widget.prefs.setString('avatarPath', path);
      if (!mounted) return;
      final saved = await pending.rename(path);
      await FileImage(saved).evict();
      if (!mounted) return;
      setState(() => _avatar = saved);
    } finally {
      await temporary.delete(recursive: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = _avatar;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 64,
              child: photo == null
                  ? const Text('U', style: TextStyle(fontSize: 44))
                  : ClipOval(
                      child: Image.file(
                        photo,
                        key: ObjectKey(photo),
                        width: 128,
                        height: 128,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const Text('U', style: TextStyle(fontSize: 44)),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy ? null : () => _pickPhoto(ImageSource.gallery),
            icon: const Icon(Icons.photo_library),
            label: const Text('Choose photo'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _pickPhoto(ImageSource.camera),
            icon: const Icon(Icons.camera_alt),
            label: const Text('Take photo'),
          ),
          if (_busy) ...[
            const SizedBox(height: 20),
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    );
  }
}

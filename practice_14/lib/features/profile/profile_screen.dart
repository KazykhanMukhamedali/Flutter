import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _prefs = SharedPreferencesAsync();
  final _picker = ImagePicker();

  File? _photo;

  @override
  void initState() {
    super.initState();
    _restorePhoto();
  }

  Future<void> _restorePhoto() async {
    final path = await _prefs.getString('avatarPath') ?? '';
    if (path.isEmpty) return;

    final file = File(path);

    if (await file.exists() && mounted) {
      setState(() => _photo = file);
    }
  }

  void _message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );

      if (picked == null || !mounted) return;

      final directory = await getApplicationDocumentsDirectory();

      final saved = await File(picked.path)
          .copy('${directory.path}/avatar.jpg');

      await _prefs.setString('avatarPath', saved.path);
      await FileImage(saved).evict();

      if (!mounted) return;
      setState(() => _photo = saved);
    } catch (_) {
      _message('Unable to open or save the photo');
    }
  }

  Future<void> _takePhoto() async {
    final status = await Permission.camera.request();

    if (!mounted) return;

    switch (status) {
      case PermissionStatus.granted:
        await _pick(ImageSource.camera);
        break;

      case PermissionStatus.denied:
        _message('Camera permission was denied');
        break;

      case PermissionStatus.permanentlyDenied:
        final open = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Camera permission required'),
            content: const Text('Enable camera access in your app settings.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Open settings'),
              ),
            ],
          ),
        );

        if (open == true) {
          await openAppSettings();
        }
        break;

      case PermissionStatus.restricted:
      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        _message('Camera access is restricted');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = _photo;

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 65,
                backgroundImage: photo == null ? null : FileImage(photo),
                child: photo == null
                    ? const Text('U', style: TextStyle(fontSize: 42))
                    : null,
              ),
              const SizedBox(height: 20),
              const Text(
                'My Profile',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () async {
                  await _pick(ImageSource.gallery);
                },
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choose photo'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _takePhoto,
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Take photo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/player.dart';
import '../providers/player_provider.dart';

class PlayerFormPage extends ConsumerStatefulWidget {
  final Player? existing;
  const PlayerFormPage({super.key, this.existing});

  @override
  ConsumerState<PlayerFormPage> createState() => _PlayerFormPageState();
}

class _PlayerFormPageState extends ConsumerState<PlayerFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _nicknameCtrl;
  late TextEditingController _jerseyCtrl;
  late TextEditingController _mobileCtrl;
  late TextEditingController _notesCtrl;
  late String _role;
  late String _battingStyle;
  late String _bowlingStyle;
  late bool _isActive;
  DateTime? _birthday;
  String? _pickedLocalPhotoPath;
  String? _existingPhotoUrl;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _nicknameCtrl = TextEditingController(text: p?.nickname ?? '');
    _jerseyCtrl = TextEditingController(text: p?.jerseyNumber.toString() ?? '');
    _mobileCtrl = TextEditingController(text: p?.mobileNumber ?? '');
    _notesCtrl = TextEditingController(text: p?.notes ?? '');
    _role = p?.role ?? AppConstants.playerRoles.first;
    _battingStyle = p?.battingStyle ?? AppConstants.battingStyles.first;
    _bowlingStyle = p?.bowlingStyle ?? AppConstants.bowlingStyles.last;
    _isActive = p?.isActive ?? true;
    _birthday = p?.birthday;
    _existingPhotoUrl = p?.photoUrl;
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file != null) setState(() => _pickedLocalPhotoPath = file.path);
  }

  Future<void> _pickBirthday() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthday ?? DateTime(1995, 1, 1),
      firstDate: DateTime(1960),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _birthday = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final controller = ref.read(playerControllerProvider);

    final id = widget.existing?.id ?? const Uuid().v4();
    var player = Player(
      id: id,
      name: _nameCtrl.text.trim(),
      nickname: _nicknameCtrl.text.trim(),
      jerseyNumber: int.tryParse(_jerseyCtrl.text.trim()) ?? 0,
      role: _role,
      battingStyle: _battingStyle,
      bowlingStyle: _bowlingStyle,
      photoUrl: _existingPhotoUrl,
      isActive: _isActive,
      birthday: _birthday,
      mobileNumber: _mobileCtrl.text.trim().isEmpty ? null : _mobileCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      matchesPlayed: widget.existing?.matchesPlayed ?? 0,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );

    try {
      if (_isEditing) {
        await controller.update(player);
      } else {
        await controller.add(player);
      }
      if (_pickedLocalPhotoPath != null) {
        final url = await controller.uploadPhoto(id, _pickedLocalPhotoPath!);
        await controller.update(player.copyWith(photoUrl: url));
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Player' : 'Add Player')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  backgroundImage: _pickedLocalPhotoPath != null
                      ? FileImage(File(_pickedLocalPhotoPath!))
                      : (_existingPhotoUrl != null
                          ? NetworkImage(_existingPhotoUrl!) as ImageProvider
                          : null),
                  child: (_pickedLocalPhotoPath == null && _existingPhotoUrl == null)
                      ? const Icon(Icons.add_a_photo_outlined, size: 28)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _nicknameCtrl,
              decoration: const InputDecoration(labelText: 'Nickname'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _jerseyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Jersey Number'),
              validator: (v) => (v == null || int.tryParse(v) == null) ? 'Enter a number' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _role,
              decoration: const InputDecoration(labelText: 'Role'),
              items: AppConstants.playerRoles
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) => setState(() => _role = v!),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _battingStyle,
              decoration: const InputDecoration(labelText: 'Batting Style'),
              items: AppConstants.battingStyles
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _battingStyle = v!),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _bowlingStyle,
              decoration: const InputDecoration(labelText: 'Bowling Style'),
              items: AppConstants.bowlingStyles
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _bowlingStyle = v!),
            ),
            const SizedBox(height: 14),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_birthday == null
                  ? 'Birthday (optional)'
                  : '${_birthday!.day}/${_birthday!.month}/${_birthday!.year}'),
              trailing: const Icon(Icons.cake_outlined),
              onTap: _pickBirthday,
            ),
            TextFormField(
              controller: _mobileCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Mobile Number (optional)'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Active'),
              subtitle: const Text('Inactive players are excluded from Team Generator'),
              value: _isActive,
              onChanged: (v) => setState(() => _isActive = v),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(_isEditing ? 'Save Changes' : 'Add Player'),
            ),
          ],
        ),
      ),
    );
  }
}

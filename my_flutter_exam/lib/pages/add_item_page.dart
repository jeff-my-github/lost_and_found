import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddItemPage extends StatefulWidget {
  final String type; // 'lost' or 'found'
  const AddItemPage({required this.type, super.key});

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  final _titleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  String status = 'Open';
  XFile? _picked;
  bool _uploading = false;

  Future<void> _pickImage() async {
    final p = await ImagePicker().pickImage(source: ImageSource.camera);
    if (p == null) return;
    setState(() => _picked = p);
  }

  Future<String?> _uploadImage(XFile file) async {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'anon';
    final ref = FirebaseStorage.instance
        .ref()
        .child('items/$uid/${DateTime.now().millisecondsSinceEpoch}_${file.name}');
    final task = ref.putFile(File(file.path));
    final snap = await task.whenComplete(() {});
    return await snap.ref.getDownloadURL();
  }

  Future<void> _save() async {
    if (_titleCtrl.text.isEmpty || _locationCtrl.text.isEmpty) return;
    setState(() => _uploading = true);
    try {
      String? url;
      if (_picked != null) url = await _uploadImage(_picked!);
      final user = FirebaseAuth.instance.currentUser;
      await FirebaseFirestore.instance.collection('items').add({
        'title': _titleCtrl.text.trim(),
        'location': _locationCtrl.text.trim(),
        'category': _categoryCtrl.text.trim(),
        'type': widget.type,
        'status': status,
        'imageUrl': url,
        'reporterId': user?.uid,
        'createdAt': FieldValue.serverTimestamp(),
        'date': DateTime.now().toIso8601String(),
      });
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.type == 'lost' ? 'Report Lost Item' : 'Report Found Item'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
          TextField(controller: _locationCtrl, decoration: const InputDecoration(labelText: 'Location')),
          TextField(controller: _categoryCtrl, decoration: const InputDecoration(labelText: 'Category')),
          const SizedBox(height: 8),
          Row(children: [
            const Text('Status:'),
            const SizedBox(width: 8),
            DropdownButton<String>(
              value: status,
              items: ['Open', 'Claimed']
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => status = v ?? 'Open'),
            ),
          ]),
          const SizedBox(height: 12),
          if (_picked != null)
            Image.file(File(_picked!.path), height: 180, fit: BoxFit.cover),
          Row(children: [
            ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Take Photo')),
            const SizedBox(width: 12),
            if (_picked != null)
              TextButton(
                  onPressed: () => setState(() => _picked = null),
                  child: const Text('Remove')),
          ]),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _uploading ? null : _save,
            child:
            _uploading ? const CircularProgressIndicator() : const Text('Submit'),
          ),
        ]),
      ),
    );
  }
}

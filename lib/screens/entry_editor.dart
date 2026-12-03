import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';

/// Add / edit one sher. Category is picked with chips (no dropdown —
/// the dropdown APIs keep changing across Flutter versions).
class EntryEditorScreen extends StatefulWidget {
  final DiaryStore store;

  /// Null when writing a new sher.
  final DiaryEntry? entry;

  const EntryEditorScreen({super.key, required this.store, this.entry});

  @override
  State<EntryEditorScreen> createState() => _EntryEditorScreenState();
}

class _EntryEditorScreenState extends State<EntryEditorScreen> {
  late final TextEditingController _textController;
  late final TextEditingController _poetController;
  String? _categoryId;
  bool _favorite = false;

  bool get _isEdit => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final DiaryEntry? e = widget.entry;
    _textController = TextEditingController(text: e?.text ?? '');
    _poetController = TextEditingController(text: e?.poet ?? '');
    _categoryId = e?.categoryId;
    _favorite = e?.favorite ?? false;
    _textController.addListener(_onTextChanged);
    _poetController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    // Rebuild so the text field flips direction with the script typed.
    setState(() {});
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _poetController.removeListener(_onTextChanged);
    _textController.dispose();
    _poetController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String text = _textController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pehle sher likhein, phir save karein.')),
      );
      return;
    }
    final String poet = _poetController.text.trim();
    if (_isEdit) {
      await widget.store.updateEntry(
        widget.entry!,
        text: text,
        poet: poet,
        categoryId: _categoryId,
        favorite: _favorite,
      );
    } else {
      await widget.store.addEntry(
        text: text,
        poet: poet,
        categoryId: _categoryId,
        favorite: _favorite,
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final List<DiaryCategory> categories = widget.store.categories;
    final String typed = _textController.text;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Sher Edit Karein' : 'Naya Sher'),
        actions: <Widget>[
          TextButton(
            onPressed: _save,
            child: const Text(
              'Save',
              style: TextStyle(
                color: Color(0xFFF6EFDB),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: PaperBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
          children: <Widget>[
            const Text(
              'Sher',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Directionality(
              textDirection: directionForText(typed),
              child: TextField(
                controller: _textController,
                minLines: 4,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                textAlign: alignForText(typed),
                style: const TextStyle(fontFamily: 'Nastaliq', fontSize: 19),
                decoration: const InputDecoration(
                  hintText: 'Apna sher yahan likhein…',
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Shair ka naam (agar hai)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _poetController,
              textDirection: directionForText(_poetController.text),
              decoration: const InputDecoration(
                hintText: 'Masalan: Mirza Ghalib — ya khaali chor dein',
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Bab (Category)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            if (categories.isEmpty)
              const Text(
                'Abhi koi Bab nahi bana. Pehle Home screen se naya Bab '
                'banayein, ya is sher ko baghair Bab ke rakhein.',
                style: TextStyle(fontSize: 13),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: <Widget>[
                  ChoiceChip(
                    label: const Text('Baghair Bab'),
                    selected: _categoryId == null,
                    onSelected: (_) => setState(() => _categoryId = null),
                  ),
                  for (final DiaryCategory c in categories)
                    ChoiceChip(
                      label: Text(c.name),
                      selected: _categoryId == c.id,
                      onSelected: (_) => setState(() => _categoryId = c.id),
                    ),
                ],
              ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Pasandeeda (Favorite)'),
              subtitle: const Text('Star laga dein — pasandeeda list me rahega'),
              value: _favorite,
              onChanged: (bool v) => setState(() => _favorite = v),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(_isEdit ? 'Save Karein' : 'Diary me Save Karein'),
            ),
          ],
        ),
      ),
    );
  }
}

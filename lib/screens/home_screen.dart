import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/entry_card.dart';
import 'entry_editor.dart';

/// The diary pages: search, chapter (category) chips, favorites filter,
/// and the list of ashaar as diary cards.
class HomeScreen extends StatefulWidget {
  final DiaryStore store;

  const HomeScreen({super.key, required this.store});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';

  /// null = all categories.
  String? _categoryId;
  bool _favoritesOnly = false;

  DiaryStore get store => widget.store;

  List<DiaryEntry> get _visible {
    final String q = _query.trim().toLowerCase();
    return store.entries.where((DiaryEntry e) {
      if (_favoritesOnly && !e.favorite) return false;
      if (_categoryId != null && e.categoryId != _categoryId) return false;
      if (q.isNotEmpty &&
          !e.text.toLowerCase().contains(q) &&
          !e.poet.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();
  }

  void _openEditor([DiaryEntry? entry]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EntryEditorScreen(store: store, entry: entry),
      ),
    );
  }

  Future<void> _exportBackup() async {
    if (store.entries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Diary khaali hai — backup me kuch nahi.')),
      );
      return;
    }
    try {
      final Directory dir = await getTemporaryDirectory();
      final File file = File('${dir.path}/abubakar-diary-backup.txt');
      await file.writeAsString(store.buildBackupText());
      await SharePlus.instance.share(
        ShareParams(
          files: <XFile>[XFile(file.path)],
          subject: 'Abubakar Diary — Backup',
          text: 'Abubakar Diary ka backup',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Backup share nahi ho saka.')),
      );
    }
  }

  Future<void> _confirmDeleteCategory(DiaryCategory c) async {
    final int count = store.entryCountForCategory(c.id);
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: Text('Bab delete karein?'),
          content: Text(
            count == 0
                ? '"${c.name}" delete ho jayega. Pakka?'
                : '"${c.name}" delete ho jayega. Is ke $count ashaar '
                    'delete nahi honge — wo baghair Bab ke ho jayenge.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (ok == true) {
      if (_categoryId == c.id) {
        setState(() => _categoryId = null);
      }
      await store.deleteCategory(c.id);
    }
  }

  /// Categories manager: add a new Bab or delete an existing one.
  Future<void> _showCategoriesManager() async {
    final TextEditingController nameController = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Abwab (Categories)'),
          content: AnimatedBuilder(
            animation: store,
            builder: (BuildContext context, _) {
              final List<DiaryCategory> cats = store.categories;
              return SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (cats.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text(
                          'Abhi koi Bab nahi. Neeche naam likh kar pehla '
                          'Bab banayein — masalan: Ghazal, Nazm, Apne Ashaar.',
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: cats.length,
                          itemBuilder: (BuildContext context, int i) {
                            final DiaryCategory c = cats[i];
                            return ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(c.name),
                              subtitle: Text(
                                '${store.entryCountForCategory(c.id)} ashaar',
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                tooltip: 'Delete',
                                onPressed: () async {
                                  Navigator.of(ctx).pop();
                                  await _confirmDeleteCategory(c);
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        hintText: 'Naye Bab ka naam',
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Band Karein'),
            ),
            FilledButton(
              onPressed: () async {
                final String name = nameController.text.trim();
                if (name.isEmpty) return;
                await store.addCategory(name);
                nameController.clear();
              },
              child: const Text('Bab Banayein'),
            ),
          ],
        );
      },
    );
    nameController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, _) {
        final List<DiaryEntry> visible = _visible;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Abubakar Diary'),
            actions: <Widget>[
              IconButton(
                tooltip: 'Abwab (Categories)',
                icon: const Icon(Icons.menu_book_outlined),
                onPressed: _showCategoriesManager,
              ),
              IconButton(
                tooltip: 'Backup',
                icon: const Icon(Icons.ios_share_outlined),
                onPressed: _exportBackup,
              ),
              IconButton(
                tooltip: 'Dark mode',
                icon: Icon(
                  store.darkMode
                      ? Icons.wb_sunny_outlined
                      : Icons.nightlight_outlined,
                ),
                onPressed: () => store.setDarkMode(!store.darkMode),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openEditor(),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Naya Sher'),
          ),
          body: PaperBackground(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                  child: TextField(
                    onChanged: (String v) => setState(() => _query = v),
                    decoration: const InputDecoration(
                      hintText: 'Lafz likh kar dhundein…',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                    ),
                  ),
                ),
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: const Text('Sab Ashaar'),
                          selected: _categoryId == null && !_favoritesOnly,
                          onSelected: (_) => setState(() {
                            _categoryId = null;
                            _favoritesOnly = false;
                          }),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          avatar: const Icon(Icons.star, size: 16),
                          label: const Text('Pasandeeda'),
                          selected: _favoritesOnly,
                          onSelected: (_) => setState(() {
                            _favoritesOnly = !_favoritesOnly;
                            if (_favoritesOnly) _categoryId = null;
                          }),
                        ),
                      ),
                      for (final DiaryCategory c in store.categories)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(c.name),
                            selected: _categoryId == c.id && !_favoritesOnly,
                            onSelected: (_) => setState(() {
                              _categoryId =
                                  _categoryId == c.id ? null : c.id;
                              _favoritesOnly = false;
                            }),
                          ),
                        ),
                      ActionChip(
                        avatar: const Icon(Icons.add, size: 16),
                        label: const Text('Naya Bab'),
                        onPressed: _showCategoriesManager,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: !store.loaded
                      ? const Center(child: CircularProgressIndicator())
                      : store.entries.isEmpty
                          ? _emptyDiary()
                          : visible.isEmpty
                              ? _noMatches()
                              : ListView.builder(
                                  padding:
                                      const EdgeInsets.only(bottom: 90),
                                  itemCount: visible.length,
                                  itemBuilder:
                                      (BuildContext context, int i) {
                                    final DiaryEntry e = visible[i];
                                    return EntryCard(
                                      entry: e,
                                      store: store,
                                      onEdit: () => _openEditor(e),
                                    );
                                  },
                                ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _emptyDiary() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.menu_book_outlined,
              size: 64,
              color: BookColors.goldSoft,
            ),
            const SizedBox(height: 16),
            const Text(
              'Diary abhi khaali hai',
              style: TextStyle(fontFamily: 'Nastaliq', fontSize: 22),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Neeche "Naya Sher" dabayein aur apna pehla sher likhein. '
              'Chahein to pehle "Naya Bab" bana kar categories bhi bana lein.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Pehla Sher Likhein'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _noMatches() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Text(
          'Kuch nahi mila — lafz ya filter badal kar phir dekhein.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

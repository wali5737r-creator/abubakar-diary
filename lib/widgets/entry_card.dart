import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';

/// One sher shown as a page torn from the diary: Nastaliq text on a
/// cream card, poet and date underneath, and a small action row
/// (favorite, copy, share, edit, delete).
class EntryCard extends StatelessWidget {
  final DiaryEntry entry;
  final DiaryStore store;
  final VoidCallback onEdit;

  const EntryCard({
    super.key,
    required this.entry,
    required this.store,
    required this.onEdit,
  });

  String get _shareText {
    final StringBuffer b = StringBuffer(entry.text.trim());
    if (entry.poet.trim().isNotEmpty) {
      b.write('\n— ${entry.poet.trim()}');
    }
    return b.toString();
  }

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: _shareText));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copy ho gaya!')),
    );
  }

  Future<void> _share() async {
    await SharePlus.instance.share(
      ShareParams(text: _shareText, subject: 'Abubakar Diary'),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Delete karein?'),
          content: const Text(
            'Ye sher hamesha ke liye delete ho jayega. Pakka?',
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
      await store.deleteEntry(entry.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String? category = store.categoryName(entry.categoryId);
    final bool edited = entry.updatedAt.difference(entry.createdAt).inSeconds > 1;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Directionality(
              textDirection: directionForText(entry.text),
              child: Text(
                entry.text.trim(),
                textAlign: alignForText(entry.text),
                style: const TextStyle(
                  fontFamily: 'Nastaliq',
                  fontSize: 19,
                ),
              ),
            ),
            if (entry.poet.trim().isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Directionality(
                textDirection: directionForText(entry.poet),
                child: Text(
                  '— ${entry.poet.trim()}',
                  textAlign: alignForText(entry.poet),
                  style: TextStyle(
                    fontFamily: 'Nastaliq',
                    fontSize: 14,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.75),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Icon(
                  Icons.calendar_month_outlined,
                  size: 14,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    edited
                        ? '${formatDate(entry.createdAt)} (edit: ${formatDate(entry.updatedAt)})'
                        : formatDate(entry.createdAt),
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.6),
                    ),
                  ),
                ),
                if (category != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: BookColors.gold.withValues(alpha: 0.7),
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Bab: $category',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
              ],
            ),
            const Divider(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                IconButton(
                  tooltip: 'Pasandeeda',
                  icon: Icon(
                    entry.favorite ? Icons.star : Icons.star_border,
                    color: entry.favorite ? BookColors.goldSoft : null,
                  ),
                  onPressed: () => store.toggleFavorite(entry),
                ),
                IconButton(
                  tooltip: 'Copy',
                  icon: const Icon(Icons.copy_outlined, size: 20),
                  onPressed: () => _copy(context),
                ),
                IconButton(
                  tooltip: 'Share',
                  icon: const Icon(Icons.share_outlined, size: 20),
                  onPressed: _share,
                ),
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: onEdit,
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () => _confirmDelete(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:resume_app/screens/preview_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/resume_item.dart';
import '../widgets/resume_item_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  List<ResumeItem> items = [];
  final String _storageKey = 'resume_items';
  late final AnimationController _fabController;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      lowerBound: 0.8,
      upperBound: 1.0,
    )..forward();
    _loadItems();
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  Future<void> _loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? [];
    setState(() {
      items = raw.map((s) => ResumeItem.fromJson(s)).toList();
    });
  }

  Future<void> _saveItems() async {
    final prefs = await SharedPreferences.getInstance();
    final list = items.map((e) => e.toJson()).toList();
    await prefs.setStringList(_storageKey, list);
  }

  void _addOrEditItem({ResumeItem? existing}) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final subtitleCtrl = TextEditingController(text: existing?.subtitle ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(existing == null ? 'Add Item' : 'Edit Item',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Title', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: subtitleCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Subtitle', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Description', border: OutlineInputBorder()),
                  maxLines: 3,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Cancel')),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        final title = titleCtrl.text.trim();
                        if (title.isEmpty) return;
                        if (existing == null) {
                          items.add(ResumeItem(
                              title: title,
                              subtitle: subtitleCtrl.text.trim(),
                              description: descCtrl.text.trim()));
                        } else {
                          final idx =
                              items.indexWhere((it) => it.id == existing.id);
                          if (idx != -1) {
                            items[idx] = ResumeItem(
                                id: existing.id,
                                title: title,
                                subtitle: subtitleCtrl.text.trim(),
                                description: descCtrl.text.trim());
                          }
                        }
                        _saveItems();
                        setState(() {});
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Save'),
                    )
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _deleteItem(String id) {
    setState(() {
      items.removeWhere((it) => it.id == id);
    });
    _saveItems();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resume Builder'),
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        actions: [
          IconButton(
            tooltip: 'Preview Resume',
            icon: const Icon(Icons.picture_as_pdf_rounded),
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => PreviewScreen(items: items)));
            },
          ),
        ],
      ),
      floatingActionButton: ScaleTransition(
        scale:
            CurvedAnimation(parent: _fabController, curve: Curves.easeOutBack),
        child: FloatingActionButton.extended(
          onPressed: () => _addOrEditItem(),
          icon: const Icon(Icons.add),
          label: const Text('Add Section'),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: isWide
            ? Row(
                children: [
                  Expanded(child: _buildEditor()),
                  const SizedBox(width: 16),
                  Expanded(child: PreviewScreen(items: items, embedded: true)),
                ],
              )
            : _buildEditor(),
      ),
    );
  }

  Widget _buildEditor() {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.description_outlined,
                size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No resume items yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text('Tap the + button to add your first section',
                style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      );
    }

    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: items.length,
      onReorder: (oldIndex, newIndex) {
        setState(() {
          if (newIndex > oldIndex) newIndex -= 1;
          final item = items.removeAt(oldIndex);
          items.insert(newIndex, item);
        });
        _saveItems();
      },
      itemBuilder: (ctx, index) {
        final it = items[index];
        return Card(
          key: ValueKey(it.id),
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 3,
          child: ResumeItemTile(
            item: it,
            onEdit: () => _addOrEditItem(existing: it),
            onDelete: () => _deleteItem(it.id),
          ),
        );
      },
    );
  }
}

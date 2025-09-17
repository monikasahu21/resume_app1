import 'package:flutter/material.dart';

import '../models/resume_item.dart';

class PreviewScreen extends StatelessWidget {
  final List<ResumeItem> items;
  final bool embedded;

  const PreviewScreen({
    Key? key,
    required this.items,
    this.embedded = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;

    final body = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Header
          Column(
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: Colors.indigo,
                child: Icon(Icons.person, size: 50, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text(
                'Your Name',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Brief title or tagline',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Sections
          Expanded(
            child: isWide
                ? GridView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 3 / 2,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) =>
                        _buildSection(context, items[index]),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: items.length,
                    itemBuilder: (context, index) =>
                        _buildSection(context, items[index]),
                  ),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: embedded
          ? null
          : AppBar(
              title: const Text('Resume Preview'),
              elevation: 2,
            ),
      body: body,
    );
  }

  Widget _buildSection(BuildContext context, ResumeItem it) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              it.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
            ),
            if (it.subtitle.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                it.subtitle,
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
            if (it.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                it.description,
                style: const TextStyle(fontSize: 14, height: 1.4),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

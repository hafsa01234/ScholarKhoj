import 'package:flutter/material.dart';

import '../models/scholarship_item.dart';
import '../theme/app_theme.dart';
import '../widgets/form_widgets.dart';
import '../widgets/scholarship_card.dart';
import 'details_screen.dart';

class SavedTab extends StatelessWidget {
  const SavedTab({
    super.key,
    required this.items,
    required this.loading,
    required this.saved,
    required this.onToggleSave,
    required this.onBrowse,
  });

  final List<ScholarshipItem> items;
  final bool loading;
  final Set<String> saved;
  final void Function(String id) onToggleSave;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final mine = items.where((s) => saved.contains(s.id)).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        const Text('Saved',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.6)),
        const SizedBox(height: 4),
        Text(
          mine.isEmpty
              ? 'Nothing saved yet'
              : '${mine.length} ${mine.length == 1 ? 'scholarship' : 'scholarships'} saved',
          style: const TextStyle(fontSize: 14, color: AppColors.muted),
        ),
        const SizedBox(height: 20),
        if (loading)
          const Padding(
            padding: EdgeInsets.only(top: 48),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (mine.isEmpty)
          _Empty(onBrowse: onBrowse)
        else
          for (final s in mine)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ScholarshipCard(
                item: s,
                saved: true,
                onToggle: () => onToggleSave(s.id),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ScholarshipDetailsScreen(
                      item: s,
                      saved: true,
                      onToggleSave: () => onToggleSave(s.id),
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onBrowse});
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration:
                const BoxDecoration(color: Color(0xFFE3F1EA), shape: BoxShape.circle),
            child: const Icon(Icons.bookmark_border_rounded,
                color: AppColors.forest, size: 40),
          ),
          const SizedBox(height: 20),
          const Text('No saved scholarships yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text(
            'Tap the bookmark on any scholarship to keep it here.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, height: 1.4, color: AppColors.muted),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 220,
            child: PrimaryButton(label: 'Browse scholarships', onPressed: onBrowse),
          ),
        ],
      ),
    );
  }
}
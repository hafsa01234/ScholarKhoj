import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/form_widgets.dart';
import 'details_screen.dart';

const _line = Color(0xFFDCE6E0);
const _tile = Color(0xFFE3F1EA);

// Sample scholarships the app knows about.
const _catalog = <ScholarshipInfo>[
  sampleItaly,
  sampleHungary,
  ScholarshipInfo(
    id: 'bologna',
    country: 'Italy',
    level: "Master's",
    title: 'University of Bologna Scholarship',
    funding: 'Fully Funded',
    deadline: '20 December',
  ),
  ScholarshipInfo(
    id: 'chevening',
    country: 'United Kingdom',
    level: "Master's",
    title: 'Chevening Scholarship',
    funding: 'Fully Funded',
    deadline: '5 November',
  ),
  ScholarshipInfo(
    id: 'daad',
    country: 'Germany',
    level: "Master's",
    title: 'DAAD Scholarship',
    funding: 'Fully Funded',
    deadline: '15 November',
  ),
  ScholarshipInfo(
    id: 'pm-award',
    country: 'Bangladesh',
    level: 'Undergraduate',
    title: 'Prime Minister Education Award',
    funding: 'Partial Funding',
    deadline: '20 December',
  ),
];

class SavedTab extends StatelessWidget {
  const SavedTab({
    super.key,
    required this.saved,
    required this.onToggleSave,
    required this.onBrowse,
  });

  final Set<String> saved;
  final void Function(String id) onToggleSave;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('scholarships').snapshots(),
      builder: (context, snap) {
        final docs = snap.data?.docs ?? <QueryDocumentSnapshot<Map<String, dynamic>>>[];
        final live = <ScholarshipInfo>[
          for (final d in docs)
            ScholarshipInfo(
              id: d.id,
              country: (d.data()['country'] ?? '').toString(),
              level: (d.data()['level'] ?? '').toString(),
              title: (d.data()['title'] ?? 'Untitled').toString(),
              funding: (d.data()['funding'] ?? '').toString(),
              deadline: (d.data()['deadline'] ?? '').toString(),
            ),
        ];
        final items =
            [..._catalog, ...live].where((s) => saved.contains(s.id)).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            const Text('Saved',
                style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.6)),
            const SizedBox(height: 4),
            Text(
              items.isEmpty
                  ? 'Nothing saved yet'
                  : '${items.length} ${items.length == 1 ? 'scholarship' : 'scholarships'} saved',
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            if (items.isEmpty)
              _Empty(onBrowse: onBrowse)
            else
              for (final s in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SavedCard(
                    info: s,
                    onOpen: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ScholarshipDetailsScreen(
                          info: s,
                          saved: true,
                          onToggleSave: () => onToggleSave(s.id),
                        ),
                      ),
                    ),
                    onRemove: () => onToggleSave(s.id),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _SavedCard extends StatelessWidget {
  const _SavedCard({required this.info, required this.onOpen, required this.onRemove});
  final ScholarshipInfo info;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: _line),
      ),
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                    color: _tile, borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.school_outlined, color: AppColors.forest, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${info.country.toUpperCase()} · ${info.level.toUpperCase()}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 11, letterSpacing: 0.6, color: AppColors.muted)),
                    const SizedBox(height: 4),
                    Text(info.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800, height: 1.25)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                              color: _tile, borderRadius: BorderRadius.circular(8)),
                          child: Text(info.funding,
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.forest)),
                        ),
                        Text('Deadline: ${info.deadline}',
                            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                customBorder: const CircleBorder(),
                onTap: onRemove,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(color: _tile, shape: BoxShape.circle),
                  child: const Icon(Icons.bookmark_rounded,
                      color: AppColors.forest, size: 22),
                ),
              ),
            ],
          ),
        ),
      ),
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
            decoration: const BoxDecoration(color: _tile, shape: BoxShape.circle),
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
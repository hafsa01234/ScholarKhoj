import 'package:flutter/material.dart';

import '../models/scholarship_item.dart';
import '../theme/app_theme.dart';
import '../widgets/form_widgets.dart';
import '../widgets/search_bar_box.dart';
import 'details_screen.dart';
import 'search_tab.dart';

const _tile = Color(0xFFE3F1EA);

class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.name,
    required this.percent,
    required this.onComplete,
    required this.onSearch,
    required this.onQuick,
    required this.items,
    required this.loading,
    required this.saved,
    required this.onToggleSave,
  });

  final String name;
  final int percent;
  final VoidCallback onComplete;
  final VoidCallback onSearch;
  final void Function(SearchPreset preset) onQuick;
  final List<ScholarshipItem> items;
  final bool loading;
  final Set<String> saved;
  final void Function(String id) onToggleSave;

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  SearchPreset _p({String? country, String? level, String? funding, bool abroad = false}) =>
      SearchPreset(
        stamp: DateTime.now().microsecondsSinceEpoch,
        country: country,
        level: level,
        funding: funding,
        abroad: abroad,
      );

  void _open(BuildContext context, ScholarshipItem s) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScholarshipDetailsScreen(
          item: s,
          saved: saved.contains(s.id),
          onToggleSave: () => onToggleSave(s.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final first = trimmed.isEmpty ? 'there' : trimmed.split(RegExp(r'\s+')).first;
    final upcoming = items.where((s) => s.isUpcoming).toList();
    final featured =
        upcoming.isNotEmpty ? upcoming.first : (items.isNotEmpty ? items.first : null);
    final deadlines = upcoming.take(3).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        Row(
          children: [
            const Text('ScholarKhoj',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
            const Spacer(),
            IconButton(
              onPressed: () => showMessage(context, 'No new notifications.'),
              icon: const Icon(Icons.notifications_none_rounded,
                  color: AppColors.forest, size: 28),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text('$_greeting, $first',
            style: const TextStyle(fontSize: 16, color: AppColors.muted)),
        const SizedBox(height: 6),
        const Text('Where will you go next?',
            style: TextStyle(
                fontSize: 32, fontWeight: FontWeight.w800, height: 1.15, letterSpacing: -0.8)),
        const SizedBox(height: 22),

        SearchBarBox(onTap: onSearch),
        const SizedBox(height: 28),

        const Text('Find your path',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.w500)),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Quick(Icons.public_rounded, 'Abroad', () => onQuick(_p(abroad: true))),
            _Quick(Icons.school_outlined, "Master's", () => onQuick(_p(level: "Master's"))),
            _Quick(Icons.payments_outlined, 'Fully funded',
                () => onQuick(_p(funding: 'Fully Funded'))),
            _Quick(Icons.place_outlined, 'Bangladesh',
                () => onQuick(_p(country: 'Bangladesh'))),
          ],
        ),
        const SizedBox(height: 30),

        if (loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (items.isEmpty)
          const _EmptyNote()
        else ...[
          _Header('A world of opportunity', 'View all', onSearch),
          const SizedBox(height: 14),
          if (featured != null)
            _Featured(
              item: featured,
              saved: saved.contains(featured.id),
              onToggle: () => onToggleSave(featured.id),
              onTap: () => _open(context, featured),
            ),
          if (deadlines.isNotEmpty) ...[
            const SizedBox(height: 30),
            _Header('Keep an eye on these', 'All deadlines', onSearch),
            const SizedBox(height: 14),
            for (final s in deadlines)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _DateRow(s, () => _open(context, s)),
              ),
          ],
          if (items.any((s) => s.isSample)) ...[
            const SizedBox(height: 10),
            const _InfoBox(),
          ],
        ],

        if (percent < 100) ...[
          const SizedBox(height: 16),
          _ProfileNudge(percent: percent, onTap: onComplete),
        ],
      ],
    );
  }
}

// ------------------------------------------------------------------- parts

class _Header extends StatelessWidget {
  const _Header(this.title, this.action, this.onTap);
  final String title;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w500)),
        ),
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
            child: Text(action,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.forest)),
          ),
        ),
      ],
    );
  }
}

class _Quick extends StatelessWidget {
  const _Quick(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Container(
              width: 68,
              height: 56,
              decoration: BoxDecoration(
                color: _tile,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: AppColors.forest, size: 26),
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label,
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _Featured extends StatelessWidget {
  const _Featured({
    required this.item,
    required this.saved,
    required this.onToggle,
    required this.onTap,
  });

  final ScholarshipItem item;
  final bool saved;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = item;
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 150,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF083D2D), Color(0xFF1FA06E)],
                      ),
                    ),
                  ),
                  Center(
                    child: Text(s.code,
                        style: TextStyle(
                            fontSize: 64,
                            fontWeight: FontWeight.w800,
                            color: Colors.white.withValues(alpha: 0.22))),
                  ),
                  if (s.isSample)
                    Positioned(
                      top: 14,
                      left: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text('Sample listing',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                      ),
                    ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onToggle,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                            color: Colors.white, shape: BoxShape.circle),
                        child: Icon(
                          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                          color: AppColors.forest,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${s.country.toUpperCase()} · ${s.level.toUpperCase()}',
                      style: const TextStyle(
                          fontSize: 13, letterSpacing: 0.8, color: AppColors.muted)),
                  const SizedBox(height: 8),
                  Text(s.title,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w600, height: 1.2)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      if (s.funding.isNotEmpty)
                        Container(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                              color: _tile, borderRadius: BorderRadius.circular(10)),
                          child: Text(s.funding,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.forest)),
                        ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('Deadline: ${s.deadlineLong}',
                            textAlign: TextAlign.right,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  const _DateRow(this.item, this.onTap);
  final ScholarshipItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 62,
                decoration: BoxDecoration(
                    color: _tile, borderRadius: BorderRadius.circular(14)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(item.monthLabel,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.forest)),
                    Text(item.dayLabel,
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.forest)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                        '${item.country}${item.level.isEmpty ? '' : ' · ${item.level}'}${item.isSample ? ' · Sample' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        children: [
          Icon(Icons.school_outlined, color: AppColors.forest, size: 34),
          SizedBox(width: 14),
          Expanded(
            child: Text(
              'No scholarships have been added yet. Please check back soon.',
              style: TextStyle(fontSize: 15, height: 1.4, color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _tile,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.forest, size: 22),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('A preview, not a promise',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.forest)),
                SizedBox(height: 6),
                Text(
                  'Some listings, funding and dates are demo data. Always confirm with the official provider.',
                  style: TextStyle(fontSize: 15, height: 1.4, color: Color(0xFF2D4A3E)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileNudge extends StatelessWidget {
  const _ProfileNudge({required this.percent, required this.onTap});
  final int percent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Complete your profile',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('$percent% done · better matches await',
                    style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: percent / 100,
                    minHeight: 6,
                    backgroundColor: AppColors.mint,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onTap,
            child: const Text('Finish',
                style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.forest)),
          ),
        ],
      ),
    );
  }
}
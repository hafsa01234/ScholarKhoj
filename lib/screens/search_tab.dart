import 'package:flutter/material.dart';

import '../models/scholarship_item.dart';
import '../theme/app_theme.dart';
import '../widgets/brand.dart';
import '../widgets/form_widgets.dart';
import '../widgets/scholarship_card.dart';
import 'details_screen.dart';

/// A filter set that Home can hand to the Search tab.
class SearchPreset {
  const SearchPreset({
    required this.stamp,
    this.country,
    this.level,
    this.funding,
    this.abroad = false,
  });

  final int stamp;
  final String? country;
  final String? level;
  final String? funding;
  final bool abroad;
}

class _FilterChip extends StatelessWidget {
  const _FilterChip(this.label, {required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.forest : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? AppColors.forest : AppColors.border),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? Colors.white : AppColors.ink)),
      ),
    );
  }
}

class SearchTab extends StatefulWidget {
  const SearchTab({
    super.key,
    required this.items,
    required this.loading,
    required this.focusNode,
    required this.saved,
    required this.onToggleSave,
    this.preset,
  });

  final List<ScholarshipItem> items;
  final bool loading;
  final FocusNode focusNode;
  final Set<String> saved;
  final void Function(String id) onToggleSave;
  final SearchPreset? preset;

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final _controller = TextEditingController();
  String? _country;
  String? _level;
  String? _subject;
  String? _funding;
  bool _abroad = false;
  bool _alphabetical = false;

  @override
  void didUpdateWidget(covariant SearchTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    final p = widget.preset;
    if (p != null && p.stamp != oldWidget.preset?.stamp) {
      _controller.clear();
      _country = p.country;
      _level = p.level;
      _funding = p.funding;
      _subject = null;
      _abroad = p.abroad;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int get _activeFilters =>
      [_country, _level, _subject, _funding].where((e) => e != null).length +
      (_abroad ? 1 : 0);

  List<ScholarshipItem> get _results {
    final q = _controller.text.trim().toLowerCase();
    final list = widget.items.where((s) {
      if (_country != null && s.country != _country) return false;
      if (_level != null && s.level != _level) return false;
      if (_subject != null && s.subject != _subject) return false;
      if (_funding != null && s.funding != _funding) return false;
      if (_abroad && s.country.toLowerCase() == 'bangladesh') return false;
      if (q.isEmpty) return true;
      return '${s.title} ${s.country} ${s.level} ${s.subject} ${s.funding}'
          .toLowerCase()
          .contains(q);
    }).toList();
    if (_alphabetical) list.sort((a, b) => a.title.compareTo(b.title));
    return list;
  }

  List<String> _distinct(Iterable<String> values) =>
      (values.where((e) => e.isNotEmpty).toSet().toList()..sort());

  void _clearFilters() => setState(() {
        _country = null;
        _level = null;
        _subject = null;
        _funding = null;
        _abroad = false;
      });

  void _open(ScholarshipItem s) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScholarshipDetailsScreen(
          item: s,
          saved: widget.saved.contains(s.id),
          onToggleSave: () => widget.onToggleSave(s.id),
        ),
      ),
    );
  }

  Future<void> _openFilters() async {
    String? country = _country;
    String? level = _level;
    String? subject = _subject;
    String? funding = _funding;
    bool abroad = _abroad;

    final countries = _distinct(widget.items.map((s) => s.country));
    final levels = _distinct(widget.items.map((s) => s.level));
    final subjects = _distinct(widget.items.map((s) => s.subject));
    final fundings = _distinct(widget.items.map((s) => s.funding));

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          Widget group(String title, List<String> options, String? value,
              void Function(String?) pick) {
            if (options.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final o in options)
                      _FilterChip(
                        o,
                        selected: value == o,
                        onTap: () => setSheet(() => pick(value == o ? null : o)),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            );
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(
                24, 22, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Filters',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                      ),
                      TextButton(
                        onPressed: () => setSheet(() {
                          country = null;
                          level = null;
                          subject = null;
                          funding = null;
                          abroad = false;
                        }),
                        child: const Text('Clear all',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, color: AppColors.forest)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  group('Country', countries, country, (v) => country = v),
                  group('Degree level', levels, level, (v) => level = v),
                  group('Subject / field', subjects, subject, (v) => subject = v),
                  group('Funding type', fundings, funding, (v) => funding = v),
                  group('Location', const ['Outside Bangladesh'],
                      abroad ? 'Outside Bangladesh' : null, (v) => abroad = v != null),
                  PrimaryButton(
                    label: 'Show results',
                    onPressed: () {
                      setState(() {
                        _country = country;
                        _level = level;
                        _subject = subject;
                        _funding = funding;
                        _abroad = abroad;
                      });
                      Navigator.of(ctx).pop();
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        Row(
          children: [
            const BrandMark(size: 40),
            const Expanded(
              child: Center(
                child: Text('Find scholarships',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(width: 40),
          ],
        ),
        const SizedBox(height: 18),

        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: widget.focusNode,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search title, country, subject...',
                  prefixIcon:
                      const Icon(Icons.search_rounded, color: AppColors.muted, size: 22),
                  suffixIcon: _controller.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: AppColors.muted, size: 20),
                          onPressed: () => setState(_controller.clear),
                        ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _openFilters,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: AppColors.forest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.tune_rounded, color: Colors.white, size: 24),
                  ),
                  if (_activeFilters > 0)
                    Positioned(
                      top: -5,
                      right: -5,
                      child: Container(
                        width: 20,
                        height: 20,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                            color: Color(0xFFE5484D), shape: BoxShape.circle),
                        child: Text('$_activeFilters',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800)),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        const Text('Quick filters',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChip('All', selected: _activeFilters == 0, onTap: _clearFilters),
              const SizedBox(width: 8),
              _FilterChip("Master's",
                  selected: _level == "Master's",
                  onTap: () => setState(
                      () => _level = _level == "Master's" ? null : "Master's")),
              const SizedBox(width: 8),
              _FilterChip('Undergraduate',
                  selected: _level == 'Undergraduate',
                  onTap: () => setState(() =>
                      _level = _level == 'Undergraduate' ? null : 'Undergraduate')),
              const SizedBox(width: 8),
              _FilterChip('Fully Funded',
                  selected: _funding == 'Fully Funded',
                  onTap: () => setState(() =>
                      _funding = _funding == 'Fully Funded' ? null : 'Fully Funded')),
            ],
          ),
        ),
        const SizedBox(height: 26),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('All scholarships',
                      style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
                  const SizedBox(height: 4),
                  Text(
                    '${results.length} ${results.length == 1 ? 'scholarship' : 'scholarships'} found',
                    style: const TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                setState(() => _alphabetical = !_alphabetical);
                showMessage(context,
                    _alphabetical ? 'Sorted A to Z.' : 'Sorted by nearest deadline.');
              },
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(Icons.swap_vert_rounded,
                    size: 24,
                    color: _alphabetical ? AppColors.forest : AppColors.muted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (widget.loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (widget.items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                Icon(Icons.school_outlined, size: 44, color: AppColors.forest),
                SizedBox(height: 12),
                Text('No scholarships yet',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                SizedBox(height: 4),
                Text('New listings will appear here soon.',
                    style: TextStyle(color: AppColors.muted, fontSize: 13)),
              ],
            ),
          )
        else if (results.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                const Icon(Icons.search_off_rounded, size: 44, color: AppColors.forest),
                const SizedBox(height: 12),
                const Text('No scholarships found',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('Try a different word or clear your filters.',
                    style: TextStyle(color: AppColors.muted, fontSize: 13)),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: () {
                    _controller.clear();
                    _clearFilters();
                  },
                  child: const Text('Clear search and filters',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, color: AppColors.forest)),
                ),
              ],
            ),
          )
        else
          for (final s in results)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: ScholarshipCard(
                item: s,
                saved: widget.saved.contains(s.id),
                onToggle: () => widget.onToggleSave(s.id),
                onTap: () => _open(s),
              ),
            ),
      ],
    );
  }
}
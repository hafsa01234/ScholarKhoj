import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/scholarship_item.dart';
import '../theme/app_theme.dart';
import '../widgets/form_widgets.dart';

class ScholarshipDetailsScreen extends StatefulWidget {
  const ScholarshipDetailsScreen({
    super.key,
    required this.item,
    required this.saved,
    required this.onToggleSave,
  });

  final ScholarshipItem item;
  final bool saved;
  final VoidCallback onToggleSave;

  @override
  State<ScholarshipDetailsScreen> createState() => _ScholarshipDetailsScreenState();
}

class _ScholarshipDetailsScreenState extends State<ScholarshipDetailsScreen> {
  late bool _saved = widget.saved;

  Future<void> _visit(String url) async {
    if (url.trim().isEmpty) {
      showMessage(context, 'No official link has been added yet.', error: true);
      return;
    }
    var u = url.trim();
    if (!u.startsWith('http')) u = 'https://$u';
    final uri = Uri.tryParse(u);
    try {
      final ok = uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        showMessage(context, 'Could not open the link.', error: true);
      }
    } catch (_) {
      if (mounted) showMessage(context, 'Could not open the link.', error: true);
    }
  }

  List<String> _lines(String text) =>
      text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  @override
  Widget build(BuildContext context) {
    final s = widget.item;
    final c = context.c;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: c.bg,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: PrimaryButton(
            label: 'Visit official website',
            onPressed: () => _visit(s.applicationUrl),
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header
          SizedBox(
            height: 220,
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
                  child: Container(
                    width: 92,
                    height: 92,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: Text(s.code,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w800)),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          _RoundBtn(
                            icon: Icons.arrow_back_rounded,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          const Spacer(),
                          _RoundBtn(
                            icon: _saved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            onTap: () {
                              widget.onToggleSave();
                              setState(() => _saved = !_saved);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${s.country.toUpperCase()} · ${s.level.toUpperCase()}',
                    style: TextStyle(fontSize: 13, letterSpacing: 0.8, color: c.muted)),
                const SizedBox(height: 8),
                Text(s.title,
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w800, height: 1.15)),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (s.funding.isNotEmpty) _Pill(s.funding, bg: c.brandSoft, fg: c.brand),
                    if (s.subject.isNotEmpty) _Pill(s.subject, bg: c.field, fg: c.muted),
                    if (s.isSample)
                      _Pill('Sample listing',
                          bg: dark ? const Color(0xFF3A2E10) : const Color(0xFFFFF3D6),
                          fg: dark ? const Color(0xFFF2C14E) : const Color(0xFF9A6A00)),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                        child: _InfoTile(
                            s.isClosed ? 'Deadline (closed)' : 'Deadline', s.deadlineLong)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _InfoTile('Study level',
                            s.level.isEmpty ? 'Not set' : s.level)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                        child: _InfoTile(
                            'Subject', s.subject.isEmpty ? 'All fields' : s.subject)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _InfoTile(
                            'Funding', s.funding.isEmpty ? 'Not set' : s.funding)),
                  ],
                ),
                const SizedBox(height: 26),
                _Section('About this scholarship', s.description, bullets: false),
                _Section('Eligibility requirements', s.eligibility,
                    bullets: true, lines: _lines(s.eligibility)),
                _Section('Benefits', s.benefits, bullets: true, lines: _lines(s.benefits)),
                if (s.isSample)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: c.brandSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, color: c.brand, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'A preview, not a promise. This is demo data. Always confirm details with the official provider.',
                            style: TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                color: c.ink.withValues(alpha: 0.85)),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.text, {required this.bullets, this.lines = const []});
  final String title;
  final String text;
  final bool bullets;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          if (text.trim().isEmpty)
            Text('Not provided yet.', style: TextStyle(fontSize: 15, color: c.muted))
          else if (bullets)
            for (final l in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.check_circle_outline_rounded,
                          color: AppColors.accent, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(l, style: const TextStyle(fontSize: 15, height: 1.4))),
                  ],
                ),
              )
          else
            Text(text,
                style: TextStyle(
                    fontSize: 15, height: 1.5, color: c.ink.withValues(alpha: 0.82))),
        ],
      ),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  const _RoundBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Icon(icon, color: AppColors.forest, size: 24),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, {required this.bg, required this.fg});
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Text(text,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: c.muted)),
          const SizedBox(height: 4),
          Text(value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

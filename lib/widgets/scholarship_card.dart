import 'package:flutter/material.dart';

import '../models/scholarship_item.dart';
import '../theme/app_theme.dart';

class BookmarkButton extends StatelessWidget {
  const BookmarkButton({super.key, required this.saved, required this.onTap});
  final bool saved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
            color: AppColors.mint, borderRadius: BorderRadius.circular(14)),
        child: Icon(
          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          color: AppColors.forest,
          size: 22,
        ),
      ),
    );
  }
}

class InfoChip extends StatelessWidget {
  const InfoChip(this.text, {super.key, required this.bg, required this.fg});
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(text,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}

class ScholarshipCard extends StatelessWidget {
  const ScholarshipCard({
    super.key,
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
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 50,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: s.tileBg, borderRadius: BorderRadius.circular(14)),
                child: Text(s.code,
                    style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w800, color: s.tileFg)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(s.country.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 11,
                                  letterSpacing: 0.6,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.forest)),
                        ),
                        if (s.isSample) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                                color: const Color(0xFFF0F2F1),
                                borderRadius: BorderRadius.circular(8)),
                            child: const Text('SAMPLE',
                                style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.muted)),
                          ),
                        ],
                        const Spacer(),
                        BookmarkButton(saved: saved, onTap: onToggle),
                      ],
                    ),
                    Text(s.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800, height: 1.25)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (s.level.isNotEmpty)
                          InfoChip(s.level,
                              bg: const Color(0xFFF0F2F1), fg: AppColors.muted),
                        if (s.funding.isNotEmpty)
                          InfoChip(s.funding, bg: AppColors.mint, fg: AppColors.forest),
                        if (s.subject.isNotEmpty)
                          InfoChip(s.subject,
                              bg: const Color(0xFFF0F2F1), fg: AppColors.muted),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.access_time_rounded,
                            size: 16, color: AppColors.muted),
                        const SizedBox(width: 6),
                        Text(s.isClosed ? 'Closed' : 'Deadline',
                            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                        const Spacer(),
                        Text(s.deadlineShort,
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
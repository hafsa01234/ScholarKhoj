import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/form_widgets.dart';

class ScholarshipInfo {
  const ScholarshipInfo({
    required this.id,
    required this.country,
    required this.level,
    required this.title,
    required this.funding,
    required this.deadline,
    this.photo,
  });

  final String id;
  final String country;
  final String level;
  final String title;
  final String funding;
  final String deadline;
  final String? photo;
}

// Sample data. Later this will come from Firestore.
const sampleItaly = ScholarshipInfo(
  id: 'sample-italy',
  country: 'Italy',
  level: "Master's",
  title: 'Italy Graduate Award',
  funding: 'Fully Funded',
  deadline: '20 December',
  photo: 'assets/images/italy.png',
);

const sampleHungary = ScholarshipInfo(
  id: 'sample-hungary',
  country: 'Hungary',
  level: "Master's",
  title: 'Hungary Study Grant',
  funding: 'To be confirmed',
  deadline: '15 January',
);

class ScholarshipDetailsScreen extends StatefulWidget {
  const ScholarshipDetailsScreen({
    super.key,
    required this.info,
    required this.saved,
    required this.onToggleSave,
  });

  final ScholarshipInfo info;
  final bool saved;
  final VoidCallback onToggleSave;

  @override
  State<ScholarshipDetailsScreen> createState() => _ScholarshipDetailsScreenState();
}

class _ScholarshipDetailsScreenState extends State<ScholarshipDetailsScreen> {
  late bool _saved = widget.saved;

  @override
  Widget build(BuildContext context) {
    final s = widget.info;
    final photo = s.photo;

    return Scaffold(
      backgroundColor: AppColors.mintLight,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: PrimaryButton(
            label: 'Visit official website',
            onPressed: () =>
                showMessage(context, 'Official links will be added with real data.'),
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Photo + back + bookmark
          SizedBox(
            height: 260,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (photo == null)
                  const _Fallback()
                else
                  Image.asset(photo,
                      fit: BoxFit.cover, errorBuilder: (_, __, ___) => const _Fallback()),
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
                    style: const TextStyle(
                        fontSize: 13, letterSpacing: 0.8, color: AppColors.muted)),
                const SizedBox(height: 8),
                Text(s.title,
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w800, height: 1.15)),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Pill(s.funding, bg: const Color(0xFFE3F1EA), fg: AppColors.forest),
                    const _Pill('Sample listing',
                        bg: Color(0xFFF0F2F1), fg: AppColors.muted),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(child: _InfoTile('Deadline', s.deadline)),
                    const SizedBox(width: 12),
                    Expanded(child: _InfoTile('Study level', s.level)),
                  ],
                ),
                const SizedBox(height: 26),
                const Text('About this scholarship',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const Text(
                  'This is an illustrative listing that shows how a scholarship page will look in ScholarKhoj. Real programmes will list eligibility, benefits and how to apply.',
                  style: TextStyle(fontSize: 15, height: 1.5, color: Color(0xFF3E5A4F)),
                ),
                const SizedBox(height: 24),
                const Text('Typical documents (sample)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                const _Bullet('Academic transcripts'),
                const _Bullet('A statement of purpose'),
                const _Bullet('Passport or national ID'),
                const _Bullet('Language test score, if required'),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F1EA),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded, color: AppColors.forest, size: 22),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'A preview, not a promise. Funding and dates are demo data. Always confirm with the official provider.',
                          style: TextStyle(
                              fontSize: 14, height: 1.4, color: Color(0xFF2D4A3E)),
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

class _Fallback extends StatelessWidget {
  const _Fallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE9B99C), Color(0xFFB9714F)],
        ),
      ),
      child: const Center(
        child: Icon(Icons.account_balance_rounded, size: 80, color: Colors.white70),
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
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE6E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 4),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline_rounded,
              color: AppColors.accent, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
  }
}
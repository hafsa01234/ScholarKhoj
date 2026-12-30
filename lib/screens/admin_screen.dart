import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/form_widgets.dart';

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

String _formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// Turns whatever is stored as the deadline into text for the admin list.
String _deadlineText(dynamic raw) {
  if (raw is Timestamp) return _formatDate(raw.toDate());
  if (raw is String && raw.trim().isNotEmpty) {
    final parsed = DateTime.tryParse(raw);
    return parsed == null ? raw : _formatDate(parsed);
  }
  return 'Not announced';
}

/// Adds https:// when the admin forgets it, so the link can open.
String _cleanUrl(String input) {
  final s = input.trim();
  if (s.isEmpty) return '';
  if (s.startsWith('http://') || s.startsWith('https://')) return s;
  return 'https://$s';
}

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('scholarships');

  Future<void> _openForm(BuildContext context,
      {String? id, Map<String, dynamic>? data}) async {
    String v(String k) => (data?[k] ?? '').toString();

    final title = TextEditingController(text: v('title'));
    final country = TextEditingController(text: v('country'));
    final level = TextEditingController(text: v('level'));
    final subject = TextEditingController(text: v('subject'));
    final funding = TextEditingController(text: v('funding'));
    final description = TextEditingController(text: v('description'));
    final eligibility = TextEditingController(text: v('eligibility'));
    final benefits = TextEditingController(text: v('benefits'));
    final applicationUrl = TextEditingController(text: v('applicationUrl'));

    // The deadline is a real date now (not free text).
    DateTime? initialDeadline;
    final rawDeadline = data?['deadline'];
    if (rawDeadline is Timestamp) {
      initialDeadline = rawDeadline.toDate();
    } else if (rawDeadline is String) {
      initialDeadline = DateTime.tryParse(rawDeadline);
    }
    final deadline = ValueNotifier<DateTime?>(initialDeadline);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(id == null ? 'Add scholarship' : 'Edit scholarship',
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 18),
              AppTextField(
                  label: 'Title',
                  hint: 'e.g. Italy Graduate Award',
                  controller: title,
                  icon: Icons.school_outlined),
              const SizedBox(height: 14),
              AppTextField(
                  label: 'Country',
                  hint: 'e.g. Italy',
                  controller: country,
                  icon: Icons.public_rounded),
              const SizedBox(height: 14),
              AppTextField(
                  label: 'Study level',
                  hint: "e.g. Master's",
                  controller: level,
                  icon: Icons.menu_book_outlined),
              const SizedBox(height: 14),
              AppTextField(
                  label: 'Subject',
                  hint: 'e.g. Engineering, or All fields',
                  controller: subject,
                  icon: Icons.category_outlined),
              const SizedBox(height: 14),
              AppTextField(
                  label: 'Funding',
                  hint: 'e.g. Fully Funded',
                  controller: funding,
                  icon: Icons.payments_outlined),
              const SizedBox(height: 14),
              _DateField(label: 'Deadline', value: deadline),
              const SizedBox(height: 14),
              _LongTextField(
                  label: 'Description',
                  hint: 'A short summary shown on the card and details page',
                  controller: description,
                  lines: 4),
              const SizedBox(height: 14),
              _LongTextField(
                  label: 'Eligibility requirements',
                  hint: 'Who can apply?',
                  controller: eligibility,
                  lines: 4),
              const SizedBox(height: 14),
              _LongTextField(
                  label: 'Benefits',
                  hint: 'Tuition, stipend, travel, etc.',
                  controller: benefits,
                  lines: 4),
              const SizedBox(height: 14),
              AppTextField(
                  label: 'Official website',
                  hint: 'https://...',
                  controller: applicationUrl,
                  icon: Icons.link_rounded),
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Save',
                onPressed: () async {
                  if (title.text.trim().isEmpty ||
                      country.text.trim().isEmpty) {
                    showMessage(ctx, 'Title and country are required.',
                        error: true);
                    return;
                  }
                  final d = deadline.value;
                  final payload = <String, dynamic>{
                    'title': title.text.trim(),
                    'country': country.text.trim(),
                    'level': level.text.trim(),
                    'subject': subject.text.trim(),
                    'funding': funding.text.trim(),
                    'deadline': d == null
                        ? null
                        : Timestamp.fromDate(DateTime(d.year, d.month, d.day)),
                    'description': description.text.trim(),
                    'eligibility': eligibility.text.trim(),
                    'benefits': benefits.text.trim(),
                    'applicationUrl': _cleanUrl(applicationUrl.text),
                  };
                  try {
                    if (id == null) {
                      payload['createdAt'] = FieldValue.serverTimestamp();
                      await _col.add(payload);
                    } else {
                      await _col.doc(id).update(payload);
                    }
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    if (context.mounted) {
                      showMessage(context,
                          id == null ? 'Scholarship added.' : 'Changes saved.');
                    }
                  } catch (_) {
                    if (ctx.mounted) {
                      showMessage(ctx, 'Could not save. Admin access is required.',
                          error: true);
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );

    title.dispose();
    country.dispose();
    level.dispose();
    subject.dispose();
    funding.dispose();
    description.dispose();
    eligibility.dispose();
    benefits.dispose();
    applicationUrl.dispose();
    deadline.dispose();
  }

  Future<void> _delete(BuildContext context, String id, String title) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete scholarship?'),
        content: Text('"$title" will be removed for everyone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete',
                style: TextStyle(color: Color(0xFFB3261E))),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _col.doc(id).delete();
      if (context.mounted) showMessage(context, 'Deleted.');
    } catch (_) {
      if (context.mounted) {
        showMessage(context, 'Could not delete. Admin access is required.',
            error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.mintLight,
        surfaceTintColor: Colors.transparent,
        title: const Text('Admin dashboard',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        backgroundColor: AppColors.forest,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _col.snapshots(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Could not load scholarships. Check that the Firestore rules are published.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data!.docs.toList()
            ..sort((a, b) => (a.data()['title'] ?? '')
                .toString()
                .compareTo((b.data()['title'] ?? '').toString()));

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
            children: [
              const Text('Manage scholarships',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('${docs.length} in the database · visible to admins only',
                  style: const TextStyle(fontSize: 13, color: AppColors.muted)),
              const SizedBox(height: 18),
              if (docs.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(
                    child: Text('No scholarships yet. Tap Add to create one.',
                        style: TextStyle(color: AppColors.muted)),
                  ),
                ),
              for (final d in docs)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFDCE6E0)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                '${(d.data()['country'] ?? '').toString().toUpperCase()} · ${(d.data()['level'] ?? '').toString().toUpperCase()}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 11,
                                    letterSpacing: 0.6,
                                    color: AppColors.muted)),
                            const SizedBox(height: 4),
                            Text((d.data()['title'] ?? 'Untitled').toString(),
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Text(
                                '${d.data()['funding'] ?? ''} · Deadline: ${_deadlineText(d.data()['deadline'])}',
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.muted)),
                            if ((d.data()['description'] ?? '')
                                .toString()
                                .isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(d.data()['description'].toString(),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 12, color: AppColors.muted)),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit',
                        onPressed: () =>
                            _openForm(context, id: d.id, data: d.data()),
                        icon: const Icon(Icons.edit_outlined,
                            color: AppColors.forest),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        onPressed: () => _delete(
                            context,
                            d.id,
                            (d.data()['title'] ?? 'this scholarship')
                                .toString()),
                        icon: const Icon(Icons.delete_outline_rounded,
                            color: Color(0xFFB3261E)),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// A multi-line text box for long text (description, eligibility, benefits).
class _LongTextField extends StatelessWidget {
  const _LongTextField({
    required this.label,
    required this.hint,
    required this.controller,
    this.lines = 4,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final int lines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          minLines: lines,
          maxLines: lines + 4,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: const Color(0xFFF4F7F5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}

/// A tap-to-pick date field. Shows "Select date" until a date is chosen.
class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.value});

  final String label;
  final ValueNotifier<DateTime?> value;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: value.value ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) value.value = picked;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        ValueListenableBuilder<DateTime?>(
          valueListenable: value,
          builder: (context, date, _) => InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _pick(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F7F5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_outlined, color: AppColors.muted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      date == null ? 'Select date' : _formatDate(date),
                      style: TextStyle(
                          fontSize: 16,
                          color: date == null ? AppColors.muted : Colors.black87),
                    ),
                  ),
                  if (date != null)
                    GestureDetector(
                      onTap: () => value.value = null,
                      child: const Icon(Icons.close_rounded,
                          size: 20, color: AppColors.muted),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
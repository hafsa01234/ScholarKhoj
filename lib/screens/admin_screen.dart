import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/form_widgets.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('scholarships');

  Future<void> _openForm(BuildContext context,
      {String? id, Map<String, dynamic>? data}) async {
    String v(String k) => (data?[k] as String?) ?? '';
    final title = TextEditingController(text: v('title'));
    final country = TextEditingController(text: v('country'));
    final level = TextEditingController(text: v('level'));
    final funding = TextEditingController(text: v('funding'));
    final deadline = TextEditingController(text: v('deadline'));

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding:
            EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(id == null ? 'Add scholarship' : 'Edit scholarship',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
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
                  label: 'Funding',
                  hint: 'e.g. Fully Funded',
                  controller: funding,
                  icon: Icons.payments_outlined),
              const SizedBox(height: 14),
              AppTextField(
                  label: 'Deadline',
                  hint: 'e.g. 20 December',
                  controller: deadline,
                  icon: Icons.event_outlined),
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Save',
                onPressed: () async {
                  if (title.text.trim().isEmpty || country.text.trim().isEmpty) {
                    showMessage(ctx, 'Title and country are required.', error: true);
                    return;
                  }
                  final payload = <String, dynamic>{
                    'title': title.text.trim(),
                    'country': country.text.trim(),
                    'level': level.text.trim(),
                    'funding': funding.text.trim(),
                    'deadline': deadline.text.trim(),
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
                      showMessage(context, id == null ? 'Scholarship added.' : 'Changes saved.');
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
    funding.dispose();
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
              onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete', style: TextStyle(color: Color(0xFFB3261E))),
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
        showMessage(context, 'Could not delete. Admin access is required.', error: true);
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
            ..sort((a, b) => ((a.data()['title'] as String?) ?? '')
                .compareTo((b.data()['title'] as String?) ?? ''));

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
                                '${d.data()['funding'] ?? ''} · Deadline: ${d.data()['deadline'] ?? ''}',
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.muted)),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit',
                        onPressed: () => _openForm(context, id: d.id, data: d.data()),
                        icon: const Icon(Icons.edit_outlined, color: AppColors.forest),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        onPressed: () => _delete(
                            context, d.id, (d.data()['title'] ?? 'this scholarship').toString()),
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
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/scholarship_item.dart';
import '../theme/app_theme.dart';
import '../widgets/brand.dart';
import '../widgets/form_widgets.dart';
import '../widgets/theme_mode_selector.dart';
import 'admin_screen.dart';
import 'home_tab.dart';
import 'saved_tab.dart';
import 'search_tab.dart';
import '../services/notification_service.dart';
import '../widgets/reminder_sync.dart';

// ------------------------------------------------------------------- helpers

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts[1][0]).toUpperCase();
}

Map<String, dynamic> prefsOf(Map<String, dynamic>? data) =>
    (data?['preferences'] as Map<String, dynamic>?) ?? <String, dynamic>{};

int profilePercent(String name, String email, Map<String, dynamic>? data) {
  final prefs = prefsOf(data);
  String p(String k) => ((prefs[k] as String?) ?? '').trim();
  final filled = [name, email, p('studyLevel'), p('funding'), p('countries'), p('subject')]
      .where((s) => s.trim().isNotEmpty)
      .length;
  return (filled / 6 * 100).round();
}

// --------------------------------------------------------------- HomeScreen

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final _searchFocus = FocusNode();
  SearchPreset? _preset;

  final String? _uid = FirebaseAuth.instance.currentUser?.uid;
  late final Stream<DocumentSnapshot<Map<String, dynamic>>>? _userStream = _uid == null
      ? null
      : FirebaseFirestore.instance.collection('users').doc(_uid).snapshots();
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _scholarshipStream =
      FirebaseFirestore.instance.collection('scholarships').snapshots();

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => _tab = 1);
    WidgetsBinding.instance.addPostFrameCallback((_) => _searchFocus.requestFocus());
  }

  void _openPreset(SearchPreset p) => setState(() {
        _preset = p;
        _tab = 1;
      });

  Future<void> _toggleSave(String uid, String id, bool isSaved,
      {bool quiet = false}) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'saved': isSaved ? FieldValue.arrayRemove([id]) : FieldValue.arrayUnion([id]),
      }, SetOptions(merge: true));
      if (!mounted || quiet) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(isSaved ? 'Removed from saved' : 'Saved',
              style: const TextStyle(color: Colors.white)),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.forest,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          action: SnackBarAction(
            label: 'UNDO',
            textColor: const Color(0xFF9BE3C3),
            onPressed: () => _toggleSave(uid, id, !isSaved, quiet: true),
          ),
        ));
    } catch (_) {
      if (mounted) showMessage(context, 'Could not update saved list.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final userStream = _userStream;
    if (user == null || userStream == null) return const SizedBox.shrink();

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: userStream,
      builder: (context, userSnap) {
        final data = userSnap.data?.data();
        final name = (data?['name'] as String?) ?? user.displayName ?? 'Student';
        final email = user.email ?? '';
        final saved = ((data?['saved'] as List?) ?? const <dynamic>[])
            .map((e) => e.toString())
            .toSet();
        void toggleSave(String id) => _toggleSave(user.uid, id, saved.contains(id));

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _scholarshipStream,
          builder: (context, schSnap) {
            final loading = !schSnap.hasData && !schSnap.hasError;
            final items = schSnap.hasData
                ? ScholarshipItem.listFrom(schSnap.data!)
                : <ScholarshipItem>[];

            final pages = <Widget>[
              HomeTab(
                name: name,
                percent: profilePercent(name, email, data),
                onComplete: () => _showEditProfile(
                  context,
                  uid: user.uid,
                  name: name,
                  prefs: prefsOf(data),
                ),
                onSearch: _openSearch,
                onQuick: _openPreset,
                items: items,
                loading: loading,
                saved: saved,
                onToggleSave: toggleSave,
              ),
              SearchTab(
                items: items,
                loading: loading,
                focusNode: _searchFocus,
                saved: saved,
                onToggleSave: toggleSave,
                preset: _preset,
              ),
              SavedTab(
                items: items,
                loading: loading,
                saved: saved,
                onToggleSave: toggleSave,
                onBrowse: () => setState(() => _tab = 1),
              ),
              _ProfileTab(
                uid: user.uid,
                data: data,
                name: name,
                email: email,
                onLogout: () => FirebaseAuth.instance.signOut(),
              ),
            ];

            return Scaffold(
              body: Stack(
                children: [
                  SafeArea(child: IndexedStack(index: _tab, children: pages)),
                  ReminderSync(items: items, saved: saved),
                ],
              ),
              // Colors come from the app theme (light and dark).
              bottomNavigationBar: NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: (i) => setState(() => _tab = i),
                destinations: const [
                  NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: 'Home'),
                  NavigationDestination(
                      icon: Icon(Icons.search_rounded),
                      selectedIcon: Icon(Icons.search_rounded),
                      label: 'Search'),
                  NavigationDestination(
                      icon: Icon(Icons.bookmark_border_rounded),
                      selectedIcon: Icon(Icons.bookmark_rounded),
                      label: 'Saved'),
                  NavigationDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: 'Profile'),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ---------------------------------------------------------------- Profile tab

class _Avatar extends StatelessWidget {
  const _Avatar(this.text, {this.size = 44, this.fill = AppColors.forest});
  final String text;
  final double size;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFBFE6D4), width: 3),
      ),
      child: Text(text,
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.w800, fontSize: size * 0.34)),
    );
  }
}

Future<void> _showEditProfile(
  BuildContext context, {
  required String uid,
  required String name,
  required Map<String, dynamic> prefs,
}) async {
  String p(String k) => (prefs[k] as String?) ?? '';
  final nameC = TextEditingController(text: name);
  final levelC = TextEditingController(text: p('studyLevel'));
  final fundingC = TextEditingController(text: p('funding'));
  final countriesC = TextEditingController(text: p('countries'));
  final subjectC = TextEditingController(text: p('subject'));

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.c.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Edit profile',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 18),
            AppTextField(
              label: 'Full name',
              hint: 'Enter your full name',
              controller: nameC,
              icon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Study level',
              hint: "e.g. Master's",
              controller: levelC,
              icon: Icons.school_outlined,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Funding',
              hint: 'e.g. Fully Funded',
              controller: fundingC,
              icon: Icons.payments_outlined,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Countries',
              hint: 'e.g. Italy, Germany',
              controller: countriesC,
              icon: Icons.public_rounded,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Subject',
              hint: 'e.g. Computer Science',
              controller: subjectC,
              icon: Icons.menu_book_outlined,
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              label: 'Save',
              onPressed: () async {
                final newName = nameC.text.trim();
                if (newName.isEmpty) {
                  showMessage(ctx, 'Name cannot be empty.', error: true);
                  return;
                }
                try {
                  await FirebaseFirestore.instance.collection('users').doc(uid).set({
                    'name': newName,
                    'preferences': {
                      'studyLevel': levelC.text.trim(),
                      'funding': fundingC.text.trim(),
                      'countries': countriesC.text.trim(),
                      'subject': subjectC.text.trim(),
                    },
                  }, SetOptions(merge: true));
                  await FirebaseAuth.instance.currentUser?.updateDisplayName(newName);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                } catch (_) {
                  if (ctx.mounted) {
                    showMessage(ctx, 'Could not save. Please try again.', error: true);
                  }
                }
              },
            ),
          ],
        ),
      ),
    ),
  );
}

class _PrefTile extends StatelessWidget {
  const _PrefTile(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final empty = value.isEmpty;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.field,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: c.muted)),
          const SizedBox(height: 4),
          Text(empty ? 'Not set' : value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: empty ? c.muted : c.ink)),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile(this.icon, this.title, this.subtitle, {required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: c.brandSoft, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: c.brand, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: c.muted)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.muted),
          ],
        ),
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({
    required this.uid,
    required this.data,
    required this.name,
    required this.email,
    required this.onLogout,
  });

  final String uid;
  final Map<String, dynamic>? data;
  final String name;
  final String email;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final danger = dark ? const Color(0xFFFF8A80) : const Color(0xFF9B2C2C);

    final prefs = prefsOf(data);
    String pref(String k) => ((prefs[k] as String?) ?? '').trim();
    final level = pref('studyLevel');
    final funding = pref('funding');
    final countries = pref('countries');
    final subject = pref('subject');
    final percent = profilePercent(name, email, data);
    final isAdmin = data?['role'] == 'admin';

    void edit() => _showEditProfile(context, uid: uid, name: name, prefs: prefs);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        Row(
          children: [
            const BrandMark(size: 40),
            const Expanded(
              child: Center(
                child: Text('Profile',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => showMessage(context, 'Settings coming soon.'),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.border),
                ),
                child: Icon(Icons.settings_outlined, size: 21, color: c.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF083D2D),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              _Avatar(initialsOf(name), size: 64, fill: const Color(0xFF2E8B6A)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFFBFE6D4), fontSize: 13)),
                    const SizedBox(height: 6),
                    Text('✓  Profile $percent% complete',
                        style: const TextStyle(color: Color(0xFFBFE6D4), fontSize: 11)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: edit,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.edit_outlined, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('YOUR INTERESTS',
                            style: TextStyle(
                                fontSize: 11,
                                letterSpacing: 1,
                                fontWeight: FontWeight.w700,
                                color: c.muted)),
                        const SizedBox(height: 4),
                        const Text('Scholarship preferences',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3)),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: edit,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                      child: Text('Edit',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: c.brand)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _PrefTile('Study level', level)),
                  const SizedBox(width: 10),
                  Expanded(child: _PrefTile('Funding', funding)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _PrefTile('Countries', countries)),
                  const SizedBox(width: 10),
                  Expanded(child: _PrefTile('Subject', subject)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Light / Dark / Auto switch
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.border),
          ),
          child: const ThemeModeSelector(),
        ),
        const SizedBox(height: 16),

        Material(
          color: c.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: c.border),
          ),
          child: Column(
            children: [
              _MenuTile(Icons.person_outline_rounded, 'Personal information',
                  'Name, email and education',
                  onTap: edit),
              Divider(height: 1, color: c.border),
              _MenuTile(Icons.notifications_none_rounded, 'Notifications',
                  'Deadline reminders and updates',
                  onTap: () async {
                    final ok = await NotificationService.instance.showTest();
                    if (context.mounted) {
                      showMessage(
                          context,
                          ok
                              ? 'Reminders are on. A test notification was sent.'
                              : 'Reminders work in the Android app. Check that notifications are allowed.');
                    }
                  }),
              if (isAdmin) ...[
                Divider(height: 1, color: c.border),
                _MenuTile(Icons.verified_user_outlined, 'Admin dashboard',
                    'Manage scholarships and deadlines',
                    onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AdminScreen()))),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        Material(
          color: dark ? const Color(0xFF2A1618) : const Color(0xFFFDEEEE),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onLogout,
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: dark ? const Color(0xFF4A2326) : const Color(0xFFF5D0D0)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout_rounded, color: danger, size: 20),
                  const SizedBox(width: 8),
                  Text('Log out',
                      style: TextStyle(
                          color: danger, fontWeight: FontWeight.w800, fontSize: 15)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text('ScholarKhoj v1.0 · Student project',
              style: TextStyle(fontSize: 11, color: c.muted)),
        ),
      ],
    );
  }
}
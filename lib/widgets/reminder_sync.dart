import 'package:flutter/material.dart';

import '../models/scholarship_item.dart';
import '../services/notification_service.dart';

class ReminderSync extends StatefulWidget {
  const ReminderSync({super.key, required this.items, required this.saved});

  final List<ScholarshipItem> items;
  final Set<String> saved;

  @override
  State<ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends State<ReminderSync> {
  String? _last;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant ReminderSync oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final list =
        widget.items.where((s) => widget.saved.contains(s.id) && s.isUpcoming).toList();
    final key = (list.map((s) => '${s.id}:${s.deadline?.millisecondsSinceEpoch}').toList()
          ..sort())
        .join('|');
    if (key == _last) return;
    _last = key;
    NotificationService.instance.syncReminders(list);
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
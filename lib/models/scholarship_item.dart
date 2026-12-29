import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

const _tilePalette = <List<Color>>[
  [Color(0xFFFDE8E6), Color(0xFFC0504A)],
  [Color(0xFFE6EEFB), Color(0xFF2F5DA8)],
  [Color(0xFFFFF3D6), Color(0xFF9A6A00)],
  [Color(0xFFE3F4EC), Color(0xFF0B4F3A)],
];

class ScholarshipItem {
  const ScholarshipItem({
    required this.id,
    required this.title,
    required this.country,
    required this.level,
    required this.subject,
    required this.funding,
    required this.description,
    required this.eligibility,
    required this.benefits,
    required this.applicationUrl,
    this.deadline,
    this.isSample = false,
  });

  final String id;
  final String title;
  final String country;
  final String level;
  final String subject;
  final String funding;
  final String description;
  final String eligibility;
  final String benefits;
  final String applicationUrl;
  final DateTime? deadline;
  final bool isSample;

  factory ScholarshipItem.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    String s(String k) => (d[k] ?? '').toString().trim();

    DateTime? when;
    final raw = d['deadline'];
    if (raw is Timestamp) {
      when = raw.toDate();
    } else if (raw is String) {
      when = DateTime.tryParse(raw);
    }

    return ScholarshipItem(
      id: doc.id,
      title: s('title').isEmpty ? 'Untitled' : s('title'),
      country: s('country'),
      level: s('level'),
      subject: s('subject'),
      funding: s('funding'),
      description: s('description'),
      eligibility: s('eligibility'),
      benefits: s('benefits'),
      applicationUrl: s('applicationUrl'),
      deadline: when,
      isSample: d['isSample'] == true,
    );
  }

  /// Upcoming deadlines first (soonest first), then no deadline, then closed.
  static List<ScholarshipItem> listFrom(QuerySnapshot<Map<String, dynamic>> snap) {
    final list = snap.docs.map(ScholarshipItem.fromDoc).toList();
    int rank(ScholarshipItem s) => s.isUpcoming ? 0 : (s.deadline == null ? 1 : 2);
    list.sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      if (r != 0) return r;
      final x = a.deadline;
      final y = b.deadline;
      if (x == null || y == null) return a.title.compareTo(b.title);
      return rank(a) == 2 ? y.compareTo(x) : x.compareTo(y);
    });
    return list;
  }

  bool get isUpcoming {
    final d = deadline;
    if (d == null) return false;
    final n = DateTime.now();
    return !d.isBefore(DateTime(n.year, n.month, n.day));
  }

  bool get isClosed => deadline != null && !isUpcoming;

  String get deadlineLong {
    final d = deadline;
    if (d == null) return 'Not announced';
    return '${d.day} ${_months[d.month - 1]} ${d.year}';
  }

  String get deadlineShort {
    final d = deadline;
    if (d == null) return 'TBA';
    return '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1].substring(0, 3)}';
  }

  String get dayLabel =>
      deadline == null ? '--' : deadline!.day.toString().padLeft(2, '0');

  String get monthLabel =>
      deadline == null ? '' : _months[deadline!.month - 1].substring(0, 3).toUpperCase();

  String get code {
    final c = country.trim();
    return c.length < 2 ? '??' : c.substring(0, 2).toUpperCase();
  }

  List<Color> get _pair {
    final sum = country.codeUnits.fold<int>(0, (a, b) => a + b);
    return _tilePalette[sum % _tilePalette.length];
  }

  Color get tileBg => _pair[0];
  Color get tileFg => _pair[1];
}
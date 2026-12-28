import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// What can be wrong with an ayah. The names are shared with landing/ and the
/// Firestore rules. `other` is only for reports waiting from older versions.
enum ReportField { text, tajweed, translation, meaning, words, benefits, surah, audio, similar, exercise, other }

enum ReportProblem { empty, tooLong }

/// Shared limits (landing/src/report.js and landing/firestore.rules).
abstract final class ReportLimits {
  static const textMin = 5, text = 2000, fix = 1000, source = 500, contact = 200, work = 60;
}

/// One report. Nothing about the person unless they typed a contact.
class Report {
  const Report({required this.ref, required this.created, required this.lang, required this.app, required this.content, required this.text, this.surah, this.ayah, this.field, this.part, this.work, this.sum, this.fix = '', this.source = '', this.contact = ''});
  factory Report.fromJson(Map<String, dynamic> j) => Report(
    ref: j['ref'] as String, created: DateTime.parse(j['created'] as String), lang: j['lang'] as String, app: j['app'] as String, content: j['content'] as int, text: j['text'] as String,
    surah: j['surah'] as int?, ayah: j['ayah'] as int?, field: j['field'] == null ? null : ReportField.values.asNameMap()[j['field']] ?? ReportField.other,
    part: j['field'] == 'commentary' ? null : j['part'] as String?, work: j['work'] as String?, sum: j['sum'] as String?,
    fix: j['fix'] as String? ?? '', source: j['source'] as String? ?? '', contact: j['contact'] as String? ?? '',
  );
  final String ref, lang, app, text, fix, source, contact;
  final DateTime created;
  final int content;
  final int? surah, ayah;

  /// Null for a bug in the app itself.
  final ReportField? field;

  /// `word:3` for a single word, `benefit:2` for one benefit of the page, or
  /// `goals`, `names`, `revelation`, `virtues` of a surah.
  final String? part;

  /// Which published text was on the screen: `id@version`, and the start of the
  /// SHA-256 of what the app holds. With them a report can be compared with the
  /// original before anyone reads it.
  final String? work, sum;
  bool get aboutApp => field == null;

  ReportProblem? get problem {
    if (text.trim().length < ReportLimits.textMin) return ReportProblem.empty;
    if (text.length > ReportLimits.text || fix.length > ReportLimits.fix || source.length > ReportLimits.source || contact.length > ReportLimits.contact) return ReportProblem.tooLong;
    return null;
  }

  /// The same report always gets the same id, so sending twice stores it once.
  String get id => reportId(surah: surah, ayah: ayah, field: field?.name, part: part, text: text);

  Map<String, dynamic> toJson() => {
    'ref': ref, 'created': created.toIso8601String(), 'lang': lang, 'app': app, 'content': content, 'text': text,
    'surah': ?surah, 'ayah': ?ayah, 'field': ?field?.name, 'part': ?part, 'work': ?work, 'sum': ?sum,
    if (fix.isNotEmpty) 'fix': fix, if (source.isNotEmpty) 'source': source, if (contact.isNotEmpty) 'contact': contact,
  };

  /// The body of a Firestore commit that can only create.
  Map<String, dynamic> commit(String project) {
    Map<String, dynamic> s(String v) => {'stringValue': v};
    Map<String, dynamic> i(int v) => {'integerValue': '$v'};
    return {
      'writes': [
        {
          'update': {
            'name': 'projects/$project/databases/(default)/documents/reports/$id',
            'fields': {
              'ref': s(ref), 'kind': s(aboutApp ? 'app' : 'content'), 'lang': s(lang), 'app': s(app), 'content': i(content), 'via': s('app'), 'text': s(text.trim()),
              if (surah != null) 'surah': i(surah!), if (ayah != null) 'ayah': i(ayah!), if (field != null) 'field': s(field!.name), if (part != null) 'part': s(part!), if (work != null) 'work': s(work!), if (sum != null) 'sum': s(sum!),
              if (fix.trim().isNotEmpty) 'fix': s(fix.trim()), if (source.trim().isNotEmpty) 'source': s(source.trim()), if (contact.trim().isNotEmpty) 'contact': s(contact.trim()),
            },
          },
          'currentDocument': {'exists': false},
          'updateTransforms': [
            {'fieldPath': 'at', 'setToServerValue': 'REQUEST_TIME'},
          ],
        },
      ],
    };
  }
}

String reportId({int? surah, int? ayah, String? field, String? part, required String text}) =>
    '${sha256.convert(utf8.encode('${surah ?? ''}|${ayah ?? ''}|${field ?? ''}|${part ?? ''}|${text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ')}'))}'.substring(0, 40);

/// A short number people can read out: no 0/O or 1/I.
String newReference([Random? random]) {
  final r = random ?? Random.secure();
  const c = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
  return 'B-${[for (var i = 0; i < 6; i++) c[r.nextInt(c.length)]].join()}';
}

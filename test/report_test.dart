import 'dart:convert';

import 'package:bayan/data/db.dart';
import 'package:bayan/domain/quran/text.dart';
import 'package:bayan/domain/report.dart';
import 'package:bayan/features/report/report_screen.dart';
import 'package:bayan/services/reports.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'support/harness.dart';

Report report(String text, {String contact = ''}) => Report(ref: 'B-TEST23', created: DateTime(2026), lang: 'en', app: '1.0.0', content: 1, text: text, surah: 114, ayah: 4, field: ReportField.meaning, part: 'word:1', work: 'mukhtasar-en@1', sum: '0123456789abcdef', contact: contact);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('the id ignores spacing and case, and depends on the place', () {
    expect(report('Wrong  Word ').id, report('wrong word').id);
    expect(reportId(surah: 1, ayah: 2, text: 'x'), isNot(reportId(surah: 1, ayah: 3, text: 'x')));
    // the same value as landing/src/report.js produces
    expect(reportId(surah: 114, ayah: 4, field: 'meaning', part: 'word:1', text: 'Wrong word'), '53f5bf8f46054402ab59212a6806e483b20a1586');
  });
  test('limits', () {
    expect(report('hi').problem, ReportProblem.empty);
    expect(report('x' * 2001).problem, ReportProblem.tooLong);
    expect(report('A real problem', contact: 'c' * 201).problem, ReportProblem.tooLong);
    expect(report('A real problem').problem, isNull);
  });
  test('json round trip keeps everything', () {
    final r = report('A real problem', contact: 'me@example.com');
    expect(Report.fromJson(jsonDecode(jsonEncode(r.toJson())) as Map<String, dynamic>).commit('p'), r.commit('p'));
  });

  group('queue', () {
    late AppDatabase db;
    setUp(() => db = AppDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());
    ReportQueue queue(http.Response Function(http.Request) f, {String project = 'demo'}) =>
        ReportQueue(db, () => DateTime(2026), project: project, url: 'http://x.test/v1', token: () async => 'tok', client: MockClient((r) async => f(r)));

    test('sent once when online', () async {
      var n = 0;
      final q = queue((r) {
        n++;
        expect(r.headers['X-Firebase-AppCheck'], 'tok');
        expect(jsonDecode(r.body)['writes'][0]['currentDocument'], {'exists': false});
        return http.Response('{}', 200);
      });
      expect(await q.add(report('A real problem')), isTrue);
      expect(await q.flush(), 0);
      expect(n, 1);
      expect(await q.isNew(report('a real  problem')), isFalse);
    });
    test('offline it waits, then goes', () async {
      final off = queue((_) => throw http.ClientException('offline'));
      expect(await off.add(report('A real problem')), isFalse);
      expect(await off.waiting(), 1);
      final on = queue((_) => http.Response('{}', 200));
      expect(await on.flush(), 1);
      expect(await on.waiting(), 0);
    });
    test('an answer that got lost does not send it twice', () async {
      expect(await queue((_) => http.Response('{}', 409)).add(report('A real problem')), isTrue);
    });
    test('refused stays, and the next one is still tried', () async {
      await queue((_) => http.Response('{}', 403)).add(report('First problem'));
      var n = 0;
      await queue((_) => http.Response('{}', ++n == 1 ? 403 : 200)).add(report('Second problem'));
      expect(n, 2);
    });
    test('without a project nothing leaves the phone', () async {
      expect(await queue((_) => throw StateError('asked'), project: '').add(report('A real problem')), isFalse);
    });
  });

  group('screen', () {
    setUpAll(loadTestData);
    for (final look in Look.all) {
      testWidgets('report ${look.name}', (tester) async {
        await pumpLook(tester, look, () => const ReportScreen(ayah: (surah: 114, ayah: 4), field: ReportField.meaning));
        await shoot(tester, 'report_${look.name}');
        expect(tester.takeException(), isNull);
      });
    }
    testWidgets('prefilled report is saved and gets a number', (tester) async {
      PackageInfo.setMockInitialValues(appName: 'Bayan', packageName: 'app.bayan.bayan', version: '1.2.3', buildNumber: '4', buildSignature: '');
      final app = await pumpLook(tester, const Look('tall', size: Size(390, 2600)), () => const ReportScreen(ayah: (surah: 114, ayah: 4), field: ReportField.words));
      await tester.tap(find.text(coreWords(quran.text((surah: 114, ayah: 4)))[1]));
      await settle(tester, 2);
      await tester.tap(find.text('Send report'));
      await settle(tester, 2);
      expect(find.text('A few more words will help us find it.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'The second sentence is unclear.');
      await tester.tap(find.text('Send report'));
      await settle(tester);
      expect(find.textContaining('B-'), findsOneWidget);
      expect(find.textContaining('not connected to our report inbox'), findsOneWidget);
      final row = await tester.runAsync(() => app.db.select(app.db.reportRows).getSingle());
      expect(jsonDecode(row!.payload), allOf(containsPair('part', 'word:1'), containsPair('app', '1.2.3 (4)')));
      await shoot(tester, 'report_sent');
    });
    testWidgets('from nothing: choose an ayah, then a field', (tester) async {
      await pumpLook(tester, const Look('tall', size: Size(390, 1500)), () => const ReportScreen());
      await shoot(tester, 'report_empty');
      await tester.tap(find.text('Choose the ayah'));
      await settle(tester, 3);
      await tester.enterText(find.byType(TextField).first, 'ikhlas');
      await settle(tester, 2);
      await tester.tap(find.text('Al-Ikhlas'));
      await settle(tester, 3);
      await shoot(tester, 'report_pick');
      await tester.tap(find.text('3').last);
      await settle(tester, 3);
      await tester.tap(find.text('Word meaning'));
      await settle(tester, 3);
      expect(find.text('Which word? (optional)'), findsOneWidget);
      await shoot(tester, 'report_words');
    });
  });
}

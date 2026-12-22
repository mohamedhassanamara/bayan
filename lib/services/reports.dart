import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/clock.dart';
import '../data/db.dart';
import '../data/settings.dart';
import '../domain/config.dart';
import '../domain/report.dart';

/// Proves the request comes from the real app. Null when it cannot be had.
Future<String?> _appCheckToken() async {
  if (ReportConfig.emulator.isNotEmpty) return null;
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(options: const FirebaseOptions(apiKey: ReportConfig.apiKey, appId: ReportConfig.appId, messagingSenderId: ReportConfig.sender, projectId: ReportConfig.project));
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode ? const AndroidDebugProvider() : const AndroidPlayIntegrityProvider(),
      providerApple: kDebugMode ? const AppleDebugProvider() : const AppleAppAttestWithDeviceCheckFallbackProvider(),
    );
  }
  return FirebaseAppCheck.instance.getToken();
}

/// Reports are saved first and sent when there is a connection.
class ReportQueue {
  ReportQueue(this.db, this.now, {http.Client? client, this.token = _appCheckToken, this.project = ReportConfig.project, this.url = ReportConfig.url}) : client = client ?? http.Client();
  final AppDatabase db;
  final DateTime Function() now;
  final http.Client client;
  final Future<String?> Function() token;
  final String project, url;
  Future<int>? _running;

  Future<bool> isNew(Report r) async => await (db.select(db.reportRows)..where((t) => t.id.equals(r.id))).getSingleOrNull() == null;

  /// Saves [r] and tries to send it. True when it arrived.
  Future<bool> add(Report r) async {
    await db.into(db.reportRows).insertOnConflictUpdate(ReportRow(id: r.id, payload: jsonEncode(r.toJson()), created: now(), sent: false));
    await flush();
    return (await (db.select(db.reportRows)..where((t) => t.id.equals(r.id))).getSingle()).sent;
  }

  Future<int> waiting() async => (await (db.select(db.reportRows)..where((t) => t.sent.equals(false))).get()).length;

  /// Sends what is waiting and returns how many arrived. One run at a time.
  Future<int> flush() => _running ??= _flush().whenComplete(() => _running = null);

  Future<int> _flush() async {
    if (project.isEmpty) return 0;
    var n = 0;
    for (final row in await (db.select(db.reportRows)..where((t) => t.sent.equals(false))).get()) {
      try {
        final t = await token();
        final r = await client.post(
          Uri.parse('$url/projects/$project/databases/(default)/documents:commit${ReportConfig.apiKey.isEmpty ? '' : '?key=${ReportConfig.apiKey}'}'),
          headers: {'Content-Type': 'application/json', 'X-Firebase-AppCheck': ?t},
          body: jsonEncode(Report.fromJson(jsonDecode(row.payload) as Map<String, dynamic>).commit(project)),
        ).timeout(ContentConfig.timeout);
        // 409: this very report is already stored, an earlier answer got lost
        if (r.statusCode != 200 && r.statusCode != 409) continue;
        await (db.update(db.reportRows)..where((x) => x.id.equals(row.id))).write(const ReportRowsCompanion(sent: Value(true)));
        n++;
      } on Object {
        // no connection: it stays in the queue
        break;
      }
    }
    return n;
  }
}

final reportQueueProvider = Provider<ReportQueue>((ref) => ReportQueue(ref.watch(dbProvider), ref.watch(nowProvider)));

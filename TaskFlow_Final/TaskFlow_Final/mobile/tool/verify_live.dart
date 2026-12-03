import 'dart:convert';
import 'dart:io';
import 'package:taskflow/services/api.dart';

Future<void> main(List<String> args) async {
  final api = Api(
    restUrl: args.isEmpty ? 'http://localhost:8082' : args[0],
    soapUrl: args.length < 2
        ? 'http://localhost:8090/taskflow-soap/PlanificationTacheService'
        : args[1],
  );
  String? id;
  try {
    final email =
        'flutter-${DateTime.now().microsecondsSinceEpoch}@taskflow.test';
    final auth = await api.request('POST', '/auth/register', {
      'name': 'Dart integration',
      'email': email,
      'password': 'TaskFlowDemo123!',
    });
    api.token = auth['token'];
    final due = DateTime.now()
        .add(const Duration(days: 6))
        .toIso8601String()
        .substring(0, 10);
    final task = await api.request('POST', '/taches', {
      'title': 'Flutter to REST and SOAP',
      'description': 'Real HTTP integration',
      'priority': 'HIGH',
      'dueDate': due,
    });
    id = task['id'];
    final values = await Future.wait([
      api.soap('joursRestants', {'dateEcheance': due}),
      api.soap('niveauUrgence', {'priorite': 'HIGH', 'dateEcheance': due}),
      api.soap('calculerProgression', {
        'totalSousTaches': 10,
        'sousTachesTerminees': 4,
      }),
    ]);
    if (values[0] != '6' ||
        !values[1].startsWith('Urgent') ||
        values[2] != '40') {
      throw StateError('Unexpected SOAP results: $values');
    }
    final loaded = await api.request('GET', '/taches/$id');
    if (loaded['title'] != task['title']) {
      throw StateError('REST round trip failed');
    }
    await api.request('DELETE', '/taches/$id');
    id = null;
    await api.request('POST', '/auth/logout');
    try {
      await api.request('GET', '/taches');
      throw StateError('Revoked token accepted');
    } on ApiException catch (e) {
      if (e.status != 401) rethrow;
    }
    stdout.writeln(
      jsonEncode({
        'result': 'PASS',
        'rest': 'CRUD + logout 401',
        'soap': values,
      }),
    );
  } finally {
    if (id != null) {
      try {
        await api.request('DELETE', '/taches/$id');
      } catch (_) {
        /* Keep original error. */
      }
    }
    api.client.close();
  }
}

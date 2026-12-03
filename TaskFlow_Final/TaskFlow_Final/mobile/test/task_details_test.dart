import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:taskflow/screens/task_details.dart';
import 'package:taskflow/services/api.dart';

void main() {
  for (final failed in [false, true]) {
    testWidgets(
      failed
          ? 'REST details remain visible after SOAP failure'
          : 'Details combine REST task and three SOAP results',
      (tester) async {
        final operations = <String>{};
        final api = Api(
          client: MockClient((request) async {
            if (request.method == 'GET') {
              return http.Response(
                jsonEncode({
                  'id': 'task1',
                  'title': 'Soutenance TaskFlow',
                  'description': 'Démonstration',
                  'priority': 'HIGH',
                  'dueDate': '2030-01-01',
                  'completed': false,
                  'subtasks': [
                    {'id': 's1', 'title': 'Tester SOAP', 'completed': true},
                    {'id': 's2', 'title': 'Présenter', 'completed': false},
                  ],
                }),
                200,
                headers: {'content-type': 'application/json; charset=utf-8'},
              );
            }
            if (failed) {
              return http.Response(
                '<Envelope><Body><Fault><faultstring>SOAP indisponible</faultstring></Fault></Body></Envelope>',
                500,
              );
            }
            final op = [
              'joursRestants',
              'niveauUrgence',
              'calculerProgression',
            ].firstWhere(request.body.contains);
            operations.add(op);
            final value = {
              'joursRestants': '6',
              'niveauUrgence': 'Urgent : il reste 6 jour(s)',
              'calculerProgression': '50',
            }[op];
            return http.Response(
              '<Envelope><Body><return>$value</return></Body></Envelope>',
              200,
            );
          }),
        );
        await tester.pumpWidget(
          MaterialApp(
            home: TaskDetails(api: api, id: 'task1', categories: const []),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Soutenance TaskFlow'), findsOneWidget);
        if (failed) {
          expect(find.text('SOAP indisponible'), findsOneWidget);
        } else {
          expect(operations.length, 3);
          expect(find.text('Urgent : il reste 6 jour(s)'), findsOneWidget);
          expect(find.textContaining('50 %'), findsOneWidget);
        }
        api.client.close();
      },
    );
  }
}

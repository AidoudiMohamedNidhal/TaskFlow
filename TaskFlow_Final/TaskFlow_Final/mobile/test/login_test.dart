import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskflow/screens/login.dart';
import 'package:taskflow/services/api.dart';

void main() {
  testWidgets(
    'Login validates inputs and stores token after successful response',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var requests = 0;
      Map<String, dynamic>? connected;
      final api = Api(
        client: MockClient((request) async {
          requests++;
          expect(request.url.path, '/auth/login');
          expect(jsonDecode(request.body)['email'], 'demo@taskflow.test');
          return http.Response(
            jsonEncode({
              'token': 'demo-token',
              'user': {
                'id': '1',
                'name': 'Demo',
                'email': 'demo@taskflow.test',
              },
            }),
            200,
          );
        }),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: LoginScreen(
            api: api,
            prefs: prefs,
            onLogin: (u) => connected = u,
          ),
        ),
      );
      await tester.ensureVisible(find.text('Se connecter'));
      await tester.tap(find.text('Se connecter'));
      await tester.pump();
      expect(find.text('Email invalide'), findsOneWidget);
      expect(requests, 0);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'demo@taskflow.test',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'TaskFlowDemo123!',
      );
      await tester.ensureVisible(find.text('Se connecter'));
      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();
      expect(requests, 1);
      expect(api.token, 'demo-token');
      expect(connected?['name'], 'Demo');
      api.client.close();
    },
  );
}

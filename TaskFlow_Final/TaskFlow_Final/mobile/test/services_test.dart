import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:taskflow/services/api.dart';
import 'package:xml/xml.dart';

void main() {
  test('REST refuse une réponse HTML à la place du JSON', () async {
    final api = Api(
      client: MockClient((_) async => http.Response('<html>Proxy</html>', 200)),
    );
    await expectLater(
      api.request('GET', '/taches'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          contains('JSON attendu'),
        ),
      ),
    );
    api.client.close();
  });
  test('REST accepte une suppression HTTP 204 sans corps', () async {
    final api = Api(client: MockClient((_) async => http.Response('', 204)));
    expect(await api.request('DELETE', '/taches/demo'), isNull);
    api.client.close();
  });
  test('REST transmet le token et conserve le code d’erreur 401', () async {
    final api = Api(
      client: MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer test-token');
        expect(request.url.path, '/taches');
        return http.Response(
          '{"message":"Session expirée"}',
          401,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    )..token = 'test-token';
    await expectLater(
      api.request('GET', '/taches'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.status, 'status', 401)
            .having((e) => e.message, 'message', 'Session expirée'),
      ),
    );
  });
  test(
    'SOAP utilise le namespace WSDL, échappe XML et lit le résultat',
    () async {
      final api = Api(
        client: MockClient((request) async {
          expect(request.headers.containsKey('Authorization'), false);
          final xml = XmlDocument.parse(request.body);
          final op = xml.descendants.whereType<XmlElement>().firstWhere(
            (e) => e.name.local == 'niveauUrgence',
          );
          expect(op.namespaceUri, 'https://taskflow.tn/soap');
          expect(op.getElement('priorite')!.innerText, 'HIGH<&');
          return http.Response(
            '<S:Envelope xmlns:S="http://schemas.xmlsoap.org/soap/envelope/"><S:Body><ns:niveauUrgenceResponse xmlns:ns="https://taskflow.tn/soap"><return>Urgent</return></ns:niveauUrgenceResponse></S:Body></S:Envelope>',
            200,
          );
        }),
      );
      expect(
        await api.soap('niveauUrgence', {
          'priorite': 'HIGH<&',
          'dateEcheance': '2030-01-01',
        }),
        'Urgent',
      );
    },
  );
  test('SOAP propage les fautes métier même sur une réponse HTTP 500', () async {
    final api = Api(
      client: MockClient(
        (_) async => http.Response(
          '<Envelope><Body><Fault><faultstring>Date invalide</faultstring></Fault></Body></Envelope>',
          500,
        ),
      ),
    );
    await expectLater(
      api.soap('joursRestants', {'dateEcheance': 'invalid'}),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          'Date invalide',
        ),
      ),
    );
  });
}

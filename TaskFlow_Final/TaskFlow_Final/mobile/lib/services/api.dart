import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

class ApiException implements Exception {
  final String message;
  final int? status;
  ApiException(this.message, [this.status]);
  @override
  String toString() => message;
}

class Api {
  final http.Client client;
  String restUrl;
  String soapUrl;
  String? token;
  Api({
    http.Client? client,
    this.restUrl = 'http://10.0.2.2:8082',
    this.soapUrl =
        'http://10.0.2.2:8090/taskflow-soap/PlanificationTacheService',
  }) : client = client ?? http.Client();

  Future<dynamic> request(String method, String path, [Object? body]) async {
    final req = http.Request(method, Uri.parse('$restUrl$path'));
    req.headers['Content-Type'] = 'application/json';
    if (token != null) req.headers['Authorization'] = 'Bearer $token';
    if (body != null) req.body = jsonEncode(body);
    http.Response response;
    try {
      response = await http.Response.fromStream(
        await client.send(req).timeout(const Duration(seconds: 15)),
      ).timeout(const Duration(seconds: 15));
    } catch (_) {
      throw ApiException(
        'Serveur REST inaccessible. Vérifiez son démarrage et l’adresse réseau.',
      );
    }
    final text = utf8.decode(response.bodyBytes);
    dynamic data;
    try {
      data = text.isEmpty ? null : jsonDecode(text);
    } catch (_) {
      data = null;
    }
    if (response.statusCode >= 400) {
      throw ApiException(
        data is Map
            ? (data['message'] ?? 'Erreur serveur').toString()
            : 'Erreur HTTP ${response.statusCode}',
        response.statusCode,
      );
    }
    if (response.statusCode != 204 && data == null) {
      throw ApiException(
        'Réponse REST invalide : JSON attendu.',
        response.statusCode,
      );
    }
    return data;
  }

  Future<String> soap(String operation, Map<String, Object> args) async {
    final b = XmlBuilder();
    b.element(
      'soap:Envelope',
      namespaces: {'http://schemas.xmlsoap.org/soap/envelope/': 'soap'},
      nest: () {
        b.element(
          'soap:Body',
          nest: () {
            b.element(
              'tn:$operation',
              namespaces: {'https://taskflow.tn/soap': 'tn'},
              nest: () {
                for (final entry in args.entries) {
                  b.element(entry.key, nest: entry.value.toString());
                }
              },
            );
          },
        );
      },
    );
    http.Response response;
    try {
      response = await client
          .post(
            Uri.parse(soapUrl),
            headers: {
              'Content-Type': 'text/xml; charset=utf-8',
              'SOAPAction': '""',
            },
            body: b.buildDocument().toXmlString(),
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw ApiException(
        'Service SOAP inaccessible. Vérifiez l’adresse SOAP et le port 8090.',
      );
    }
    try {
      final doc = XmlDocument.parse(utf8.decode(response.bodyBytes));
      final faults = doc.descendants.whereType<XmlElement>().where(
        (e) => e.name.local == 'faultstring',
      );
      if (faults.isNotEmpty) throw ApiException(faults.first.innerText);
      if (response.statusCode >= 400) {
        throw ApiException('Erreur SOAP ${response.statusCode}');
      }
      return doc.descendants
          .whereType<XmlElement>()
          .firstWhere((e) => e.name.local == 'return')
          .innerText;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Réponse SOAP invalide');
    }
  }
}

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/config.dart';
import '../domain/record.dart';
import '../domain/engine.dart';

abstract interface class WorkspaceRepository {
  Future<List<WorkspaceRecord>> list();
  Future<WorkspaceRecord> update(WorkspaceRecord record, String value);
}

class DemoRepository implements WorkspaceRepository {
  final _records = (jsonDecode(seedJson) as List<dynamic>)
      .map((row) => WorkspaceRecord.fromJson(row as Map<String, dynamic>))
      .toList();
  @override
  Future<List<WorkspaceRecord>> list() async => List.unmodifiable(_records);
  @override
  Future<WorkspaceRecord> update(WorkspaceRecord record, String value) async {
    final index = _records.indexWhere((r) => r.id == record.id);
    if (index < 0 || _records[index].revision != record.revision) {
      throw const FormatException('Record changed. Refresh and retry.');
    }
    final updated = applyAction(_records[index], actionType, value);
    _records[index] = updated;
    return updated;
  }
}

class ApiRepository implements WorkspaceRepository {
  ApiRepository(this.base, this.token, this.client) {
    if (base.scheme != 'https' &&
        !['localhost', '127.0.0.1', '10.0.2.2'].contains(base.host)) {
      throw ArgumentError('Use HTTPS for remote API requests.');
    }
    if (token.isNotEmpty && base.scheme != 'https') {
      throw ArgumentError('Bearer tokens require HTTPS.');
    }
  }
  final Uri base;
  final String token;
  final http.Client client;
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (token.isNotEmpty) 'Authorization': 'Bearer $token',
  };
  dynamic _decode(http.Response response) {
    if (response.statusCode != 200) {
      if (response.statusCode == 409) {
        throw const FormatException('Record changed. Refresh and retry.');
      }
      if (response.statusCode == 401) {
        throw const FormatException('Authorization required.');
      }
      if (response.statusCode == 422) {
        throw const FormatException('Input not accepted. Check the value.');
      }
      throw const FormatException('Request failed. Please retry.');
    }
    return jsonDecode(response.body);
  }

  @override
  Future<List<WorkspaceRecord>> list() async {
    final response = await client
        .get(base.resolve('/v1/records'), headers: _headers)
        .timeout(const Duration(seconds: 90));
    return (_decode(response) as List<dynamic>)
        .map((row) => WorkspaceRecord.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<WorkspaceRecord> update(WorkspaceRecord record, String value) async {
    final uri = base.resolve(
      '/v1/records/${Uri.encodeComponent(record.id)}/action',
    );
    final response = await client
        .post(
          uri,
          headers: _headers,
          body: jsonEncode({'value': value, 'revision': record.revision}),
        )
        .timeout(const Duration(seconds: 90));
    return WorkspaceRecord.fromJson(_decode(response) as Map<String, dynamic>);
  }
}

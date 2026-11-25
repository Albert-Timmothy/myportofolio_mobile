import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/project.dart';

class ApiClient {
  String? token;
  Future<dynamic> request(String path, {Map<String, String>? body}) async {
    final uri = Uri.parse('$apiBaseUrl/api/v1/$path/');
    final headers = {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Token $token',
    };
    final response =
        await (body == null
                ? http.get(uri, headers: headers)
                : http.post(
                    uri,
                    headers: {...headers, 'Content-Type': 'application/json'},
                    body: jsonEncode(body),
                  ))
            .timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Permintaan gagal (${response.statusCode}): ${utf8.decode(response.bodyBytes)}',
      );
    }
    return response.bodyBytes.isEmpty
        ? null
        : jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<List<Project>> projects() async => (await request('projects') as List)
      .map((p) => Project.fromJson(p as Map<String, dynamic>))
      .toList();
}

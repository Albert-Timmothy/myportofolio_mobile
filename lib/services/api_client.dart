import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/education.dart';
import '../models/project.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;
  const ApiException(this.message, {this.statusCode});
  @override
  String toString() => message;
}

class ApiClient {
  final http.Client _client;
  final String baseUrl;
  String? token;
  void Function()? onUnauthorized;
  ApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
    : _client = client ?? http.Client();
  void close() => _client.close();

  Future<dynamic> request(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    final uri = Uri.parse(
      '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/api/v1/$path/',
    );
    final headers = {
      'Accept': 'application/json',
      if (authenticated && token != null) 'Authorization': 'Token $token',
    };
    try {
      final response =
          await (body == null
                  ? _client.get(uri, headers: headers)
                  : _client.post(
                      uri,
                      headers: {...headers, 'Content-Type': 'application/json'},
                      body: jsonEncode(body),
                    ))
              .timeout(const Duration(seconds: 15));
      if (response.statusCode == 401 && authenticated) {
        token = null;
        onUnauthorized?.call();
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        String message =
            'Permintaan gagal (${response.statusCode}). Coba lagi.';
        try {
          final data = jsonDecode(utf8.decode(response.bodyBytes));
          if (data is Map) {
            message = data.entries
                .map((e) => '${e.key}: ${e.value}')
                .join('\n');
          }
        } on FormatException {
          /* Jangan tampilkan HTML server. */
        }
        throw ApiException(message, statusCode: response.statusCode);
      }
      return response.bodyBytes.isEmpty
          ? null
          : jsonDecode(utf8.decode(response.bodyBytes));
    } on TimeoutException {
      throw const ApiException('Server terlalu lama merespons. Coba lagi.');
    } on http.ClientException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi.',
      );
    } on FormatException {
      throw const ApiException('Respons server bukan JSON yang valid.');
    }
  }

  Future<List<Project>> projects() async =>
      (await request('projects', authenticated: false) as List)
          .map((p) => Project.fromJson(p as Map<String, dynamic>))
          .toList();
  Future<List<Education>> educations() async =>
      (await request('educations', authenticated: false) as List)
          .map((e) => Education.fromJson(e as Map<String, dynamic>))
          .toList();
  Future<Education> createEducation(Education education) async {
    if (token == null) {
      throw const ApiException(
        'Silakan login terlebih dahulu.',
        statusCode: 401,
      );
    }
    return Education.fromJson(
      await request('educations', body: education.toJson())
          as Map<String, dynamic>,
    );
  }
}

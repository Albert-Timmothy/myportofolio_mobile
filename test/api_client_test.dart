import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';

void main() {
  const education = Education(
    id: 'server-id',
    institution: 'UI',
    studyProgram: 'Ilmu Komputer',
  );
  test('JSON memakai snake_case, default S1, dan tidak mengirim ID server', () {
    expect(education.toJson(), {
      'institution': 'UI',
      'study_program': 'Ilmu Komputer',
      'degree': 'S1',
    });
    expect(
      Education.fromJson({'institution': 'UI', 'study_program': 'IK'}).degree,
      'S1',
    );
  });
  test('GET publik tidak membawa token lama dan mengurai daftar', () async {
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.url.path, '/api/v1/educations/');
        expect(request.headers.containsKey('Authorization'), isFalse);
        return http.Response(
          jsonEncode([
            {'id': '1', ...education.toJson()},
          ]),
          200,
        );
      }),
    )..token = 'expired';
    addTearDown(api.close);
    expect((await api.educations()).single.id, '1');
  });
  test('POST membawa token dan JSON model tanpa ID', () async {
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.headers['Authorization'], 'Token valid');
        expect(jsonDecode(request.body), education.toJson());
        return http.Response(
          jsonEncode({'id': 'new', ...education.toJson()}),
          201,
        );
      }),
    )..token = 'valid';
    addTearDown(api.close);
    expect((await api.createEducation(education)).id, 'new');
  });
  test('401 menghapus sesi dan memberitahu listener', () async {
    final api = ApiClient(
      client: MockClient(
        (_) async => http.Response('{"detail":"Invalid token"}', 401),
      ),
    )..token = 'expired';
    final auth = AuthState(api);
    addTearDown(api.close);
    addTearDown(auth.dispose);
    var notified = false;
    auth.addListener(() => notified = true);
    await expectLater(
      api.createEducation(education),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
    );
    expect(auth.loggedIn, isFalse);
    expect(notified, isTrue);
  });
  test('400 mempertahankan sesi dan detail validasi', () async {
    final api = ApiClient(
      client: MockClient(
        (_) async => http.Response('{"institution":["Required"]}', 400),
      ),
    )..token = 'valid';
    addTearDown(api.close);
    await expectLater(
      api.createEducation(education),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'pesan',
          contains('institution'),
        ),
      ),
    );
    expect(api.token, 'valid');
  });
  test('HTML error dan koneksi gagal menjadi ApiException', () async {
    for (final client in [
      MockClient((_) async => http.Response('<html>Error</html>', 502)),
      MockClient((_) async => throw http.ClientException('offline')),
      MockClient((_) async => http.Response('not json', 200)),
    ]) {
      final api = ApiClient(client: client);
      addTearDown(api.close);
      await expectLater(api.educations(), throwsA(isA<ApiException>()));
    }
  });
  test('Logout menghapus sesi lokal walau server gagal', () async {
    final api = ApiClient(
      client: MockClient((_) async => http.Response('', 500)),
    )..token = 'valid';
    final auth = AuthState(api);
    addTearDown(api.close);
    addTearDown(auth.dispose);
    await expectLater(auth.logout(), throwsA(isA<ApiException>()));
    expect(auth.loggedIn, isFalse);
  });
}

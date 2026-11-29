import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:myportofolio_mobile/screens/education_list.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';

Widget app(ApiClient api, AuthState auth, Widget home) => MultiProvider(
  providers: [
    Provider.value(value: api),
    ChangeNotifierProvider.value(value: auth),
  ],
  child: MaterialApp(home: home),
);
void main() {
  testWidgets(
    'Daftar menangani error, retry, detail semua field, dan refresh kosong',
    (tester) async {
      var calls = 0;
      final api = ApiClient(
        client: MockClient((_) async {
          calls++;
          if (calls == 1) return http.Response('', 500);
          return http.Response(
            jsonEncode(
              calls > 2
                  ? []
                  : [
                      {
                        'id': 'edu-1',
                        'institution': 'UI',
                        'study_program': 'Ilmu Komputer',
                        'degree': 'S1',
                      },
                    ],
            ),
            200,
          );
        }),
      );
      final auth = AuthState(api);
      addTearDown(api.close);
      addTearDown(auth.dispose);
      await tester.pumpWidget(app(api, auth, const EducationListScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('UI'));
      await tester.pumpAndSettle();
      for (final text in ['edu-1', 'UI', 'Ilmu Komputer', 'S1']) {
        expect(find.text(text), findsOneWidget);
      }
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(calls, 2);
      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada edukasi.'), findsOneWidget);
    },
  );
  testWidgets(
    '401 meminta login ulang, mempertahankan input, lalu simpan membuka daftar terbaru',
    (tester) async {
      var posts = 0;
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/auth/token/')) {
            return http.Response('{"token":"new"}', 200);
          }
          if (request.method == 'POST') {
            posts++;
            if (posts == 1) return http.Response('{"detail":"expired"}', 401);
            expect(request.headers['Authorization'], 'Token new');
            return http.Response(
              jsonEncode({
                'id': 'new-id',
                ...jsonDecode(request.body) as Map<String, dynamic>,
              }),
              201,
            );
          }
          return http.Response(
            '[{"id":"new-id","institution":"UI","study_program":"IK","degree":"S1"}]',
            200,
          );
        }),
      )..token = 'expired';
      final auth = AuthState(api);
      addTearDown(api.close);
      addTearDown(auth.dispose);
      await tester.pumpWidget(app(api, auth, const EducationFormPage()));
      await tester.enterText(find.byType(TextFormField).at(0), 'UI');
      await tester.enterText(find.byType(TextFormField).at(1), 'IK');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(auth.loggedIn, isFalse);
      expect(find.text('Masuk'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(0), 'owner');
      await tester.enterText(find.byType(TextFormField).at(1), 'password');
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();
      expect(find.text('UI'), findsOneWidget);
      expect(posts, 1);
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Daftar Edukasi'), findsOneWidget);
      expect(find.text('UI'), findsOneWidget);
      expect(posts, 2);
    },
  );
}

import 'package:flutter/foundation.dart';

import 'api_client.dart';

class AuthState extends ChangeNotifier {
  final ApiClient api;
  AuthState(this.api);
  bool get loggedIn => api.token != null;
  Future<void> login(String username, String password) async {
    final data = await api.request(
      'auth/token',
      body: {'username': username, 'password': password},
    );
    api.token = data['token'] as String;
    notifyListeners();
  }

  Future<void> logout() async {
    if (loggedIn) await api.request('auth/logout', body: {});
    api.token = null;
    notifyListeners();
  }
}

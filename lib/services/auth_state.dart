import 'package:flutter/foundation.dart';

import 'api_client.dart';

class AuthState extends ChangeNotifier {
  final ApiClient api;
  AuthState(this.api) {
    api.onUnauthorized = clearSession;
  }
  bool get loggedIn => api.token != null;
  void clearSession() {
    api.token = null;
    notifyListeners();
  }

  @override
  void dispose() {
    api.onUnauthorized = null;
    super.dispose();
  }

  Future<void> login(String username, String password) async {
    final data = await api.request(
      'auth/token',
      body: {'username': username, 'password': password},
      authenticated: false,
    );
    if (data is! Map ||
        data['token'] is! String ||
        (data['token'] as String).isEmpty) {
      throw const ApiException('Respons login tidak memuat token.');
    }
    api.token = data['token'] as String;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      if (loggedIn) await api.request('auth/logout', body: {});
    } finally {
      clearSession();
    }
  }
}

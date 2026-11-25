import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_state.dart';

Future<bool> ensureLoggedIn(BuildContext context) async {
  if (context.read<AuthState>().loggedIn) return true;
  return await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      ) ??
      false;
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginState();
}

class _LoginState extends State<LoginScreen> {
  String username = '', password = '', error = '';
  bool busy = false;
  Future<void> submit() async {
    setState(() => busy = true);
    try {
      await context.read<AuthState>().login(username.trim(), password);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          error = 'Login gagal. Periksa kredensial dan koneksi.';
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Login')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextField(
          decoration: const InputDecoration(labelText: 'Username'),
          onChanged: (v) => username = v,
        ),
        TextField(
          decoration: const InputDecoration(labelText: 'Password'),
          obscureText: true,
          onChanged: (v) => password = v,
        ),
        if (error.isNotEmpty) Text(error),
        FilledButton(
          onPressed: busy ? null : submit,
          child: const Text('Masuk'),
        ),
      ],
    ),
  );
}

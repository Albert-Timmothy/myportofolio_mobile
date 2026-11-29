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
  final _formKey = GlobalKey<FormState>();
  Future<void> submit() async {
    if (busy || !_formKey.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = '';
    });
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
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            decoration: const InputDecoration(labelText: 'Username'),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Username wajib diisi.' : null,
            onChanged: (v) => username = v,
          ),
          TextFormField(
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
            validator: (v) =>
                v == null || v.isEmpty ? 'Password wajib diisi.' : null,
            onChanged: (v) => password = v,
          ),
          if (error.isNotEmpty) Text(error),
          FilledButton(
            onPressed: busy ? null : submit,
            child: Text(busy ? 'Memproses...' : 'Masuk'),
          ),
        ],
      ),
    ),
  );
}

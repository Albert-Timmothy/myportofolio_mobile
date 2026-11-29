import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';

import 'package:provider/provider.dart';

import '../models/education.dart';
import '../services/api_client.dart';
import 'login.dart';
import 'education_list.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();
  String _institusi = '';
  String _programStudi = '';
  String _jenjang = 'S1';

  String? _validasiTeks(String? nilai, String label) {
    final teks = nilai?.trim() ?? '';
    if (teks.isEmpty) return '$label wajib diisi, bukan hanya spasi.';
    if (teks.length > 100) return '$label maksimal 100 karakter.';
    return null;
  }

  bool _saving = false;
  Future<void> _simpan() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() => _saving = true);
    try {
      if (!await ensureLoggedIn(context) || !mounted) return;
      await context.read<ApiClient>().createEducation(
        Education(
          institution: _institusi,
          studyProgram: _programStudi,
          degree: _jenjang,
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Edukasi berhasil disimpan.')),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const EducationListScreen()),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.statusCode == 401
                ? 'Sesi berakhir. Login kembali, lalu tekan Simpan.'
                : e.message,
          ),
        ),
      );
      if (e.statusCode == 401) await ensureLoggedIn(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data server tidak sesuai. Coba lagi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Edukasi'),
        backgroundColor: warna.primary,
        foregroundColor: warna.onPrimary,
      ),
      drawer: const LeftDrawer(),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Isi riwayat pendidikan kamu. Semua kolom wajib diisi.',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Nama Institusi',
                    border: OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (nilai) => _validasiTeks(nilai, 'Nama institusi'),
                  onSaved: (nilai) => _institusi = nilai!.trim(),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Program Studi',
                    border: OutlineInputBorder(),
                  ),
                  validator: (nilai) => _validasiTeks(nilai, 'Program studi'),
                  onSaved: (nilai) => _programStudi = nilai!.trim(),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _jenjang,
                  decoration: const InputDecoration(
                    labelText: 'Jenjang Pendidikan',
                    border: OutlineInputBorder(),
                  ),
                  items: ['D3', 'D4', 'S1', 'S2', 'S3']
                      .map(
                        (nilai) =>
                            DropdownMenuItem(value: nilai, child: Text(nilai)),
                      )
                      .toList(),
                  validator: (nilai) =>
                      nilai == null ? 'Pilih jenjang pendidikan.' : null,
                  onChanged: (nilai) => setState(() => _jenjang = nilai!),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _saving ? null : _simpan,
                  child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

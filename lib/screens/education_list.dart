import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/education.dart';
import '../services/api_client.dart';
import '../widgets/left_drawer.dart';
import 'education_detail.dart';
import 'education_form.dart';

class EducationListScreen extends StatefulWidget {
  const EducationListScreen({super.key});
  @override
  State<EducationListScreen> createState() => _EducationListState();
}

class _EducationListState extends State<EducationListScreen> {
  late Future<List<Education>> _educations;
  @override
  void initState() {
    super.initState();
    _educations = context.read<ApiClient>().educations();
  }

  Future<void> _refresh() async {
    final future = context.read<ApiClient>().educations();
    setState(() {
      _educations = future;
    });
    try {
      await future;
    } catch (_) {
      /* FutureBuilder menampilkan error. */
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Daftar Edukasi')),
    drawer: const LeftDrawer(),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Tambah Edukasi',
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EducationFormPage()),
        );
        if (mounted) await _refresh();
      },
      child: const Icon(Icons.add),
    ),
    body: RefreshIndicator(
      onRefresh: _refresh,
      child: FutureBuilder<List<Education>>(
        future: _educations,
        builder: (context, snapshot) {
          final items = snapshot.data ?? [];
          final Widget? status =
              snapshot.connectionState != ConnectionState.done
              ? const Center(child: CircularProgressIndicator())
              : snapshot.hasError
              ? Column(
                  children: [
                    const Text(
                      'Gagal memuat edukasi. Periksa koneksi atau server.',
                    ),
                    TextButton(
                      onPressed: _refresh,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                )
              : items.isEmpty
              ? const Center(child: Text('Belum ada edukasi.'))
              : null;
          if (status != null) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                Padding(padding: const EdgeInsets.all(32), child: status),
              ],
            );
          }
          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                leading: const Icon(Icons.school),
                title: Text(item.institution),
                subtitle: Text('${item.studyProgram} • ${item.degree}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EducationDetailScreen(education: item),
                  ),
                ),
              );
            },
          );
        },
      ),
    ),
  );
}

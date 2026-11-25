import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/api_client.dart';
import '../models/project.dart';

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});
  @override
  State<ProjectListScreen> createState() => _ProjectListState();
}

class _ProjectListState extends State<ProjectListScreen> {
  late Future<List<Project>> projects;
  @override
  void initState() {
    super.initState();
    projects = context.read<ApiClient>().projects();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Daftar Proyek')),
    body: FutureBuilder<List<Project>>(
      future: projects,
      builder: (context, s) {
        if (s.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (s.hasError) {
          return Center(
            child: TextButton(
              onPressed: () => setState(
                () => projects = context.read<ApiClient>().projects(),
              ),
              child: const Text('Gagal memuat proyek. Coba lagi'),
            ),
          );
        }
        final items = s.data!;
        if (items.isEmpty) {
          return const Center(child: Text('Belum ada proyek.'));
        }
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) => ListTile(
            title: Text(items[i].title),
            subtitle: Text(
              [
                items[i].description,
                items[i].techStack,
              ].where((t) => t.isNotEmpty).join('\n'),
            ),
          ),
        );
      },
    ),
  );
}

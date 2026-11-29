import 'package:flutter/material.dart';

import '../models/education.dart';

class EducationDetailScreen extends StatelessWidget {
  final Education education;
  const EducationDetailScreen({super.key, required this.education});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail Edukasi')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final field in {
          'ID': education.id ?? '-',
          'Institusi': education.institution,
          'Program Studi': education.studyProgram,
          'Jenjang': education.degree,
        }.entries)
          ListTile(
            title: Text(field.key),
            subtitle: SelectableText(field.value),
          ),
      ],
    ),
  );
}

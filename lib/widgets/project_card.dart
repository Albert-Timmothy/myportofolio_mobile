import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:flutter/material.dart';

import '../screens/login.dart';
import '../screens/education_list.dart';
import '../screens/project_list.dart';
import '../services/auth_state.dart';

import 'package:provider/provider.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';

class ItemCard extends StatelessWidget {
  final ItemHomepage item;

  const ItemCard(this.item, {super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.color,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Area responsif terhadap sentuhan
        onTap: () async {
          if (item.name == "Logout") {
            try {
              await context.read<AuthState>().logout();
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(e.toString())));
              }
            }
            return;
          }
          if (item.name == 'Lihat Edukasi') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EducationListScreen()),
            );
            return;
          }
          if (item.name == "Lihat Proyek") {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProjectListScreen()),
            );
            return;
          }
          if (item.name == "Tambah Proyek" && !await ensureLoggedIn(context)) {
            return;
          }
          if (!context.mounted) return;
          // Memunculkan SnackBar ketika diklik
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('Kamu telah menekan tombol ${item.name}!'),
              ),
            );

          if (item.name == 'Tambah Edukasi') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const EducationFormPage(),
              ),
            );
          }
          // Navigasi ke halaman yang sesuai
          if (item.name == 'Tambah Proyek') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProjectFormPage()),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, color: Colors.white, size: 30),
              const SizedBox(height: 6),
              Text(
                item.name,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

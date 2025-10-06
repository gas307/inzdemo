import 'package:flutter/material.dart';
import '../../services/database.dart';
import '../../models/brew.dart';
import 'brew_tile.dart';

class BrewList extends StatelessWidget {
  BrewList({super.key, required this.uid, required this.isAdmin});

  final String uid;
  final bool isAdmin;
  final _db = DatabaseService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Brew>>(
      stream: _db.watchProfilesAll(), // czytamy wszystkie (reguły DEV pozwalają)
      builder: (_, snap) {
        if (snap.hasError) return Center(child: Text('Błąd: ${snap.error}'));
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());

        final all = snap.data!;
        final items = isAdmin ? all : all.where((u) => u.id == uid).toList();

        if (items.isEmpty) {
          return const Center(child: Text('Brak profili do wyświetlenia'));
        }
        return ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) => BrewTile(brew: items[i]),
        );
      },
    );
  }
}

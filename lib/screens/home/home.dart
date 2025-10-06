import 'package:flutter/material.dart';
import '../../services/auth.dart';
import '../../services/database.dart';
import 'brew_list.dart';
import '../worklogs/my_logs_page.dart';

class Home extends StatelessWidget {
  final AuthService auth;
  Home({super.key, required this.auth});

  final _db = DatabaseService();

  @override
  Widget build(BuildContext context) {
    final user = auth.current!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel użytkownika'),
        actions: [
          IconButton(
            onPressed: () => auth.signOut(),
            icon: const Icon(Icons.logout),
            tooltip: 'Wyloguj',
          ),
        ],
      ),
      body: StreamBuilder<bool>(
        stream: _db.watchIsAdmin(user.uid),
        initialData: false,
        builder: (context, snap) {
          final isAdmin = snap.data == true;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      user.email ?? '(brak e-maila)',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text('UID: ${user.uid} • Rola: ${isAdmin ? "admin" : "użytkownik"}'),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MyLogsPage(uid: user.uid),
                          ),
                        );
                      },
                      icon: const Icon(Icons.schedule),
                      label: const Text('Moja ewidencja'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: BrewList(uid: user.uid, isAdmin: isAdmin),
              ),
            ],
          );
        },
      ),
    );
  }
}

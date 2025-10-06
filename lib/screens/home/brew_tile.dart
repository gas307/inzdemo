import 'package:flutter/material.dart';
import '../../models/brew.dart';

class BrewTile extends StatelessWidget {
  final Brew brew;
  const BrewTile({super.key, required this.brew});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.person),
      title: Text(brew.name),
      subtitle: Text('${brew.email} • ${brew.id}'),
    );
  }
}

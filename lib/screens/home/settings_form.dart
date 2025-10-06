import 'package:flutter/material.dart';
import '../../shared/constants.dart';
import '../../services/database.dart';

class SettingsForm extends StatefulWidget {
  const SettingsForm({super.key});
  @override
  State<SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<SettingsForm> {
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final _db = DatabaseService();
  bool saving = false;

  Future<void> _save() async {
    if (nameCtrl.text.trim().isEmpty || emailCtrl.text.trim().isEmpty) return;
    setState(() => saving = true);
    await _db.addBrew(name: nameCtrl.text.trim(), email: emailCtrl.text.trim());
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(decoration: inputDecoration.copyWith(labelText: 'Imię'), controller: nameCtrl),
          const SizedBox(height: 12),
          TextField(decoration: inputDecoration.copyWith(labelText: 'E-mail'), controller: emailCtrl),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: saving ? null : _save,
            child: Text(saving ? 'Zapisywanie…' : 'Zapisz'),
          ),
        ],
      ),
    );
  }
}

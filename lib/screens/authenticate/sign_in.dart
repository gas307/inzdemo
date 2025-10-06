import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/auth.dart';
import '../../shared/constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignIn extends StatefulWidget {
  final AuthService auth;
  const SignIn({super.key, required this.auth});
  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  String? error;
  bool loading = false;

  Future<void> _signIn() async {
    setState(() { loading = true; error = null; });
    try {
      await widget.auth.signIn(emailCtrl.text.trim(), passCtrl.text.trim());
      final user = widget.auth.current!;
      await FirebaseFirestore.instance.collection('profiles').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email,
        'displayName': user.displayName,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseAuthException catch (e) {
      setState(() {
        if (e.code == 'user-not-found') error = 'Użytkownik nie istnieje.';
        else if (e.code == 'wrong-password') error = 'Błędne hasło.';
        else error = e.message;
      });
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Logowanie')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(decoration: inputDecoration.copyWith(labelText: 'E-mail'), controller: emailCtrl),
                const SizedBox(height: 12),
                TextField(decoration: inputDecoration.copyWith(labelText: 'Hasło'), controller: passCtrl, obscureText: true),
                const SizedBox(height: 12),
                if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: loading ? null : _signIn,
                  icon: const Icon(Icons.login),
                  label: Text(loading ? 'Logowanie…' : 'Zaloguj'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

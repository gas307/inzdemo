import 'package:flutter/material.dart';
import '../../services/auth.dart';
import 'sign_in.dart';
import 'register.dart';

class Authenticate extends StatelessWidget {
  final AuthService auth;
  const Authenticate({super.key, required this.auth});

  @override
  Widget build(BuildContext context) {
    // jeśli rejestracja wyłączona – zostaw sam SignIn; przycisk do Register może prowadzić do info
    return SignIn(auth: auth);
  }
}

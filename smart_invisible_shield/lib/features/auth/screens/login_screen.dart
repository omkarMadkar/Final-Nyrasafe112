import 'package:flutter/material.dart';
import '../../../app.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Force direct entry to MainShell just in case this gets pushed
    return const MainShell();
  }
}


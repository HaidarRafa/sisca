import 'package:material_ui/material_ui.dart';

/// Placeholder layar Login.
///
/// Diisi pada F1 (Autentikasi): login/registrasi dengan NIM + kode undangan.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Masuk')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Kerangka autentikasi.\n'
            'Login & registrasi diimplementasikan pada F1.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

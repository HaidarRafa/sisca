import 'package:material_ui/material_ui.dart';

/// Placeholder Beranda anggota (PRD §9, Fase 1).
///
/// Diisi pada fase fitur (tombol Pinjam Barang, Pakai SC, Booking aktif).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beranda')),
      body: const Center(child: Text('Kerangka Beranda Anggota.')),
    );
  }
}

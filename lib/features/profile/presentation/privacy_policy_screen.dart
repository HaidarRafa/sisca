import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/pengurus_contact.dart';
import '../../../core/platform/external_link_launcher.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kebijakan Privasi')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: <Widget>[
          Text(
            'Kebijakan Privasi SiSCA',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const Text('Kebijakan ini berlaku untuk penggunaan aplikasi SiSCA.'),
          const SizedBox(height: 20),
          _PolicySection(
            title: 'Pengelola aplikasi',
            body:
                'SiSCA dikelola oleh Himpunan Mahasiswa Teknik Informatika '
                'UIN Sunan Gunung Djati (HIMATIF). Untuk pertanyaan privasi '
                'dan permintaan penghapusan akun, hubungi ${PengurusContact.name} '
                'melalui WhatsApp ${PengurusContact.phone}.',
          ),
          _PolicySection(
            title: 'Data yang diproses',
            body:
                'SiSCA memproses NIM, nama, ID akun Firebase, peran, dan status '
                'akun. Data Booking mencakup barang dan jumlah, tanggal pinjam '
                'dan kembali, tujuan, status, serta catatan terkait proses '
                'peminjaman dan pengembalian. Catatan aktivitas dipakai untuk '
                'pertanggungjawaban inventaris. Preferensi tujuan Booking '
                'terakhir dan penanda notifikasi disimpan di perangkat, lalu '
                'dihapus saat keluar akun atau saat akun berubah.',
          ),
          _PolicySection(
            title: 'Tujuan dan penyedia layanan',
            body:
                'Data digunakan untuk mengelola akun, inventaris, Booking, '
                'serah-terima, pengembalian, serta pemberitahuan lokal. '
                'Autentikasi dan data aplikasi diproses melalui layanan Firebase '
                '(Google). Kata sandi dikelola Firebase Authentication dan tidak '
                'disimpan di dokumen Firestore.',
          ),
          _PolicySection(
            title: 'Keamanan dan retensi',
            body:
                'Akses data dibatasi menggunakan autentikasi dan aturan akses '
                'berdasarkan peran. Data akun dan riwayat disimpan selama '
                'diperlukan untuk menjalankan layanan dan pertanggungjawaban '
                'inventaris. Lama retensi final ditetapkan oleh pengelola SiSCA.',
          ),
          _PolicySection(
            title: 'Permintaan penghapusan akun',
            body:
                'Ajukan permintaan melalui tombol “Minta penghapusan akun” di '
                'Profil, halaman publik sisca-himatif.vercel.app/delete-account, '
                'atau WhatsApp Pengurus. Permintaan diproses setelah '
                'semua Booking aktif selesai atau dibatalkan. Pengurus akan '
                'menghapus akun Firebase Authentication dan profil, lalu '
                'menganonimkan riwayat Booking dan catatan aktivitas untuk '
                'mempertahankan catatan operasional tanpa identitas anggota.',
          ),
          const SizedBox(height: 12),
          Text(
            'Pembaruan terakhir: 27 Desember 2026',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.open_in_new),
            title: const Text('Buka kebijakan privasi online'),
            subtitle: const Text('sisca-himatif.vercel.app/privacy'),
            onTap: () async {
              try {
                await ExternalLinkLauncher.open(
                  Uri.parse('https://sisca-himatif.vercel.app/privacy'),
                );
              } on PlatformException {
                if (!context.mounted) {
                  return;
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Tautan kebijakan privasi tidak dapat dibuka.'),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(body),
        ],
      ),
    );
  }
}

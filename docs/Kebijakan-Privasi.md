# Kebijakan Privasi SiSCA

**Berlaku mulai:** 27 Desember 2026  
**Pengelola:** Himpunan Mahasiswa Teknik Informatika UIN Sunan Gunung Djati (HIMATIF)

SiSCA membantu anggota HIMATIF mengelola inventaris dan peminjaman barang.

## Data yang diproses

- Data akun: NIM, nama, ID akun Firebase, peran, dan status akun.
- Data autentikasi: alamat email sintetis berbasis NIM yang digunakan Firebase Authentication. Kata sandi dikelola Firebase Authentication dan tidak disimpan di dokumen Firestore.
- Data Booking: barang dan jumlah, tanggal pinjam dan kembali, tujuan, status, serta catatan proses peminjaman dan pengembalian.
- Catatan operasional: perubahan penting pada Booking dan inventaris untuk mengelola layanan dan pertanggungjawaban peminjaman.
- Preferensi lokal: tujuan Booking terakhir dan penanda notifikasi pada perangkat.

SiSCA versi MVP tidak menyediakan Booking SC atau unggah foto pengguna. Notifikasi yang tersedia bersifat lokal dan terkait aktivitas Booking.

## Tujuan dan penyedia layanan

Data digunakan untuk membuat dan mengelola akun, menjalankan proses Booking, mengelola inventaris dan pengembalian, memberikan pemberitahuan lokal, serta menjaga catatan operasional.

SiSCA menggunakan Firebase Authentication dan Cloud Firestore dari Google untuk autentikasi dan penyimpanan data aplikasi. Jika pengguna memilih menghubungi pengurus melalui WhatsApp, pesan diproses oleh WhatsApp sesuai kebijakannya.

## Keamanan dan penyimpanan

Akses data aplikasi dibatasi menggunakan autentikasi dan aturan akses berdasarkan peran. Data disimpan selama diperlukan untuk menjalankan layanan dan pertanggungjawaban inventaris. Pengurus menghapus data yang tidak lagi diperlukan sesuai prosedur operasional HIMATIF.

## Permintaan penghapusan akun

Pengguna dapat mengajukan permintaan lewat menu Profil di aplikasi atau halaman publik [Penghapusan Akun SiSCA](https://sisca-himatif.vercel.app/delete-account). Permintaan diverifikasi oleh pengurus. Jika masih ada Booking aktif, permintaan diproses setelah Booking tersebut selesai atau dibatalkan.

Setelah itu, akun Firebase Authentication dan profil pengguna dihapus. Identitas pada riwayat Booking dan `activityLogs` dianonimkan agar catatan operasional inventaris tetap tersedia tanpa mengidentifikasi anggota. Data transaksi yang telah dianonimkan dapat tetap disimpan untuk pertanggungjawaban inventaris.

## Kontak

Untuk pertanyaan privasi atau permintaan penghapusan akun, hubungi pengurus HIMATIF melalui [WhatsApp 0857-7551-5180](https://wa.me/6285775515180).

Halaman publik: [Kebijakan Privasi](https://sisca-himatif.vercel.app/privacy) · [Penghapusan Akun](https://sisca-himatif.vercel.app/delete-account)

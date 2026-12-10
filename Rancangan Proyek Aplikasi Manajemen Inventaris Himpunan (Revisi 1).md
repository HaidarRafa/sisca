# Rancangan Proyek Aplikasi Manajemen Inventaris Himpunan (Revisi 1)

*Aplikasi Android untuk pengelolaan inventaris dan Sekretariat (SC) organisasi himpunan. Dokumen ini merevisi rancangan awal dengan fokus pada kesederhanaan alur dan kenyamanan pengguna (HCI).*

## 1. Deskripsi Aplikasi

(Nama Apk) adalah aplikasi mobile Android untuk membantu pengurus himpunan mengelola inventaris organisasi, yaitu barang dan fasilitas di Sekretariat (SC). Aplikasi mencakup pendataan barang, peminjaman dan pengembalian, pemantauan kondisi barang, serta dokumentasi kondisi ruangan SC sebelum dan sesudah digunakan.

Seluruh aktivitas inventaris dikelola secara digital, terstruktur, dan terdokumentasi, sehingga risiko kehilangan barang, kerusakan fasilitas, dan ketidakteraturan administrasi dapat diminimalkan.

## 2. Tujuan Aplikasi

1. Mempermudah pendataan dan pengelolaan inventaris organisasi.
2. Memantau jumlah, ketersediaan, dan kondisi barang.
3. Mempermudah peminjaman dan pengembalian barang lewat satu alur pengajuan.
4. Mendokumentasikan kondisi ruangan SC sebelum dan sesudah digunakan.
5. Meminimalkan risiko kehilangan dan kerusakan aset.
6. Menyediakan riwayat transaksi yang dapat dipantau pengurus.
7. Meningkatkan transparansi dan tanggung jawab anggota.
8. **(Baru)** Memberi pengalaman yang cepat dan ringan: anggota dapat mengajukan dalam kurang dari 30 detik, dan pengurus langsung tahu apa yang perlu dikerjakan.

## 3. Perubahan Utama dari Rancangan Awal

| No | Rancangan awal | Revisi |
| --- | --- | --- |
| 1 | Peminjaman barang dan penggunaan SC adalah dua transaksi terpisah | Digabung menjadi satu konsep **Booking** (barang, SC, atau keduanya) |
| 2 | Registrasi dengan NIM, nama, dan foto KTM | Registrasi cukup **NIM + nama + kode undangan himpunan**, tanpa upload KTM |
| 3 | Alur peminjaman 11 langkah | Alur utama **6 langkah** |
| 4 | Stok berkurang saat disetujui | Stok berkurang saat barang **benar-benar diambil** |
| 5 | Status hanya Pending, Approved, Rejected | Siklus status lengkap (termasuk Terlambat dan Dibatalkan) |
| 6 | Foto SC bebas | Foto SC **terpandu per sudut**, langsung dari kamera aplikasi |
| 7 | Notifikasi sebagai fitur tambahan | Notifikasi menjadi **fitur inti** |
| 8 | Belum ada cek bentrok jadwal | Ada **cek bentrok jadwal SC** |

## 4. Teknologi yang Digunakan

| Komponen | Teknologi |
| --- | --- |
| Platform | Android |
| IDE | VS Code (atau Android Studio) |
| Bahasa | Dart |
| UI Framework | Flutter |
| Database | Firebase Cloud Firestore |
| Authentication | Firebase Authentication |
| Penyimpanan Foto | Firebase Storage (foto dikompres < 500 KB sebelum upload) |
| Notifikasi | Firebase Cloud Messaging (FCM) |
| Pengingat otomatis | flutter\_local\_notifications (Cloud Functions opsional) |
| Arsitektur | MVVM dengan Riverpod |
| QR Code (tahap lanjut) | mobile\_scanner |

## 5. Konsep Inti: Booking

Satu pengajuan (Booking) dapat berisi:

- hanya barang,
- hanya ruangan SC, atau
- barang dan ruangan SC sekaligus.

Satu formulir, satu persetujuan, satu riwayat. Anggota tidak perlu mengisi data dua kali, dan pengurus cukup menyetujui sekali.

**Keputusan:** semua Booking memerlukan persetujuan pengurus (tidak ada auto-approve). Auto-approve untuk barang ringan dicatat sebagai pengembangan opsional di fase lanjut.

## 6. Fitur Utama

### A. Autentikasi dan Pengguna

- Registrasi: **NIM + nama + kode undangan himpunan**. Pengurus membagikan kode undangan lewat grup WhatsApp; anggota yang memasukkan kode langsung terdaftar sebagai Anggota.
- NIM bersifat unik (satu NIM, satu akun).
- Pengurus dapat menonaktifkan akun yang bermasalah.
- Login, logout, dan profil sederhana.
- Hak akses berdasarkan role: Admin/Pengurus dan Anggota (satu aplikasi, tampilan menyesuaikan role).

### B. Manajemen Inventaris

- CRUD barang, dikelompokkan berdasarkan kategori.
- Data barang: nama, kode, foto, lokasi penyimpanan, jumlah total, jumlah tersedia, dan kondisi (Baik, Perlu Perbaikan, Rusak).
- Pencarian dan filter.
- Contoh kategori: Elektronik, Perlengkapan Acara, Perlengkapan Administrasi, Perlengkapan Operasional.

### C. Booking (Barang dan/atau SC)

- Anggota memilih barang seperti keranjang (stepper +/- untuk jumlah), dan/atau memilih ruangan SC.
- Satu layar isian: tanggal pakai, rencana kembali, dan tujuan.
- Tanggal cepat: Hari ini / Besok / Pilih tanggal.
- Tujuan terakhir diingat untuk pengisian berikutnya.
- Kalender SC menampilkan jadwal yang sudah terpakai; jam bentrok diblokir.
- Anggota dapat **membatalkan** Booking selama masih berstatus Menunggu.

### D. Persetujuan

- Daftar pengajuan di tab Persetujuan, dengan tombol **Setujui / Tolak langsung di kartu**.
- **Alasan penolakan wajib diisi** dan ditampilkan ke anggota.
- Persetujuan banyak sekaligus untuk pengajuan serupa.
- Identitas pengurus yang menyetujui tercatat.

### E. Serah-Terima dan Pengembalian

- Saat barang diambil, pengurus menekan **"Sudah diambil"**; stok berkurang pada saat ini.
- Saat pengembalian, pengurus memeriksa kondisi barang dan mencatat kondisi akhir.
- Jika ada kerusakan atau kehilangan, pengurus menambah catatan dan foto bukti.
- Stok diperbarui otomatis setelah pengembalian dikonfirmasi.
- Status **Terlambat** otomatis jika lewat tanggal kembali.

### F. Dokumentasi Kondisi Ruangan SC (Fitur Pembeda)

- **Foto terpandu 4 sudut tetap:** Meja & kursi, Lantai, Rak & lemari, Pintu/jendela. Urutan yang sama untuk foto sebelum dan sesudah agar mudah dibandingkan.
- **Kamera langsung di aplikasi** (bukan dari galeri) untuk mencegah foto lama.
- **Kompres otomatis** < 500 KB sebelum upload.
- **Toleran offline:** foto tersimpan lokal, lalu diunggah otomatis saat ada sinyal.
- **Tampilan banding berdampingan** untuk pengurus (sebelum di kiri, sesudah di kanan, per sudut) dengan tombol **Sesuai / Ada masalah**.
- Jika ada masalah: catatan singkat dan satu foto bukti.
- Booking yang menyertakan SC **belum dapat diselesaikan** jika dokumentasi wajib belum lengkap.
- Dokumentasi tersimpan di riwayat sebagai bukti jika terjadi perubahan kondisi ruangan atau fasilitas.

### G. Notifikasi (Fitur Inti)

- Pengurus: ada pengajuan baru.
- Anggota: status Booking berubah (disetujui, ditolak, siap diambil).
- Pengingat pengembalian H-1 dan hari-H.
- Pemberitahuan keterlambatan.

### H. Dashboard dan Riwayat

**Dashboard pengurus (berorientasi tindakan):**

- Bagian teratas: **"Perlu tindakan Anda (n)"** berisi pengajuan menunggu, pengembalian menunggu verifikasi, dan barang terlambat.
- Statistik: total inventaris, barang tersedia, sedang dipinjam, rusak.
- Aktivitas terbaru.

**Beranda anggota:** dua tombol besar, **Pinjam Barang** dan **Pakai SC**, serta ringkasan Booking aktif.

**Riwayat:** seluruh Booking, pengembalian, penggunaan SC, dokumentasi foto, dan catatan kondisi. Anggota hanya melihat riwayat pribadi; pengurus melihat semuanya.

## 7. Status Booking

**Menunggu → Disetujui → Sedang Dipinjam/Digunakan → Menunggu Verifikasi Kembali → Selesai**

Cabang: **Ditolak**, **Dibatalkan**, **Terlambat**, **Selesai dengan Catatan** (ada kerusakan/kehilangan).

Tampilan status memakai warna, ikon, dan teks sekaligus (tidak hanya warna): 🟡 Menunggu, 🟢 Disetujui, 🔴 Ditolak, 🔵 Sedang Dipinjam, ⚪ Selesai.

Rumus stok: **tersedia = total − sedang dipinjam − rusak**. Barang yang sudah disetujui tetapi belum diambil ditampilkan terpisah sebagai "dipesan".

## 8. Hak Akses

### Admin/Pengurus

- Mengelola seluruh inventaris dan kategori.
- Membuat dan mengganti kode undangan; menonaktifkan akun.
- Menyetujui atau menolak Booking.
- Mencatat serah-terima dan memverifikasi pengembalian.
- Memeriksa dokumentasi SC dan kondisi barang.
- Melihat seluruh riwayat dan log aktivitas.

### Anggota

- Melihat inventaris dan ketersediaan.
- Mengajukan, melihat, dan membatalkan Booking.
- Mengambil foto kondisi awal dan akhir SC.
- Mengajukan pengembalian.
- Melihat status dan riwayat pribadi.
- Melaporkan barang atau fasilitas rusak.

## 9. Alur Kerja

### A. Booking Barang (6 langkah)

1. Anggota memilih barang dan menekan **Pinjam** (bisa lebih dari satu barang).
2. Anggota mengisi tanggal dan tujuan pada satu layar.
3. Kirim, status **Menunggu**; pengurus menerima notifikasi.
4. Pengurus menyetujui atau menolak (alasan wajib jika ditolak).
5. Barang diambil dan pengurus menekan **Sudah diambil**; stok berkurang.
6. Barang dikembalikan; pengurus memeriksa dan mengonfirmasi; stok kembali.

### B. Booking SC

1. Anggota memilih **Pakai SC**, lalu memilih tanggal dan jam (jam terpakai diblokir) serta mengisi tujuan.
2. Kirim; pengurus menyetujui atau menolak.
3. Jika disetujui, saat hari pemakaian anggota diarahkan ke **foto awal terpandu** (4 sudut).
4. Anggota menggunakan ruangan.
5. Setelah selesai, anggota mengambil **foto akhir terpandu** (4 sudut yang sama) dan mengirim.
6. Pengurus membandingkan foto berdampingan, lalu menekan **Sesuai** (Selesai) atau **Ada masalah** (Selesai dengan Catatan).

### C. Booking Gabungan

Alur sama seperti A dan B, tetapi dalam satu pengajuan dan satu persetujuan. Verifikasi akhir mencakup pemeriksaan barang dan foto SC.

## 10. Prinsip HCI

**Navigasi**

- Bottom navigation maksimal 5 tab.
  - Anggota: Beranda, Inventaris, Booking Saya, Profil.
  - Pengurus: Dashboard, Persetujuan, Inventaris, Riwayat, Profil.
- Satu aplikasi, tampilan menyesuaikan role.

**Mengurangi beban pengguna**

- Tombol aksi utama selalu menonjol.
- Default cerdas: tanggal "hari ini", ingat input terakhir, stepper untuk jumlah.
- Istilah konsisten: pakai satu istilah ("Booking" atau "Pinjam"), jangan campur-campur.

**Umpan balik dan kejelasan**

- Status berwarna + ikon + teks.
- Konfirmasi hanya untuk aksi berisiko (hapus barang, tolak pengajuan).
- Empty state yang ramah dengan tombol aksi.
- Skeleton loading, bukan layar kosong.

**Pengurus**

- Dashboard "perlu tindakan" di bagian teratas.
- Setujui/Tolak langsung di kartu, serta persetujuan massal.

**Aksesibilitas**

- Target sentuh minimal 48dp.
- Kontras teks memadai dan dukungan dark mode.

## 11. Halaman Aplikasi

| No | Halaman | Pengguna |
| --- | --- | --- |
| 1 | Login dan Registrasi (kode undangan) | Semua |
| 2 | Beranda (anggota) / Dashboard (pengurus) | Semua |
| 3 | Inventaris dan Detail Barang | Semua |
| 4 | Form Booking (barang dan/atau SC, termasuk kalender SC) | Anggota |
| 5 | Booking Saya (status, batalkan, ajukan kembali) | Anggota |
| 6 | Dokumentasi SC (foto terpandu awal dan akhir) | Anggota |
| 7 | Persetujuan | Pengurus |
| 8 | Serah-Terima dan Verifikasi Pengembalian | Pengurus |
| 9 | Verifikasi Dokumentasi SC (banding berdampingan) | Pengurus |
| 10 | Manajemen Inventaris dan Kategori | Pengurus |
| 11 | Riwayat | Semua |
| 12 | Profil dan Kode Undangan | Semua |

## 12. Saran Teknis

- **Security Rules Firestore** wajib mengatur akses per role; jangan hanya menyembunyikan menu di UI.
- **Firestore Transaction** saat mengurangi stok agar stok tidak negatif jika dua orang meminjam bersamaan.
- Foto: simpan hanya URL di Firestore, file di Storage, dikompres sebelum upload.
- Kode undangan disimpan di Firestore dan dapat diganti pengurus kapan saja.
- Struktur koleksi: `users`, `items`, `categories`, `bookings` (dengan daftar item di dalamnya), `bookingPhotos`, `inviteCodes`, `activityLogs`.

**Paket Flutter yang dipakai**

| Kebutuhan | Paket | Fase |
| --- | --- | --- |
| Firebase (inisialisasi, login, database, foto, notifikasi) | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `firebase_messaging` | 1 |
| Pengingat lokal | `flutter_local_notifications` | 1 |
| State management dan navigasi | `flutter_riverpod`, `go_router` | 1 |
| Format tanggal Indonesia | `intl` | 1 |
| Kamera terpandu dan kompres foto | `camera`, `flutter_image_compress` | 2 |
| Penyimpanan foto sementara dan izin | `path_provider`, `permission_handler` | 2 |
| Antre upload offline | `connectivity_plus`, `workmanager` | 2 |
| Kalender cek bentrok SC | `table_calendar` | 2 |
| Tampilan foto dan loading | `cached_network_image`, `shimmer` | 2 |
| QR scan | `mobile_scanner` | 3 |
| Export dan grafik | `pdf`, `printing`, `excel`, `fl_chart` | 4 |

- Tambahkan paket sesuai fase, bukan sekaligus, agar build tetap ringan dan konflik versi minimal.
- Antrean upload foto offline tidak tersedia sebagai paket jadi: foto disimpan lokal, diberi status "menunggu upload", lalu diunggah oleh `workmanager` saat `connectivity_plus` mendeteksi sinyal.
- Android SDK tetap perlu terpasang walau editor memakai VS Code. Chrome (web) cukup untuk mengerjakan tampilan, tetapi kamera, notifikasi, dan upload offline harus diuji di HP Android asli.
- Anggota 3 memegang antrean upload offline karena bagian ini paling rumit.

## 13. Pembagian Tugas Tim (3 Anggota)

**Anggota 1: UI/UX dan Autentikasi**

- Desain tampilan dan navigasi berbasis role.
- Login/registrasi dengan kode undangan, profil, dan beranda/dashboard.
- Komponen UI bersama (status, kartu, empty state, skeleton).

**Anggota 2: Inventaris**

- CRUD barang dan kategori, pencarian dan filter, detail barang.
- Data inventaris di Firebase dan logika stok (termasuk Transaction).
- Pengelolaan kode undangan dan akun (sisi pengurus).

**Anggota 3: Booking dan Dokumentasi**

- Form Booking, kalender SC, cek bentrok, dan persetujuan.
- Serah-terima, pengembalian, dan status keterlambatan.
- Foto terpandu, kompresi, tampilan banding, dan riwayat.

**Bersama:** desain database Firebase, Security Rules, notifikasi, integrasi modul, pengujian, perbaikan bug, dokumentasi, dan presentasi.

## 14. Batasan Pengembangan

- Hanya platform Android, untuk satu himpunan dengan satu lokasi penyimpanan (SC).
- Pengguna: Admin/Pengurus dan Anggota.
- Fokus pada barang milik organisasi.
- Dokumentasi foto diwajibkan untuk Booking yang menyertakan SC.
- Persetujuan dan verifikasi dilakukan pengurus; tidak ada auto-approve pada tahap awal.
- Sistem denda tidak dibuat; cukup catatan keterlambatan/kerusakan per anggota sebagai informasi.

## 15. Prioritas dan Fase Pengembangan

**Fase 1: MVP** Login kode undangan, CRUD inventaris, Booking barang, persetujuan, serah-terima dan pengembalian, notifikasi dasar.

**Fase 2: Keunggulan utama** Booking SC, foto terpandu, cek bentrok jadwal, dashboard berorientasi tindakan, riwayat.

**Fase 3: Penyempurnaan** Laporan kerusakan oleh anggota, status Terlambat dan pengingat, QR scan untuk serah-terima, log aktivitas pengurus, catatan keterlambatan/kerusakan per anggota.

**Fase 4: Jika waktu memungkinkan** Auto-approve barang ringan (opsional), grafik statistik, export laporan PDF/Excel.

## 16. Target Akhir

Aplikasi Android yang mengelola inventaris himpunan secara digital: dari pendataan, pemantauan ketersediaan, Booking barang dan SC, pengembalian, hingga dokumentasi kondisi ruangan, dengan pengalaman yang cepat bagi anggota dan ringan bagi pengurus.

## 17. Kesimpulan

Aplikasi ini adalah sistem pengelolaan aset dan fasilitas organisasi yang mencakup seluruh siklus inventaris. Keunggulan utamanya ada pada satu konsep Booking yang menyatukan peminjaman barang dan penggunaan SC, serta dokumentasi foto terpandu yang ringan namun dapat dipertanggungjawabkan.

Prioritas utama: Autentikasi, Manajemen Inventaris, Booking, Persetujuan, Pengembalian, Notifikasi, Dokumentasi SC, dan Dashboard.

## 18. Keputusan yang Sudah Diambil

| Keputusan | Hasil |
| --- | --- |
| Registrasi | NIM + nama + kode undangan himpunan (ditetapkan sebagai default karena belum ada preferensi) |
| Auto-approve barang ringan | Tidak; semua Booking perlu persetujuan |
| Dokumen berikutnya | PRD |

**Framework:** Flutter (Dart). Alasan: editor lebih ringan (VS Code), UI cepat diuji lewat Chrome, dan membuka peluang versi iOS.

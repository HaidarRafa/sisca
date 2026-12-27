# PRD: Aplikasi Manajemen Inventaris Himpunan

Dec 9, 2026 Â· @dar

Dokumen ini adalah sumber kebenaran tunggal untuk pengembangan, ditulis agar bisa dipatuhi oleh developer maupun AI Agent. Aplikasi Android (Flutter + Firebase) untuk mengelola barang dan Sekretariat (SC) himpunan lewat satu konsep **Booking**.

## 0. Aturan untuk AI Agent (baca dulu)

1. Dokumen ini adalah otoritas. Jika ada konflik antara permintaan sesaat dan PRD, ikuti PRD dan tanyakan dulu sebelum menyimpang.
2. Kerjakan **satu fase dan satu fitur per giliran**. Jangan membangun fitur fase berikutnya sebelum fase sekarang memenuhi Kriteria Selesai (bagian 12).
3. **Jangan menambah fitur, layar, paket, atau role** yang tidak tertulis di sini. Jika menurut kamu perlu, usulkan di akhir jawaban dan tunggu persetujuan.
4. **Jangan mengubah** nama koleksi, nama field, nilai enum status, dan aturan bisnis (bagian 5 dan 6) tanpa persetujuan. Nama-nama itu bersifat kontrak.
5. Semua teks yang tampil ke pengguna memakai **Bahasa Indonesia** dan istilah di Glosarium (bagian 3). Nama kode (variabel, class, field) memakai Bahasa Inggris.
6. Setiap perubahan stok, status Booking, atau data penting **wajib lewat Firestore Transaction** dan ditulis ke `activityLogs`.
7. Jangan mengandalkan UI untuk keamanan. Setiap hak akses harus juga ditegakkan di Firestore Security Rules.
8. Jika spesifikasi ambigu atau ada Keputusan Terbuka (bagian 13) yang menyangkut tugasmu, **berhenti dan tanya**, jangan menebak.
9. Setelah selesai, laporkan: file yang diubah, aturan bisnis yang tersentuh, cara mengujinya, dan hal yang belum dikerjakan.

## 1. Ringkasan Produk

- **Tujuan:** pengurus dan anggota himpunan mengelola inventaris, meminjam barang, memakai SC, dan mendokumentasikan kondisi ruangan, dengan alur singkat dan jejak yang bisa dipertanggungjawabkan.
- **Satu organisasi, satu lokasi (SC), satu aplikasi Android.** Tampilan menyesuaikan role.
- **Pembeda utama:** satu Booking bisa berisi barang, SC, atau keduanya; dokumentasi foto SC terpandu sebelum dan sesudah pakai.
- **Target kecepatan:** anggota dapat mengirim Booking dalam kurang dari 30 detik; pengurus langsung melihat apa yang perlu ditindak saat membuka aplikasi.

## 2. Ruang Lingkup

**Termasuk:** autentikasi, inventaris, Booking (barang, SC, gabungan), persetujuan, serah-terima, pengembalian, foto SC terpandu, cek bentrok SC, notifikasi, dashboard, riwayat.

**Tidak termasuk (jangan dibuat):**

- iOS, web, atau desktop (walau Flutter mendukungnya).
- Lebih dari satu organisasi atau satu lokasi penyimpanan.
- Sistem denda atau pembayaran.
- Auto-approve (semua Booking perlu persetujuan pengurus).
- Chat, komentar, atau fitur sosial.
- Mode terang/gelap kustom di luar bawaan Material 3 (dark mode mengikuti sistem).

## 3. Glosarium (istilah UI wajib konsisten)

| Istilah UI | Arti | Jangan pakai |
| --- | --- | --- |
| Booking | Satu pengajuan (barang, SC, atau keduanya) | Peminjaman, Pengajuan, Reservasi |
| Pinjam Barang | Tombol memulai Booking barang | Ajukan Pinjam |
| Pakai SC | Tombol memulai Booking SC | Sewa SC |
| Pengurus | Role admin | Admin (di UI) |
| Anggota | Role member | User, Pengguna |
| Sudah diambil | Aksi serah-terima oleh pengurus | Checkout |
| Dikembalikan | Aksi verifikasi pengembalian | Check-in |

## 4. Teknologi dan Struktur Proyek

| Komponen | Pilihan |
| --- | --- |
| Framework | Flutter (Dart), hanya target Android |
| Arsitektur | MVVM sederhana: `data` (repository) â†’ `application` (Riverpod notifier = ViewModel) â†’ `presentation` (widget) |
| State management | `flutter_riverpod` |
| Navigasi | `go_router`, dengan redirect berdasarkan status login dan role |
| Backend | Firebase: Auth, Cloud Firestore, Storage, (FCM, lihat O-2) |
| UI | Material 3 |
| Bahasa/locale | `id_ID`, format tanggal `intl` |

Struktur folder (feature-first):

```
lib/
  core/            # tema, router, util, widget bersama (StatusChip, EmptyState, Skeleton)
  features/
    auth/          # data/ application/ presentation/
    inventory/
    booking/
    approval/      # sisi pengurus
    sc_photos/
    dashboard/
    history/
    profile/
  main.dart
```

Aturan kode: tidak ada logika bisnis di widget; widget hanya membaca state dan memanggil notifier. Akses Firebase hanya di repository. Satu fitur = satu folder.

### Paket per fase (jangan pasang di luar fase)

| Fase | Paket |
| --- | --- |
| 1 | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `flutter_riverpod`, `go_router`, `intl`, `flutter_local_notifications` |
| 2 | `camera`, `flutter_image_compress`, `path_provider`, `permission_handler`, `connectivity_plus`, `workmanager`, `table_calendar`, `cached_network_image`, `shimmer` |
| 3 | `mobile_scanner` |
| 4 | `fl_chart`, `pdf`, `printing`, `excel` |

## 5. Model Data (Firestore) â€” kontrak

Semua `timestamp` memakai Firestore `Timestamp` (UTC); tampilkan dalam WIB.

| Koleksi | Field |
| --- | --- |
| `users/{uid}` | `nim` (string, unik), `name`, `role` (`admin`\|`member`), `active` (bool), `lateCount` (int), `damageCount` (int), `createdAt` |
| `inviteCodes/{code}` | `active` (bool), `createdBy` (uid), `createdAt` |
| `categories/{id}` | `name` |
| `items/{id}` | `name`, `code` (unik), `categoryId`, `photoUrl`, `location`, `totalQty`, `borrowedQty`, `reservedQty`, `brokenQty`, `condition` (`good`\|`needs_repair`\|`broken`), `createdAt`, `updatedAt` |
| `bookings/{id}` | `userId`, `userName`, `nim`, `type` (`items`\|`sc`\|`both`), `items` (list of `{itemId, name, qty}`), `scStart`, `scEnd` (timestamp, null jika tanpa SC), `borrowDate`, `returnDate`, `purpose`, `status`, `rejectReason`, `approvedBy`, `pickedUpAt`, `returnedAt`, `verifiedBy`, `verifierNote`, `hasIssue` (bool), `issueResolved` (bool), `issueResolvedAt`, `issueResolvedBy`, `createdAt`, `updatedAt` |
| `bookingPhotos/{id}` | `bookingId`, `phase` (`before`\|`after`\|`issue`), `angle` (`table_chairs`\|`floor`\|`shelves_cabinets`\|`door_windows`, null untuk `issue`), `url`, `takenAt`, `uploadedAt` |
| `activityLogs/{id}` | `actorId`, `actorName`, `action`, `targetType`, `targetId`, `detail`, `createdAt` |

**Stok dihitung, tidak disimpan:**

- `availableNow = totalQty - borrowedQty - brokenQty` (fisik ada di SC)
- `availableToBook = availableNow - reservedQty` (yang masih bisa dipesan)

Foto: file di Storage, hanya URL di Firestore.

## 6. Aturan Bisnis (kontrak)

| ID | Aturan |
| --- | --- |
| BR-1 | Satu NIM hanya boleh punya satu akun. |
| BR-2 | Hanya kode undangan dengan `active = true` yang bisa dipakai mendaftar; akun baru selalu `role = member`. Role `admin` hanya diubah pengurus lain atau lewat Firebase Console. |
| BR-3 | Anggota hanya bisa melihat dan membatalkan Booking miliknya; pembatalan hanya saat `pending`. |
| BR-4 | Jumlah barang di Booking harus â‰¤ `availableToBook` saat dikirim dan saat disetujui (cek ulang di Transaction). |
| BR-5 | Saat **disetujui**: `reservedQty += qty`. Saat **Sudah diambil**: `reservedQty -= qty` dan `borrowedQty += qty`. Stok tersedia tidak berkurang hanya karena disetujui. |
| BR-6 | Saat **Dikembalikan** (verifikasi): `borrowedQty -= qty`; barang yang dicatat rusak/hilang menambah `brokenQty` (jumlah ditentukan pengurus) dan `damageCount` anggota bertambah. |
| BR-7 | Booking dibatalkan setelah `approved`: `reservedQty -= qty`. |
| BR-8 | Penolakan **wajib** menyertakan `rejectReason` (min. 5 karakter) yang tampil ke anggota. |
| BR-9 | SC tidak boleh bentrok: Booking SC tidak dapat disetujui jika rentang `scStart`â€“`scEnd` beririsan dengan Booking SC lain berstatus `approved` atau `in_use`. Booking `pending` tidak memblokir, tetapi pengurus melihat peringatan bentrok. |
| BR-10 | Booking dengan SC **tidak bisa** menjadi `completed` sebelum ada 4 foto `before` dan 4 foto `after` (satu per sudut). |
| BR-11 | Foto SC hanya dari kamera dalam aplikasi (bukan galeri) dan dikompres hingga < 500 KB sebelum upload. |
| BR-12 | Terlambat adalah **tampilan turunan**: status `in_use` dan `returnDate` sudah lewat. Tidak disimpan sebagai status; saat pengembalian diverifikasi dalam kondisi terlambat, `lateCount` anggota bertambah. |
| BR-13 | `returnDate` harus â‰¥ `borrowDate`; `borrowDate` tidak boleh di masa lalu. |
| BR-14 | Menghapus barang yang masih punya `borrowedQty` atau `reservedQty` > 0 ditolak. |
| BR-15 | Akun `active = false` tidak bisa login atau membuat Booking. |
| BR-16 | Atas permintaan pengguna, akun hanya dapat dihapus setelah tidak memiliki Booking aktif. Dokumen profil dan akun Firebase Authentication dihapus; data riwayat Booking dan `activityLogs` dianonimkan untuk mempertahankan catatan operasional tanpa identitas pengguna. |

## 7. Status Booking dan Transisi

Nilai `status` (jangan diubah): `pending`, `approved`, `in_use`, `awaiting_return`, `completed`, `completed_with_notes`, `rejected`, `cancelled`.

| Dari | Ke | Aktor | Syarat |
| --- | --- | --- | --- |
| (baru) | `pending` | Anggota | BR-4, BR-13 |
| `pending` | `approved` | Pengurus | BR-4, BR-9 |
| `pending` | `rejected` | Pengurus | BR-8 |
| `pending` | `cancelled` | Anggota | BR-3 |
| `approved` | `in_use` | Pengurus (Sudah diambil) | Stok cukup (BR-5) |
| `approved` | `cancelled` | Anggota atau Pengurus | BR-7 |
| `in_use` | `awaiting_return` | Anggota (ajukan kembali) | Untuk SC: foto `after` lengkap |
| `awaiting_return` | `completed` | Pengurus | BR-6, BR-10, tanpa masalah |
| `awaiting_return` | `completed_with_notes` | Pengurus | Ada kerusakan/kehilangan/ketidaksesuaian foto; `verifierNote` wajib; `hasIssue = true`; kondisi barang rusak/hilang di-set otomatis (sebagian `needs_repair`, semua `broken`) |
| `completed_with_notes` | `completed_with_notes` (tanggung jawab selesai) | Pengurus | `hasIssue=true` dan `issueResolved` masih false â†’ set `issueResolved=true`, `issueResolvedAt`, `issueResolvedBy` |

Transisi lain **dilarang** (ditolak oleh kode dan Security Rules). Untuk Booking hanya-SC, `in_use` dimulai saat anggota menyelesaikan foto `before`; Booking hanya-SC tidak mengubah stok barang.

Tampilan status = warna + ikon + teks: Menunggu (kuning), Disetujui (hijau), Sedang Dipakai (biru), Menunggu Verifikasi (oranye), Selesai (abu), Selesai dengan Catatan (abu, ikon peringatan), Ditolak (merah), Dibatalkan (abu), plus lencana Terlambat (merah) pada `in_use`.

## 8. Hak Akses

| Aksi | Anggota | Pengurus |
| --- | --- | --- |
| Daftar/login dengan kode undangan | Ya | Ya |
| Lihat inventaris dan ketersediaan | Ya | Ya |
| CRUD barang dan kategori | Tidak | Ya |
| Buat Booking | Ya | Ya |
| Batalkan Booking sendiri (`pending`) | Ya | Ya |
| Setujui / tolak / Sudah diambil / verifikasi pengembalian | Tidak | Ya |
| Ambil foto SC `before`/`after` Booking sendiri | Ya | Ya |
| Lihat Booking dan foto milik orang lain | Tidak | Ya |
| Kelola kode undangan, nonaktifkan akun | Tidak | Ya |
| Lihat `activityLogs` | Tidak | Ya |
| Meminta penghapusan akun | Ya | Ya |

Security Rules wajib: anggota tidak boleh menulis ke `items`, `categories`, `inviteCodes`, `activityLogs`, atau mengubah `status` kecuali transisi yang diizinkan di bagian 7; peran dibaca dari `users/{uid}.role`.

## 9. Layar dan Rute

| Rute | Layar | Role | Fase |
| --- | --- | --- | --- |
| `/login`, `/register` | Login (NIM + password) dan registrasi (NIM + nama + kode undangan + password) | Semua | 1 |
| `/home` | Beranda anggota: tombol Pinjam Barang, Pakai SC, Booking aktif | Anggota | 1 |
| `/dashboard` | Dashboard pengurus: "Perlu tindakan" di atas, lalu statistik | Pengurus | 2 |
| `/inventory`, `/inventory/:id` | Daftar dan detail barang, cari dan filter | Semua | 1 |
| `/inventory/manage` | Tambah/ubah/hapus barang dan kategori | Pengurus | 1 |
| `/booking/new` | Form Booking (barang dan/atau SC, kalender SC) | Anggota | 1 (barang), 2 (SC) |
| `/bookings` | Booking Saya | Anggota | 1 |
| `/bookings/:id` | Detail Booking dan aksi sesuai status | Semua | 1 |
| `/bookings/:id/photos/:phase` | Kamera terpandu 4 sudut | Anggota | 2 |
| `/approvals` | Daftar Persetujuan (setuju/tolak di kartu) | Pengurus | 1 |
| `/bookings/:id/verify` | Verifikasi pengembalian dan banding foto | Pengurus | 1 / 2 |
| `/history` | Riwayat | Semua | 2 |
| `/profile` | Profil, kode undangan (pengurus), kebijakan privasi, dan jalur penghapusan akun | Semua | 1 |

Bottom navigation: Anggota = Beranda, Inventaris, Booking Saya, Profil. Pengurus = Dashboard, Persetujuan, Inventaris, Riwayat, Profil. Maksimal 5 tab.

## 10. Spesifikasi Fitur dan Kriteria Penerimaan

### F1. Autentikasi

- Registrasi: input NIM, nama, kode undangan, dan password (min. 6 karakter). Kode valid dan NIM belum terdaftar â†’ akun `member` dibuat dan langsung masuk.
- Login: input NIM dan password. Di balik layar, Firebase Auth memakai email sintetis `nim@himpunan.app` (lihat O-1).
- Implementasi lewat `AuthRepository` (antarmuka), sehingga mekanisme di baliknya bisa diganti.

Kriteria penerimaan:

- [ ] NIM duplikat ditolak dengan pesan jelas.
- [ ] Kode tidak aktif atau salah ditolak.
- [ ] Password minimal 6 karakter dan konfirmasi harus cocok.
- [ ] Akun nonaktif tidak bisa masuk.
- [ ] Pengguna yang sudah login langsung ke `/home` atau `/dashboard` sesuai role.
- [ ] Anggota dan Pengurus dapat menemukan jalur untuk meminta penghapusan akun di dalam aplikasi dan melalui halaman web publik; data dihapus/dianonimkan sesuai BR-16.

### F2. Inventaris

- CRUD barang; kategori; pencarian nama/kode; filter kategori dan kondisi; stepper jumlah.
- Daftar menampilkan `availableToBook` per barang.

Kriteria penerimaan:

- [ ] Pengurus dapat menambah, mengubah, menghapus barang (BR-14 ditegakkan).
- [ ] Anggota hanya bisa melihat.
- [ ] Kode barang unik.

### F3. Booking barang

- Pilih satu atau lebih barang (seperti keranjang), isi tanggal dan tujuan dalam **satu layar**.
- Pintasan tanggal: Hari ini, Besok, Pilih tanggal. Tujuan terakhir diingat lokal.
- Setelah kirim: status `pending`, pengurus diberi tahu (lihat F8).

Kriteria penerimaan:

- [ ] Jumlah melebihi `availableToBook` tidak bisa dikirim.
- [ ] Anggota bisa membatalkan selama `pending`.
- [ ] Pembuatan Booking dapat diselesaikan dalam â‰¤ 4 ketukan setelah barang dipilih.

### F4. Persetujuan dan serah-terima (pengurus)

- Kartu Booking dengan tombol Setujui dan Tolak langsung; Tolak membuka input alasan (BR-8).
- Tombol Sudah diambil pada Booking `approved`.
- Persetujuan massal untuk beberapa Booking terpilih (Fase 3).

Kriteria penerimaan:

- [ ] Stok berubah sesuai BR-5 dan tercatat di `activityLogs`.
- [ ] Dua pengurus yang menyetujui bersamaan tidak membuat `reservedQty` melebihi stok (Transaction).

### F5. Pengembalian

- Anggota menekan Ajukan Kembali; pengurus memeriksa, memilih Selesai atau Selesai dengan Catatan, mengisi catatan dan jumlah rusak/hilang jika ada, dan boleh melampirkan satu atau lebih foto `issue`.

Kriteria penerimaan:

- [ ] Stok kembali sesuai BR-6.
- [ ] Selesai dengan Catatan tidak bisa disimpan tanpa `verifierNote`.

### F6. Booking SC dan foto terpandu

- Pilih tanggal dan jam; kalender menandai slot terpakai (`approved`/`in_use`) dan memblokirnya.
- Foto terpandu: 4 slot tetap berurutan (Meja & kursi, Lantai, Rak & lemari, Pintu/jendela), kamera dalam aplikasi, kompres < 500 KB.
- Foto disimpan lokal dulu; antrean upload berjalan otomatis saat ada sinyal (`connectivity_plus` + `workmanager`); tampilan menunjukkan status per foto: menunggu, mengunggah, terkirim.
- Pengurus melihat foto `before` (kiri) dan `after` (kanan) per sudut dalam satu layar, dengan tombol Sesuai atau Ada masalah.

Kriteria penerimaan:

- [ ] Booking SC yang bentrok ditolak sistem (BR-9).
- [ ] Tidak bisa Selesai tanpa 8 foto (BR-10).
- [ ] Foto dari galeri tidak bisa dipilih.
- [ ] Foto yang diambil saat offline terunggah sendiri setelah sinyal kembali, tanpa duplikat.

### F7. Dashboard dan riwayat

- Dashboard pengurus: blok "Perlu tindakan (n)" berisi Booking `pending`, `awaiting_return`, dan yang terlambat; di bawahnya total barang, tersedia, sedang dipakai, rusak, aktivitas terbaru.
- Riwayat: anggota melihat miliknya, pengurus melihat semua; setiap entri membuka detail beserta foto dan catatan.

Kriteria penerimaan:

- [ ] Angka dashboard konsisten dengan data barang.
- [ ] Ketukan pada item "Perlu tindakan" langsung membuka layar tindakan terkait.

### F8. Notifikasi

- Wajib: pengurus tahu ada Booking baru; anggota tahu status berubah; pengingat pengembalian H-1 dan hari-H; penanda Terlambat.
- Mekanisme bergantung pada O-2.

## 11. Pedoman UX (HCI) yang wajib dipatuhi

- Target sentuh â‰¥ 48dp; kontras memadai; mendukung dark mode sistem.
- Satu aksi utama menonjol per layar; konfirmasi dialog **hanya** untuk aksi berisiko (hapus barang, tolak, batalkan Booking `approved`).
- Setiap daftar punya **empty state** ramah dengan tombol aksi; setiap pemuatan data memakai **skeleton**, bukan layar kosong.
- Status selalu warna + ikon + teks.
- Pesan error menyebut penyebab dan langkah perbaikan, bukan kode teknis.
- Setiap aksi yang mengubah data memberi umpan balik (snackbar) dan mencegah ketukan ganda (tombol nonaktif saat memproses).
- Layar form: default cerdas (tanggal hari ini), keyboard sesuai tipe, validasi inline.

## 12. Fase, Urutan Kerja, dan Kriteria Selesai

| Fase | Isi | Selesai jika |
| --- | --- | --- |
| 1: MVP | F1, F2, F3 (barang), F4 (setuju/tolak, Sudah diambil), F5, F7-lite dashboard pengurus (Perlu tindakan + statistik ringkas), F8 notifikasi dasar | Anggota dapat mendaftar, memesan barang, pengurus menyetujui, menyerahkan, dan memverifikasi pengembalian; stok benar; pengurus melihat antrean tindakan di dashboard |
| 2: Keunggulan | F6 (Booking SC + foto terpandu), F7 riwayat lengkap + banding foto | Booking SC dengan 8 foto, banding foto, dan cek bentrok berjalan end-to-end |
| 3: Penyempurnaan | Laporan kerusakan oleh anggota, QR scan serah-terima, log aktivitas, persetujuan massal | Fitur berjalan tanpa merusak fase 1 dan 2 |
| 4: Opsional | Ekspor CSV/PDF, analitik penggunaan, keamanan lanjutan | Hanya jika fase 1-3 stabil |
Setiap fitur dianggap **selesai** hanya bila: (a) semua kotak kriteria penerimaannya terpenuhi, (b) aturan bisnis terkait lolos uji manual atau uji unit untuk logika stok dan transisi status, (c) Security Rules sesuai bagian 8 sudah diuji dengan akun anggota, (d) tidak ada peringatan analyzer baru (`flutter analyze` bersih), dan (e) diuji di HP Android asli untuk fitur kamera, notifikasi, dan upload.

Saran pembagian: Anggota 1 = F1, F7, tema dan navigasi; Anggota 2 = F2, model data stok, Security Rules; Anggota 3 = F3â€“F6 dan antrean upload.

## 13. Keputusan Terbuka

| ID | Pertanyaan | Default yang dipakai sementara |
| --- | --- | --- |
| O-1 | **SELESAI.** Mekanisme login: email sintetis `nim@himpunan.app` + password yang dipilih pengguna saat registrasi (min. 6 karakter). Tanpa penyimpanan password di perangkat; pemulihan lewat pengurus | **Diputuskan:** password manual oleh pengguna (bukan dibuat otomatis). Dibungkus `AuthRepository` agar mekanisme bisa diganti |
| O-2 | Notifikasi push saat aplikasi tertutup butuh Cloud Functions (paket Firebase Blaze) | Fase 1: pembaruan real-time lewat listener Firestore + notifikasi lokal saat aplikasi berjalan. Push FCM via Cloud Functions ditambahkan jika tim menyetujui Blaze |
| O-3 | Jam operasional SC dan durasi maksimum satu Booking SC | Tanpa batas jam; slot per 1 jam; durasi maksimum 8 jam |
| O-4 | Apakah pengurus pertama dibuat manual di Firebase Console | Ya: set `role = admin` manual untuk akun pengurus pertama |

AI Agent: jika tugasmu menyentuh salah satu ID di atas, pakai default dan tandai jelas di laporanmu bahwa itu default sementara.

## 14. Batasan Teknis dan Keamanan

- Jangan menyimpan password atau data sensitif di Firestore; jangan commit `google-services.json` dengan kunci pribadi ke repositori publik.
- Semua penulisan stok dan status lewat Transaction; tidak ada penulisan stok langsung dari widget.
- Kompresi foto sebelum upload; hanya URL disimpan di Firestore.
- Penanganan offline: Firestore cache bawaan untuk data; antrean khusus untuk foto SC.
- Batas kuota: pantau penggunaan Firebase gratis (Spark); hindari listener yang membaca seluruh koleksi `bookings` untuk anggota, gunakan query terfilter `userId`.



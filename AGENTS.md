# AGENTS.md â€” Panduan Kerja Tim & AI Agent (SiSCA)

Dokumen ini adalah **kontrak kerja** untuk semua anggota tim dan AI Agent yang membantu.

- **Sumber kebenaran tunggal:** [`docs/PRD.md`](docs/PRD.md)
- **Dokumen pendukung:** [`docs/Rancangan-Proyek.md`](docs/Rancangan-Proyek.md)

Jika ada konflik antara permintaan sesaat dan PRD, **ikuti PRD** dan tanyakan dulu ke manusia sebelum menyimpang.

---

## 0. Aturan wajib AI Agent

1. Kerjakan **satu fitur per giliran**. Jangan membangun fitur fase berikutnya sebelum fase sekarang memenuhi Definition of Done.
2. **Jangan menambah** fitur, layar, paket, atau role di luar PRD. Jika perlu, usulkan di akhir jawaban dan tunggu persetujuan.
3. **Jangan mengubah** nama koleksi, nama field, nilai enum status, dan aturan bisnis (PRD Â§5â€“Â§6). Nama-nama itu **kontrak**.
4. Semua teks yang tampil ke pengguna memakai **Bahasa Indonesia** dan istilah di Glosarium (PRD Â§3). Nama kode (variabel, class, field) memakai **Bahasa Inggris**.
5. Setiap perubahan stok, status Booking, atau data penting **wajib lewat Firestore Transaction** dan ditulis ke `activityLogs`.
6. **Jangan mengandalkan UI untuk keamanan.** Hak akses juga ditegakkan di Firestore Security Rules.
7. Jika spesifikasi ambigu atau menyentuh Keputusan Terbuka (PRD Â§13), **berhenti dan tanya**, jangan menebak. Jika memakai default, tandai jelas di laporan.
8. Setelah selesai, laporkan: file yang diubah, aturan bisnis yang tersentuh, cara menguji, dan hal yang belum dikerjakan.

---

## 1. Arsitektur & struktur proyek

MVVM sederhana per fitur:

```
data/          -> repository (akses Firebase HANYA di sini)
application/   -> Riverpod notifier (ViewModel)
presentation/  -> widget (hanya baca state & panggil notifier)
```

- Struktur **feature-first**: `lib/core/...` dan `lib/features/<fitur>/{data,application,presentation}/`.
- **Tidak ada logika bisnis di widget.**
- UI Material 3, locale `id_ID`, format tanggal `intl`.

Dokumen & panduan:

```
/
  AGENTS.md                  <- file ini
  docs/
    README.md
    PRD.md                   <- sumber kebenaran
    Rancangan-Proyek.md      <- dokumen pendukung
```

---

## 2. Status proyek saat ini

**Checkpoint F1â€“F3:**

- **Fase 1 fondasi SELESAI:** Firebase (`lib/firebase_options.dart`, `google-services.json`), `main.dart`, Google Services + `minSdk`, struktur `core/` + `features/*`, tema, router, utils, widget, `firestore.rules`, `storage.rules`, `firebase.json`, `flutter analyze` bersih; F1 merged `develop`; nav shell per role + profil + logout.
- **F1 Autentikasi:** NIM + nama + kode undangan + password + konfirmasi; synthetic `nim@himpunan.app`; `inviteCodes.active`; `role=member`, `active=true`, `lateCount=0`, `damageCount=0`, `createdAt`; Firestore Transaction; NIM duplikat + akun nonaktif; login NIM + password; `memberâ†’/home`, `adminâ†’/dashboard`; guard member/admin; inactiveâ†’login; wrong-home correction.
- **F2 Inventaris SELESAI kode+merge:** `develop` `f6add70`, PR #4 `feat/f2-inventory`; `CategoryModel`, `ItemModel`, kode unik, `totalQty`, `borrowedQty`, `reservedQty`, `brokenQty`, `condition`, `photoUrl`, `location`, `categoryId`, `createdAt`, `updatedAt`; `availableNow`, `availableToBook`, `isValidItemQuantity`, `canDeleteItem`, BR-14; `InventoryRepository`, `FirebaseInventoryRepository`, `InventoryController`, `itemsProvider`, `categoriesProvider`, `itemProvider`; inventaris cari/filter/detail; pengurus CRUD barang + kategori; FAB admin; form validasi; Security Rules `items`/`categories`. F2 `firestore.rules` konfirmasi user sudah publish. Bug `_CategoryNameDialog`, `_run()`, `_log()` diperbaiki.
- **F3 Booking barang kode+test SELESAI di branch:** `feat/f3-booking-barang`; commit `7a314ed`, `d5ebb37`, `03a1b84`; F3 belum di-push/PR/merge. Booking `type='items'`, `status=pending`, `items`, `borrowDate`, `returnDate`, `purpose`, `userId`, `userName`, `nim`, `scStart=null`, `scEnd=null`; BR-3, BR-4, BR-13, BR-15; BR-5 tunda F4; `canTransition`, `rejectReasonError`, `BookingRules`; `BookingRepository`, `FirebaseBookingRepository`, `BookingController`, `BookingCart`, `BookingPreferences`; `shared_preferences` key `booking.lastPurpose`; create + cancel `pending` lewat Transaction + `activityLogs`; `activityLogs` member create terbatas; form + keranjang + item picker + detail + list + status; `BookingCard`; `BookingStatusChip`; `/booking/new`, `/bookings`, `/bookings/:id`; Beranda **Pinjam Barang**; guard `bookingNew` + `bookings` member-only; `bookingDetail` shared. Rules `bookings` + `activityLogs` F3 ditulis repo; **publish + E2E pending**.
- **F4 Persetujuan + "Sudah diambil" selesai kode+uji di branch:** `feat/f4-approval`; `ApprovalController`/`ApprovalActionState`, `pendingBookingsProvider`/`approvedBookingsProvider`; `/approvals` tab Menunggu/Disetujui (+ aksi di Detail); approve (BR-4/BR-5 `reservedQty +=`), reject (BR-8 alasan wajib), `markPickedUp` (`pickedUpAt`, `reservedâ†’borrowed`), batal `approved` (BR-7 lepas `reservedQty` + wajib `cancelReason`); Dashboard pengurus **"Sedang Dipinjam"** (`watchInUseBookings`, `InUseCard`); dialog alasan bersama `core/widgets/reason_input_dialog.dart`; rules `bookings` multi-transisi + `items` cabang anggota (hanya turunkan `reservedQty`); rules F4 sudah dipublish user; E2E approve/batal-approved/Dashboard dikonfirmasi user di HP Android.
- **F5 Pengembalian SELESAI kode+merge (user konfirmasi merged ke `develop`):** anggota `in_use->awaiting_return` (`requestReturn`, `returnedAt`); pengurus verifikasi `awaiting_return->completed|completed_with_notes` (`verifiedBy`, `verifierNote`, `hasIssue`, `damagedByItem`) lewat Transaction; BR-6/BR-12 `borrowedQty` turun, `brokenQty` naik, `lateCount`/`damageCount` +1 per Booking. Kondisi barang auto-update saat rusak (`sebagian->needs_repair`, `semua->broken`). Alert tanggung jawab (`IssueNoticeCard`, kontak `lib/core/constants/pengurus_contact.dart`) tampil di Beranda/Booking/Detail sampai pengurus tandai selesai (`issueResolved*`, tab Persetujuan "Masalah"). Persetujuan pakai `TabBar` 4 tab tanpa scroll. Form pinjam: identitas Nama/NIM read-only + tujuan (`395813c`).
- **F7-lite Dashboard pengurus SELESAI kode (belum commit/PR/merge):** blok "Perlu tindakan (n)" (menunggu persetujuan, menunggu verifikasi kembali, tanggung jawab belum selesai, terlambat/`in_use` lewat jatuh tempo BR-12) + statistik barang (total/tersedia/sedang dipakai/rusak) + daftar "Sedang Dipinjam". Tap tindakan membuka tab Persetujuan terkait (`/approvals?tab=...`). Helper murni `DashboardSummary` + unit test.
- **Revisi UI (disepakati):** Beranda anggota menampilkan daftar Booking aktif (pending/approved/in_use/awaiting_return + bermasalah belum selesai); tab anggota "Booking Saya" diubah jadi "Riwayat" (selesai/ditolak/dibatalkan; route tetap `/bookings`). Kontak pengurus: Gilang 0857-7551-5180.
- **Verifikasi lokal F1-F7-lite:** `flutter analyze` bersih; `flutter test` **104 passed**. `firestore.rules` diperbarui (F5 + resolve issue) — **wajib publish + rebuild app** sebelum E2E.
- **Penyimpangan/tertunda:** `shared_preferences` (F3), `cancelReason` (F4), `issueResolved*` + auto-condition + konstanta kontak + `verifierNote` min 5 (F5) di luar/penajaman PRD §5 -> butuh persetujuan tim/PRD. Tab "Riwayat" anggota (menggantikan "Booking Saya") = deviasi UI sementara dari PRD §9. Data rusak lama (kondisi masih "Baik") perlu edit manual sekali. Foto bukti `issue` -> F6; Riwayat pengurus lengkap -> F7 penuh. Tidak commit `ios/`, `web/`, secrets.
- **Scope MVP (disepakati):** F1-F5 + **F7-lite Dashboard pengurus** (Perlu tindakan + statistik ringkas) + **F8 Notifikasi dasar**. Di luar MVP: F6 Booking SC+foto, F7 Riwayat lengkap, ekspor CSV/PDF, analitik, keamanan lanjutan (Fase 4).
- **Next:** publish rules + rebuild + E2E F5/F7-lite di HP Android. Lalu commit/PR F7-lite, kemudian **F8 Notifikasi dasar** -> rilis MVP.
Catatan penting:

- Paket **`material_ui` adalah library Material resmi baru** (dari `flutter/packages`). **JANGAN** menggantinya ke `flutter/material.dart`.
- `compileSdk = 37` sengaja dipertahankan; jangan diturunkan tanpa alasan build.

---

## 3. Peran & kepemilikan (3 anggota)

| Anggota | Peran | Tanggung jawab | Folder & file |
| --- | --- | --- | --- |
| **Anggota 1** | UI/UX, Auth, Navigasi | F1 Autentikasi, `AuthRepository`, redirect router berdasarkan sesi & role, bottom nav per role, tema, widget bersama (StatusChip/EmptyState/Skeleton), kerangka Beranda/Dashboard | `lib/features/auth/**`, `lib/features/dashboard/**`, `lib/core/**`, `lib/main.dart` |
| **Anggota 2** | Inventaris & Data/Keamanan | F2 Inventaris (CRUD barang & kategori, cari/filter, detail), logika stok via Transaction, kelola kode undangan & nonaktifkan akun, pemilik Security Rules | `lib/features/inventory/**`, `lib/features/profile/**`, `firestore.rules`, `storage.rules`, model data bersama |
| **Anggota 3** | Booking & Dokumentasi | F3 Booking barang, F4 Persetujuan + "Sudah diambil", F5 Pengembalian + verifikasi, (Fase 2) F6 foto SC, Riwayat | `lib/features/booking/**`, `lib/features/approval/**`, `lib/features/sc_photos/**`, `lib/features/history/**` |
| **Bersama** | â€” | Desain model data, review Security Rules, notifikasi, integrasi, pengujian, dokumentasi, presentasi | â€” |

**File rawan konflik** â€” koordinasi sebelum mengubah:

- `pubspec.yaml`
- `lib/core/router/app_router.dart` (pemilik: Anggota 1)
- `lib/main.dart`
- `firestore.rules` / `storage.rules` (pemilik: Anggota 2)
- model data bersama

---

## 4. Branch & PR

Model: **Feature â†’ develop â†’ main**.

- `main` = rilis stabil (hanya fase yang sudah lulus DoD). **Jangan dikerjakan langsung.**
- `develop` = integrasi harian tim. **Semua** feature branch merge ke sini.
- Buat feature branch dari `develop`:

```powershell
git checkout develop
git pull
git checkout -b feat/<fitur>
```

- Sebelum merge: `git fetch` â†’ `git rebase origin/develop` â†’ `flutter analyze` **bersih**.
- **Bebas merge** (self-merge boleh), tetapi **1 PR = 1 fitur** dan `flutter analyze` wajib bersih.
- **Urutan merge ke `develop` tetap:** F1 -> F2 -> F3 -> F4 -> F5 -> F7-lite Dashboard -> F8 Notifikasi dasar.
- Saat Fase 1 MVP tuntas & DoD lulus â†’ merge `develop` â†’ `main`, lalu tag rilis (mis. `v0.1.0-mvp`).

Nama branch & commit:

- Branch: `feat/<fitur>`, `fix/<ringkas>`, `chore/<ringkas>`.
- Commit: `feat: ...`, `fix: ...`, `chore: ...`, `docs: ...`.

---

## 5. Urutan eksekusi (roadmap)

Merge mengikuti nomor (ketergantungan). Branch boleh dibuka paralel, tetapi merge berurutan.

### Fase 1 â€” MVP

| # | Fitur | Pemilik | Branch | Bergantung pada | Merge setelah |
| --- | --- | --- | --- | --- | --- |
| 1 | F1 Autentikasi | Anggota 1 | `feat/f1-auth` | â€” | â€” |
| 2 | F2 Inventaris | Anggota 2 | `feat/f2-inventory` | F1 (role) | F1 |
| 3 | F3 Booking barang | Anggota 3 | `feat/f3-booking-barang` | F1 + model stok F2 | F2 |
| 4 | F4 Persetujuan + "Sudah diambil" | Anggota 3 | `feat/f4-approval` | F3 + Transaction stok | F3 |
| 5 | F5 Pengembalian + verifikasi | Anggota 3 | `feat/f5-pengembalian` | F4 | F4 |
| 6 | Notifikasi dasar | Anggota 1 | `feat/notifikasi-dasar` | F3â€“F5 | F5 |

**Fase 1 selesai** bila alur daftar â†’ pesan barang â†’ setujui â†’ serah-terima â†’ verifikasi pulang berjalan dan **stok benar di tiap langkah**.

### Fase 2 â€” Keunggulan

7. F6 Booking SC + foto terpandu + cek bentrok + antrean upload (Anggota 3)
8. F7 Dashboard + Riwayat (Anggota 1)

Fase 3 & 4 menyusul sesuai PRD Â§12.

**Kerja paralel saat F1 belum merge:** Anggota 2 menyiapkan model data `items/categories` + rumus stok + rules; Anggota 3 menulis state machine status booking (logika murni + unit test) tanpa UI yang bergantung auth.

---

## 6. Definition of Done (PRD Â§12)

Sebuah fitur dianggap **selesai** hanya bila:

- (a) semua kriteria penerimaannya terpenuhi;
- (b) logika stok & transisi status lolos uji;
- (c) Security Rules sesuai PRD Â§8 diuji dengan akun anggota;
- (d) `flutter analyze` bersih tanpa warning baru;
- (e) fitur kamera, notifikasi, dan upload diuji di **HP Android asli**.

---

## 7. Keamanan & rahasia

- `android/app/google-services.json` dan `lib/firebase_options.dart` **di-`.gitignore`** â€” jangan commit.
- Bagikan file rahasia secara manual ke tim; jangan pernah menaruh kunci di repo publik.
- Jangan menyimpan password atau data sensitif di Firestore.

---

## 8. Perintah penting

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

Paket ditambahkan **per fase** (PRD Â§4), jangan sekaligus.

---

## 9. Format laporan akhir tugas

- Fitur/fase & branch
- File yang diubah
- Aturan bisnis (ID `BR-x`) yang tersentuh
- Cara menguji (langkah)
- Yang belum dikerjakan / butuh keputusan





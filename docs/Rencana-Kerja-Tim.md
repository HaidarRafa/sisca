# Rencana Kerja Tim SiSCA (Fase 1–4)

Dokumen ini adalah ringkasan kerja tim yang **diturunkan dari** [`PRD.md`](PRD.md) dan [`AGENTS.md`](../AGENTS.md).
Jika ada konflik, **PRD adalah sumber kebenaran**.

- **Legenda status:** ✅ Selesai · 🟡 Sedang berjalan · ⏳ Belum mulai · 🔒 Terblokir
- **Arsitektur:** MVVM per fitur (`data/` → `application/` → `presentation/`), feature-first.
- **Kontrak beku:** nama koleksi/field, nilai `status`, `BR-x`, istilah UI (Glosarium). Kode berbahasa Inggris, UI Bahasa Indonesia.

---

## 0. Snapshot progres saat ini

### Sudah dikerjakan

| Area | Artefak / hasil |
| --- | --- |
| **Fondasi Fase 1** | Firebase, Material 3, router, `ProviderScope`, tema light/dark, `id_ID`, shared `StatusChip`/`EmptyState`/`Skeleton`, baseline `firestore.rules` + `storage.rules`, Android debug build. `ios/`, `web/` sengaja untracked; target produk hanya Android. |
| **F1 Data** | `lib/core/models/user_model.dart`; `UserModel`; `UserRole.admin`/`member`; `lib/core/constants/firestore_paths.dart`; `lib/core/utils/validators.dart` tambahan `password` + `confirmPassword`; `AuthRepository`; `FirebaseAuthRepository`; `AuthException`. |
| **F1 Application** | `AuthController`; `AuthFormState`; `authRepositoryProvider`; `authStateProvider`; `authControllerProvider`; `register`; `signIn`; `signOut`; `clearError`. |
| **F1 Registrasi** | Input NIM + nama + kode undangan + password + konfirmasi; password min. 6; Firebase Auth dibuat dulu; cek `inviteCodes/{code}.active`; **Firestore Transaction** membuat `users/{uid}`; `nim`, `name`, `role=member`, `active=true`, `lateCount=0`, `damageCount=0`, `createdAt=serverTimestamp`; NIM duplikat/email ditolak; kode undangan salah/inaktif ditolak; cleanup `createdUser.delete()`. |
| **F1 Login** | Login NIM + password; synthetic `nim@himpunan.app`; profile harus ada; `active != false`; `authStateChanges`; error Bahasa Indonesia; akun nonaktif tidak bisa masuk; `member→/home`, `admin→/dashboard`. |
| **F1 UI** | `LoginScreen`; `RegisterScreen`; copy istilah Glosarium; inline validation; server error; loading + spinner + disabled; `AutofillGroup`; `AutofillHints`; keyboard types; show/hide; fokus invalid pertama; autovalidate setelah submit; min-height 48; contrast/dark mode; `Semantics(liveRegion)`; tanpa fitur di luar PRD. |
| **F1 Router** | `routerProvider`; `RouterNotifier`; `resolveRedirect`; `refreshListenable`; `/login`; `/register`; `/home`; `/dashboard`; GoRouter stabil; `unauth/inactive→/login`; `/login` + `/register` hanya tanpa session; `member→/home`; `admin→/dashboard`; wrong-home correction; `loading/error→null`. |
| **F1 Test** | `test/core/validators_test.dart`; `test/features/auth/auth_screens_test.dart`; `test/core/router/redirect_logic_test.dart`; existing `test/widget_test.dart`. |
| **F1 Docs** | `docs/PRD.md` §9, §10 F1, acceptance tambahan password/konfirmasi, O-1 **SELESAI**; `docs/Rencana-Kerja-Tim.md`. |
| **F1 Git** | `feat/f1-auth`; F1 merged ke `develop`; PR #1; `origin/feat/f1-auth` sama dengan `feat/f1-auth` tip `e18e0d4`; `origin/develop` berisi F1; `develop` sinkron remote. |

### Sudah diverifikasi lokal

| Check | Hasil |
| --- | --- |
| `flutter analyze` | No issues found |
| `flutter test` | **23 passed** |
| `flutter build apk --debug` | Sukses saat Fondasi Fase 1; tidak diklaim E2E F1. |

### Belum / pending

| Area | Keterangan |
| --- | --- |
| **E2E F1** | Belum diuji sampai Firebase provider + seed + Security Rules siap dan dijalankan. F1 checklist `docs/PRD.md` §10 tetap `[ ]`. |
| **Security Rules F1** | `users` + `inviteCodes` masih perlu A2; Firestore baseline deny-all `allow read, write: if false`. |
| **Firebase Console** | Aktifkan provider Email/Password; seed `users/{uid}.role=admin`, `users/{uid}.active=true`, `inviteCodes/<kode>.active=true`; NIM admin belum terdaftar. |
| **Testing** | Unit test Firebase repository; rules test akun anggota/admin; device HP Android; dark mode; sesi restart; F1 acceptance penuh. |
| **Next** | Bottom nav per role; F2; F3; F4; F5; F8; F6; F7; P3; P4. |

---

## 1. Milestone (awal → akhir)

| Milestone | Fase | Isi | Definisi selesai | Status |
| --- | --- | --- | --- | --- |
| M0 | 1 | Fondasi: Firebase, struktur, tema, router, widget | analyze bersih, build sukses | ✅ |
| M1 | 1 | F1 Autentikasi + redirect role | kode + test + merge `develop`; **E2E Firebase + rules + seed menunggu** | 🟡 F1 kode selesai; E2E pending |
| M2 | 1 | F2 Inventaris + Profil/Undangan + Rules | F2 DoD + E2E F1 lulus | ⏳ |
| M3 | 1 | F3 Booking barang | buat/batal, stok benar | ⏳ |
| M4 | 1 | F4 Persetujuan + Sudah diambil | BR-5 + aman konkurensi | ⏳ |
| M5 | 1 | F5 Pengembalian + verifikasi | BR-6 + stok benar | ⏳ |
| M6 | 1 | F8 Notifikasi dasar → rilis `v0.1.0-mvp` | alur penuh jalan, stok benar tiap langkah | ⏳ |
| M7 | 2 | F6 Booking SC + foto terpandu | 8 foto, cek bentrok, upload offline | ⏳ |
| M8 | 2 | F7 Dashboard + Riwayat | angka konsisten, navigasi tindakan | ⏳ |
| M9 | 3 | Kerusakan, Terlambat, QR, log, persetujuan massal | stabil, tak merusak fase 1–2 | ⏳ |
| M10 | 4 | Grafik, export PDF/Excel | opsional, setelah stabil | ⏳ |

---

## 2. Daftar fitur & tanggung jawab

| ID | Fitur | Pemilik | Branch | Bergantung | Merge setelah | Kriteria utama | Status |
| --- | --- | --- | --- | --- | --- | --- | --- |
| F1 | Autentikasi + redirect role | A1 | `feat/f1-auth` | — | — | Registrasi NIM + nama + kode undangan + password + konfirmasi; password min. 6; login NIM + password; synthetic `nim@himpunan.app`; undangan `active`; `role=member`, `active=true`; NIM duplikat ditolak; akun nonaktif ditolak; create `users` via Transaction; cleanup; `member→/home`, `admin→/dashboard`; `/register`; inactive→/login; wrong-home correction; **`feat/f1-auth` → `develop`** | 🟡 kode + test + merge; E2E pending |
| F2 | Inventaris (CRUD, cari/filter, stok) | A2 | `feat/f2-inventory` | F1 | F1 | pengurus CRUD, anggota baca, kode unik, BR-14 | ⏳ |
| — | Profil, kode undangan, nonaktifkan akun | A2 | `feat/profile-invite` | F1, F2 | F2 | pengurus kelola undangan & akun | ⏳ |
| F3 | Booking barang | A3 | `feat/f3-booking-barang` | F1 + stok F2 | F2 | qty ≤ availableToBook, batal saat pending, ≤ 4 ketukan | ⏳ |
| F4 | Persetujuan + "Sudah diambil" | A3 | `feat/f4-approval` | F3 | F3 | BR-5, aman dua pengurus bersamaan, reject wajib alasan | ⏳ |
| F5 | Pengembalian + verifikasi | A3 | `feat/f5-pengembalian` | F4 | F4 | BR-6, verifierNote wajib bila ada masalah | ⏳ |
| F8 | Notifikasi dasar | A1 | `feat/notifikasi-dasar` | F3–F5 | F5 | pengurus tahu booking baru, anggota tahu perubahan status | ⏳ |
| F6 | Booking SC + foto terpandu | A3 | `feat/f6-sc` | F5 + paket fase 2 | F8 | BR-9, BR-10, BR-11, upload offline idempoten | ⏳ |
| F7 | Dashboard + Riwayat | A1 | `feat/f7-dashboard-riwayat` | F6 | F6 | "Perlu tindakan" akurat + navigasi aksi | ⏳ |
| P3 | Kerusakan, Terlambat, QR, log, bulk | A2/A3 | per-item | F7 | F7 | stabil | ⏳ |
| P4 | Grafik, export | A1/A3 | per-item | P3 | P3 | opsional | ⏳ |

> Bottom navigation per role (Anggota 4 tab, Pengurus 5 tab) = tanggung jawab **A1**, dibangun setelah layar F2–F5 tersedia.

---

## 3. Tanggung jawab per anggota

| Anggota | Peran | Folder/file | Fitur | Tugas lintas-fungsi |
| --- | --- | --- | --- | --- |
| A1 | UI/UX, Auth, Navigasi, Dashboard/Riwayat, Notifikasi | `features/auth/**`, `features/dashboard/**`, `core/**`, `main.dart` | F1, F8, F7 | Tema, widget bersama (StatusChip/EmptyState/Skeleton), router/redirect, navigasi per role, desain F8/F7 |
| A2 | Inventaris, Data & Keamanan | `features/inventory/**`, `features/profile/**`, `firestore.rules`, `storage.rules`, model bersama | F2, Profil/Undangan | Skema data, Transaction stok (bersama A3), pemilik Security Rules |
| A3 | Booking & Dokumentasi | `features/booking/**`, `features/approval/**`, `features/sc_photos/**`, `features/history/**` | F3, F4, F5, F6 | State machine + unit test, `activityLogs`, antrean upload foto |
| Bersama | — | `core/models`, docs, `pubspec.yaml` | — | Review rules, notifikasi integrasi, pengujian, dokumentasi, presentasi |

---

## 4. File rawan konflik & koordinasi

| File | Pemilik | Aturan |
| --- | --- | --- |
| `pubspec.yaml` | Bersama | Usul + setuju sebelum tambah paket (per fase) |
| `lib/core/router/app_router.dart` | A1 | PR A2/A3 tidak mengubah tanpa koordinasi |
| `lib/main.dart` | A1 | Idem |
| `firestore.rules` / `storage.rules` | A2 | Usulan aturan dari A1/A3 lewat review A2 |
| `lib/core/models/*` | Bersama (lead A2) | Perubahan field = diskusi tim |
| `lib/core/widgets/*` | A1 | Pakai ulang, jangan duplikasi |

---

## 5. Model data (kontrak)

| Koleksi | Field kunci | Penulis utama |
| --- | --- | --- |
| `users/{uid}` | `nim`, `name`, `role` (`admin`\|`member`), `active`, `lateCount`, `damageCount`, `createdAt` | register (A1), nonaktifkan (A2) |
| `inviteCodes/{code}` | `active`, `createdBy`, `createdAt` | A2 (pengurus) |
| `categories/{id}` | `name` | A2 |
| `items/{id}` | `name`, `code`, `categoryId`, `photoUrl`, `location`, `totalQty`, `borrowedQty`, `reservedQty`, `brokenQty`, `condition`, `createdAt`, `updatedAt` | A2 (stok via Transaction A3) |
| `bookings/{id}` | `userId`, `userName`, `nim`, `type`, `items[]`, `scStart`, `scEnd`, `borrowDate`, `returnDate`, `purpose`, `status`, `rejectReason`, `approvedBy`, `pickedUpAt`, `returnedAt`, `verifiedBy`, `verifierNote`, `hasIssue`, `createdAt`, `updatedAt` | A3 |
| `bookingPhotos/{id}` | `bookingId`, `phase` (`before`\|`after`\|`issue`), `angle`, `url`, `takenAt`, `uploadedAt` | A3 |
| `activityLogs/{id}` | `actorId`, `actorName`, `action`, `targetType`, `targetId`, `detail`, `createdAt` | A2/A3 |

Stok dihitung (tidak disimpan): `availableNow = totalQty - borrowedQty - brokenQty`; `availableToBook = availableNow - reservedQty`.

---

## 6. Transisi status Booking (kontrak)

| Dari | Ke | Aktor | Syarat |
| --- | --- | --- | --- |
| (baru) | `pending` | Anggota | BR-4, BR-13 |
| `pending` | `approved` | Pengurus | BR-4, BR-9 |
| `pending` | `rejected` | Pengurus | BR-8 |
| `pending` | `cancelled` | Anggota | BR-3 |
| `approved` | `in_use` | Pengurus | BR-5 |
| `approved` | `cancelled` | Anggota/Pengurus | BR-7 |
| `in_use` | `awaiting_return` | Anggota | (SC: foto `after` lengkap) |
| `awaiting_return` | `completed` | Pengurus | BR-6, BR-10, tanpa masalah |
| `awaiting_return` | `completed_with_notes` | Pengurus | BR-6, `verifierNote` wajib, `hasIssue = true` |

---

## 7. Hak akses (ditegakkan di Security Rules)

| Aksi | Anggota | Pengurus |
| --- | --- | --- |
| Daftar/login | Ya | Ya |
| Lihat inventaris | Ya | Ya |
| CRUD barang/kategori | Tidak | Ya |
| Buat Booking | Ya | Ya |
| Batalkan Booking sendiri (`pending`) | Ya | Ya |
| Setujui/tolak/serah-terima/verifikasi | Tidak | Ya |
| Foto SC Booking sendiri | Ya | Ya |
| Lihat Booking/foto orang lain | Tidak | Ya |
| Kelola undangan, nonaktifkan akun | Tidak | Ya |
| Lihat `activityLogs` | Tidak | Ya |

---

## 8. Aturan bisnis (ringkas, BR-1..15)

| ID | Inti |
| --- | --- |
| BR-1 | Satu NIM = satu akun |
| BR-2 | Hanya undangan `active`, akun baru `member`, admin via Console/pengurus |
| BR-3 | Anggota lihat/batal Booking sendiri, batal hanya `pending` |
| BR-4 | Qty ≤ `availableToBook` saat kirim & setujui (cek di Transaction) |
| BR-5 | Setuju: `reservedQty += qty`; Sudah diambil: `reservedQty -= qty`, `borrowedQty += qty` |
| BR-6 | Kembali: `borrowedQty -= qty`, `brokenQty`/`damageCount` sesuai catatan |
| BR-7 | Batal setelah `approved`: `reservedQty -= qty` |
| BR-8 | Tolak wajib `rejectReason` min 5 karakter |
| BR-9 | SC tidak bentrok dengan `approved`/`in_use` |
| BR-10 | SC `completed` butuh 4 foto `before` + 4 `after` |
| BR-11 | Foto kamera in-app, kompres < 500 KB |
| BR-12 | Terlambat = turunan (`in_use` + `returnDate` lewat), bukan status |
| BR-13 | `returnDate ≥ borrowDate`, `borrowDate` bukan masa lalu |
| BR-14 | Hapus barang ditolak bila ada `borrowedQty`/`reservedQty` > 0 |
| BR-15 | Akun `active = false` tak bisa login/buat Booking |

---

## 9. Paket per fase (jangan dicampur)

| Fase | Paket |
| --- | --- |
| 1 | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `flutter_riverpod`, `go_router`, `intl`, `flutter_local_notifications` |
| 2 | `camera`, `flutter_image_compress`, `path_provider`, `permission_handler`, `connectivity_plus`, `workmanager`, `table_calendar`, `cached_network_image`, `shimmer` |
| 3 | `mobile_scanner` |
| 4 | `fl_chart`, `pdf`, `printing`, `excel` |

---

## 10. Definition of Done (tiap fitur)

| Gate | Syarat |
| --- | --- |
| a | Semua kriteria penerimaan terpenuhi |
| b | Logika stok & transisi lolos uji |
| c | Security Rules diuji dengan akun anggota |
| d | `flutter analyze` bersih tanpa warning baru |
| e | Kamera/notifikasi/upload diuji di HP Android asli |
| Tambahan | `flutter test` hijau, 1 PR = 1 fitur, rebase `origin/develop` sebelum merge |

---

## 11. Alur Git & rilis

| Langkah | Aksi | Penanggung |
| --- | --- | --- |
| 1 | Branch dari `develop`: `feat/<fitur>` | pemilik fitur |
| 2 | Sebelum merge: `git fetch` → `git rebase origin/develop` → `flutter analyze` | pemilik fitur |
| 3 | PR 1 fitur, bebas merge | pemilik fitur |
| 4 | Merge ke `develop` berurutan F1 → F2 → F3 → F4 → F5 → F8 | tim |
| 5 | Fase 1 lulus DoD → `develop` → `main`, tag `v0.1.0-mvp` | tim |
| Format | branch `feat/ fix/ chore/`; commit `feat: fix: chore: docs:` | semua |

---

## 12. Prasyarat E2E F1 (segera)

Sudah tercapai di kode: `LoginScreen`, `RegisterScreen`, `AuthRepository`, `FirebaseAuthRepository`, `AuthController`, `AuthFormState`, `authStateProvider`, `routerProvider`, `RouterNotifier`, `resolveRedirect`, test analyze/unit/widget, F1 `develop` merge.

Belum tercapai sampai ini dijalankan + diverifikasi.

| Item | Detail | PIC | Status |
| --- | --- | --- | --- |
| F1 kode & test | analyze clean + `flutter test` 23 passed + F1 merged `develop` | A1 | ✅ |
| F1 merge `develop` | PR #1 `feat/f1-auth`; F1 + dokumen di `origin/develop` | tim | ✅ |
| Provider Email/Password aktif | Firebase Console | A2/tim | ⏳ |
| Seed admin + 1 undangan | `users/{uid}.role = admin`, `users/{uid}.active = true`, `inviteCodes/<kode>.active = true`; admin + kode aktif; NIM admin belum terdaftar | tim | ⏳ |
| Rules `users`/`inviteCodes` terpasang | PRD §8 + §12; `users` create member self + read self/admin; `inviteCodes` get active check + deny list; `role`, `nim`, `active` tak diubah member; Firestore baseline deny-all harus diganti | A2 | 🔒 menunggu A2 |
| Uji manual | daftar kode valid/salah/inaktif; NIM duplikat; NIM kosong/non-angka; nama kosong; password < 6; konfirmasi tak cocok; login benar/salah; akun `active=false`; `member→/home`; `admin→/dashboard`; wrong-home correction; `/register`; logout; sesi bertahan restart; loading/error; dark mode | A1 + tim | ⏳ |

---

## 13. Risiko & keputusan terbuka

| ID | Hal | Default/aksi | PIC |
| --- | --- | --- | --- |
| O-2 | Push saat app tertutup butuh Blaze | Fase 1: listener + notifikasi lokal | A1 (tunggu persetujuan) |
| O-3 | Jam operasional SC / durasi | Tanpa batas jam, slot 1 jam, maks 8 jam | A3 |
| O-4 | Admin pertama manual | Ya (Console) | tim |
| R1 | Konflik file bersama | Koordinasi pemilik file | semua |
| R2 | Kuota Spark | Query terfilter `userId`, hindari listener seluruh `bookings` | A3 |
| R3 | Atomic stok & SC overlap | Transaction + unit test + uji HP asli | A3/A2 |
| R4 | Rahasia repo | `google-services.json` & `firebase_options.dart` gitignored | semua |

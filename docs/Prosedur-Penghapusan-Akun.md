# Prosedur Penghapusan Akun SiSCA

Prosedur internal untuk memenuhi BR-16. Permintaan pengguna masuk melalui menu Profil di aplikasi dan diteruskan ke WhatsApp Pengurus.

1. Verifikasi NIM pemohon melalui kontak yang tersedia. Jangan meminta atau menyimpan kata sandi.
2. Periksa Booking milik akun. Jangan proses selama masih ada status `pending`, `approved`, `in_use`, atau `awaiting_return`. Selesaikan atau batalkan Booking melalui alur SiSCA yang berlaku terlebih dahulu.
3. Setelah tidak ada Booking aktif, anonimisasi dokumen Booking terkait: ganti `userId` dengan `deleted-account`, ganti `userName` dengan `Akun dihapus`, kosongkan `nim`, dan hapus `purpose`, `rejectReason`, `cancelReason`, serta catatan bebas yang dapat mengidentifikasi pengguna. Jika akun yang dihapus adalah Pengurus, anonimisasi juga referensi UID-nya pada `approvedBy`, `verifiedBy`, dan `issueResolvedBy`.
4. Anonimisasi `activityLogs` yang aktornya akun tersebut: ganti `actorId` dengan `deleted-account`, ganti `actorName` dengan `Akun dihapus`, serta hapus `detail` yang mengandung data pribadi. Pertahankan action, target operasional, dan waktu bila tidak mengidentifikasi orang.
5. Hapus dokumen `users/{uid}` dan pengguna terkait dari Firebase Authentication.
6. Konfirmasi penyelesaian kepada pemohon dan jangan menyimpan NIM atau isi permintaan WhatsApp lebih lama dari yang diperlukan untuk verifikasi serta penyelesaian.

Saat ini pemrosesan dilakukan Pengurus secara manual melalui Firebase Console. Jangan menghapus akun Auth terlebih dahulu: identitas UID masih diperlukan untuk menemukan dan menganonimkan data terkait.

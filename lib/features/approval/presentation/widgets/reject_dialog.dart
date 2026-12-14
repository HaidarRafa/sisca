import 'package:material_ui/material_ui.dart';

import '../../../../core/models/booking_transition.dart';
import '../../../../core/widgets/reason_input_dialog.dart';

/// Menampilkan dialog alasan penolakan; mengembalikan alasan terpangkas atau
/// `null` bila dibatalkan (BR-8: minimal 5 karakter).
Future<String?> showRejectDialog(BuildContext context) {
  return showReasonDialog(
    context,
    title: 'Tolak Booking',
    label: 'Alasan penolakan',
    helper: 'Minimal 5 karakter, akan tampil ke anggota.',
    confirmLabel: 'Tolak',
    validator: rejectReasonError,
  );
}

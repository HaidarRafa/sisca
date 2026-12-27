import 'package:material_ui/material_ui.dart';

import '../../../../core/models/booking_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_chip.dart';

/// Lencana status Booking: warna + ikon + teks (PRD §7, §11).
class BookingStatusChip extends StatelessWidget {
  const BookingStatusChip({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    return StatusChip(
      label: label(status),
      color: color(status),
      icon: icon(status),
    );
  }

  static String label(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return 'Menunggu';
      case BookingStatus.approved:
        return 'Disetujui';
      case BookingStatus.inUse:
        return 'Sedang Dipakai';
      case BookingStatus.awaitingReturn:
        return 'Menunggu Verifikasi';
      case BookingStatus.completed:
        return 'Selesai';
      case BookingStatus.completedWithNotes:
        return 'Selesai dengan Catatan';
      case BookingStatus.rejected:
        return 'Ditolak';
      case BookingStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  static Color color(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return AppColors.statusPending;
      case BookingStatus.approved:
        return AppColors.statusApproved;
      case BookingStatus.inUse:
        return AppColors.statusInUse;
      case BookingStatus.awaitingReturn:
        return AppColors.statusAwaitingReturn;
      case BookingStatus.completed:
        return AppColors.statusCompleted;
      case BookingStatus.completedWithNotes:
        return AppColors.statusWithNotes;
      case BookingStatus.rejected:
        return AppColors.statusRejected;
      case BookingStatus.cancelled:
        return AppColors.statusCancelled;
    }
  }

  static IconData icon(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return Icons.hourglass_top;
      case BookingStatus.approved:
        return Icons.check_circle_outline;
      case BookingStatus.inUse:
        return Icons.play_circle_outline;
      case BookingStatus.awaitingReturn:
        return Icons.fact_check_outlined;
      case BookingStatus.completed:
        return Icons.done_all;
      case BookingStatus.completedWithNotes:
        return Icons.report_problem_outlined;
      case BookingStatus.rejected:
        return Icons.cancel_outlined;
      case BookingStatus.cancelled:
        return Icons.block;
    }
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../core/models/booking_model.dart';
import '../../../../core/utils/booking_rules.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/status_chip.dart';
import 'booking_status_chip.dart';

/// Ringkasan barang untuk kartu Booking: nama pertama + jumlah sisanya.
String bookingItemsSummary(List<BookingItem> items) {
  if (items.isEmpty) {
    return 'Tanpa barang';
  }
  final BookingItem first = items.first;
  if (items.length == 1) {
    return '${first.name} × ${first.qty}';
  }
  return '${first.name} × ${first.qty} +${items.length - 1} lainnya';
}

/// Kartu ringkas satu Booking di daftar "Booking Saya".
class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.booking, required this.onTap});

  final BookingModel booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool late = booking.isLateAt(DateTime.now());
    final bool issue = BookingRules.hasUnresolvedIssue(booking);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  BookingStatusChip(status: booking.status),
                  if (late)
                    StatusChip(
                      label: 'Terlambat',
                      color: theme.colorScheme.error,
                      icon: Icons.schedule,
                    ),
                  if (issue)
                    StatusChip(
                      label: 'Perlu tanggung jawab',
                      color: theme.colorScheme.error,
                      icon: Icons.warning_amber_rounded,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                bookingItemsSummary(booking.items),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              _IconLine(
                icon: Icons.calendar_month_outlined,
                text:
                    '${Formatters.date(booking.borrowDate)} – '
                    '${Formatters.date(booking.returnDate)}',
              ),
              const SizedBox(height: 6),
              _IconLine(
                icon: Icons.notes_outlined,
                text: booking.purpose,
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine({required this.icon, required this.text, this.maxLines = 2});

  final IconData icon;
  final String text;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color secondaryColor = isDark
        ? theme.colorScheme.onSurface.withValues(alpha: 0.78)
        : theme.colorScheme.onSurfaceVariant;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 16, color: secondaryColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: secondaryColor,
              fontWeight: FontWeight.w400,
            ),
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

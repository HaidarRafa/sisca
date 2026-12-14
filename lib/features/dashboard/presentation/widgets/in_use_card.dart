import 'package:material_ui/material_ui.dart';

import '../../../../core/models/booking_model.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../booking/presentation/widgets/booking_card.dart';
import '../../../booking/presentation/widgets/booking_status_chip.dart';

/// Kartu barang yang sedang dipinjam pada Dashboard pengurus (PRD §9, F7).
///
/// Menampilkan siapa peminjamnya, untuk apa, dan berapa lama dipinjam.
class InUseCard extends StatelessWidget {
  const InUseCard({super.key, required this.booking, required this.onTap});

  final BookingModel booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool late = booking.isLateAt(DateTime.now());
    final DateTime? pickedUpAt = booking.pickedUpAt;
    final int durationDays = booking.returnDate
        .difference(booking.borrowDate)
        .inDays;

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
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Icon(
                    Icons.person_outline,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${booking.userName} (${booking.nim})',
                      style: theme.textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                bookingItemsSummary(booking.items),
                style: theme.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              _IconLine(
                icon: Icons.calendar_month,
                text:
                    '${Formatters.date(booking.borrowDate)} – '
                    '${Formatters.date(booking.returnDate)} '
                    '($durationDays hari)',
              ),
              const SizedBox(height: 4),
              _IconLine(
                icon: Icons.delivery_dining_outlined,
                text: pickedUpAt == null
                    ? 'Diambil: —'
                    : 'Diambil: ${Formatters.dateTime(pickedUpAt)}',
              ),
              const SizedBox(height: 4),
              _IconLine(icon: Icons.notes, text: booking.purpose, maxLines: 2),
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

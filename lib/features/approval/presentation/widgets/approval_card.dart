import 'package:material_ui/material_ui.dart';

import '../../../../core/models/booking_model.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../booking/presentation/widgets/booking_card.dart';
import '../../../booking/presentation/widgets/booking_status_chip.dart';

/// Kartu Booking pada antrean Persetujuan pengurus, dengan aksi langsung
/// (PRD §10 F4).
class ApprovalCard extends StatelessWidget {
  const ApprovalCard({
    super.key,
    required this.booking,
    required this.onTap,
    this.onApprove,
    this.onReject,
    this.onPickedUp,
    this.onVerifyReturn,
    this.onResolveIssue,
    this.isBusy = false,
  });

  final BookingModel booking;
  final VoidCallback onTap;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onPickedUp;
  final VoidCallback? onVerifyReturn;
  final VoidCallback? onResolveIssue;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool late = booking.isLateAt(DateTime.now());
    final bool hasActions =
        onApprove != null ||
        onReject != null ||
        onPickedUp != null ||
        onVerifyReturn != null ||
        onResolveIssue != null;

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
                    '${Formatters.date(booking.returnDate)}',
              ),
              const SizedBox(height: 4),
              _IconLine(icon: Icons.notes, text: booking.purpose, maxLines: 2),
              if (hasActions) ...<Widget>[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    if (onApprove != null)
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: isBusy ? null : onApprove,
                          icon: const Icon(Icons.check),
                          label: const Text('Setujui'),
                        ),
                      ),
                    if (onApprove != null && onReject != null)
                      const SizedBox(width: 12),
                    if (onReject != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isBusy ? null : onReject,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: theme.colorScheme.error,
                          ),
                          icon: const Icon(Icons.close),
                          label: const Text('Tolak'),
                        ),
                      ),
                    if (onPickedUp != null)
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: isBusy ? null : onPickedUp,
                          icon: const Icon(Icons.delivery_dining_outlined),
                          label: const Text('Sudah diambil'),
                        ),
                      ),
                    if (onVerifyReturn != null)
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: isBusy ? null : onVerifyReturn,
                          icon: const Icon(Icons.assignment_turned_in_outlined),
                          label: const Text('Verifikasi'),
                        ),
                      ),
                    if (onResolveIssue != null)
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: isBusy ? null : onResolveIssue,
                          icon: const Icon(Icons.verified_outlined),
                          label: const Text('Tandai Selesai'),
                        ),
                      ),
                  ],
                ),
              ],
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

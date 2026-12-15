import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/pengurus_contact.dart';
import '../models/booking_model.dart';
import '../utils/booking_rules.dart';

/// Peringatan tanggung jawab kerusakan/kehilangan pada Booking.
class IssueNoticeCard extends StatelessWidget {
  const IssueNoticeCard({
    super.key,
    required this.booking,
    this.showContact = true,
    this.compact = false,
    this.action,
  });

  final BookingModel booking;
  final bool showContact;
  final bool compact;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool resolved =
        booking.status == BookingStatus.completedWithNotes &&
        booking.hasIssue &&
        booking.issueResolved;
    final bool unresolved = BookingRules.hasUnresolvedIssue(booking);
    if (!resolved && !unresolved) {
      return const SizedBox.shrink();
    }

    final ColorScheme scheme = theme.colorScheme;
    final Color bg = resolved
        ? scheme.secondaryContainer
        : scheme.errorContainer;
    final Color fg = resolved
        ? scheme.onSecondaryContainer
        : scheme.onErrorContainer;
    final String title = resolved
        ? 'Tanggung jawab selesai'
        : 'Perlu tanggung jawab kerusakan/kehilangan';
    final String body = resolved
        ? 'Pengurus sudah memverifikasi penyelesaian tanggung jawab untuk Booking ini.'
        : 'Ada kerusakan atau kehilangan pada barang yang kamu pinjam. '
              'Segera hubungi pengurus untuk konfirmasi dan tanggung jawab. '
              'Setelah diselesaikan, pengurus akan menandai ini selesai.';

    return Card(
      color: bg,
      child: Padding(
        padding: EdgeInsets.all(compact ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  resolved
                      ? Icons.verified_outlined
                      : Icons.warning_amber_rounded,
                  color: fg,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(body, style: theme.textTheme.bodyMedium?.copyWith(color: fg)),
            if (booking.verifierNote != null &&
                booking.verifierNote!.trim().isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                'Catatan pengurus: ',
                style: theme.textTheme.bodyMedium?.copyWith(color: fg),
              ),
            ],
            if (showContact && !resolved) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                'Kontak pengurus',
                style: theme.textTheme.labelLarge?.copyWith(color: fg),
              ),
              const SizedBox(height: 4),
              SelectableText(
                PengurusContact.display,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                PengurusContact.phoneNote,
                style: theme.textTheme.bodySmall?.copyWith(color: fg),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: fg),
                  onPressed: () => _copyContact(context),
                  icon: const Icon(Icons.copy),
                  label: const Text('Salin kontak'),
                ),
              ),
            ],
            if (action != null) ...<Widget>[const SizedBox(height: 8), action!],
          ],
        ),
      ),
    );
  }

  Future<void> _copyContact(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: PengurusContact.display));
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Kontak pengurus disalin.')));
  }
}


import 'package:material_ui/material_ui.dart';

import '../../../../core/models/item_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_chip.dart';

/// Lencana kondisi barang: warna + ikon + teks (PRD §11).
class ConditionChip extends StatelessWidget {
  const ConditionChip({super.key, required this.condition});

  final ItemCondition condition;

  @override
  Widget build(BuildContext context) {
    return StatusChip(
      label: label(condition),
      color: color(condition),
      icon: icon(condition),
    );
  }

  static String label(ItemCondition condition) {
    switch (condition) {
      case ItemCondition.good:
        return 'Baik';
      case ItemCondition.needsRepair:
        return 'Perlu Perbaikan';
      case ItemCondition.broken:
        return 'Rusak';
    }
  }

  static Color color(ItemCondition condition) {
    switch (condition) {
      case ItemCondition.good:
        return AppColors.statusApproved;
      case ItemCondition.needsRepair:
        return AppColors.statusAwaitingReturn;
      case ItemCondition.broken:
        return AppColors.statusRejected;
    }
  }

  static IconData icon(ItemCondition condition) {
    switch (condition) {
      case ItemCondition.good:
        return Icons.check_circle_outline;
      case ItemCondition.needsRepair:
        return Icons.build_outlined;
      case ItemCondition.broken:
        return Icons.cancel_outlined;
    }
  }
}

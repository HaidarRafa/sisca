import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/category_model.dart';
import '../../../core/models/item_model.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/application/auth_providers.dart';
import '../application/inventory_controller.dart';
import '../application/inventory_providers.dart';
import 'widgets/condition_chip.dart';

/// Detail satu barang beserta rincian stok (PRD §10 F2).
class ItemDetailScreen extends ConsumerWidget {
  const ItemDetailScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ItemModel?> itemAsync = ref.watch(itemProvider(itemId));
    final List<CategoryModel> categories =
        ref.watch(categoriesProvider).value ?? const <CategoryModel>[];
    final bool isAdmin =
        ref.watch(authStateProvider).value?.isAdmin ?? false;

    return AppShellScaffold(
      currentRoute: AppRoutes.inventory,
      title: 'Detail Barang',
      child: itemAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stack) => const EmptyState(
          icon: Icons.cloud_off,
          title: 'Gagal memuat barang',
          message: 'Periksa koneksi lalu coba lagi.',
        ),
        data: (ItemModel? item) {
          if (item == null) {
            return const EmptyState(
              icon: Icons.search_off,
              title: 'Barang tidak ditemukan',
            );
          }
          return _DetailBody(
            item: item,
            categoryName: _categoryName(categories, item.categoryId),
            isAdmin: isAdmin,
            onEdit: () => context.push(
              AppRoutes.inventoryManagePath(id: item.id),
            ),
            onDelete: () => _confirmDelete(context, ref, item),
          );
        },
      ),
    );
  }

  String _categoryName(List<CategoryModel> categories, String? id) {
    for (final CategoryModel category in categories) {
      if (category.id == id) {
        return category.name;
      }
    }
    return 'Tanpa kategori';
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    ItemModel item,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Hapus barang?'),
        content: Text('"${item.name}" akan dihapus permanen.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    final bool ok = await ref
        .read(inventoryControllerProvider.notifier)
        .deleteItem(item.id);
    if (!context.mounted) {
      return;
    }
    if (ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Barang dihapus.')));
      context.pop();
    } else {
      final String message =
          ref.read(inventoryControllerProvider).errorMessage ??
          'Gagal menghapus barang.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.item,
    required this.categoryName,
    required this.isAdmin,
    required this.onEdit,
    required this.onDelete,
  });

  final ItemModel item;
  final String categoryName;
  final bool isAdmin;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color secondaryColor = isDark
        ? theme.colorScheme.onSurface.withValues(alpha: 0.78)
        : theme.colorScheme.onSurfaceVariant;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(item.name, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(
          'Kode: ${item.code}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: secondaryColor,
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: ConditionChip(condition: item.condition),
        ),
        const SizedBox(height: 20),
        _InfoRow(label: 'Kategori', value: categoryName),
        _InfoRow(
          label: 'Lokasi',
          value: item.location.isEmpty ? '-' : item.location,
        ),
        const Divider(height: 32),
        Text('Rincian Stok', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        _InfoRow(label: 'Tersedia (di SC)', value: '${item.availableNow}'),
        _InfoRow(label: 'Bisa dipesan', value: '${item.availableToBook}'),
        _InfoRow(label: 'Sedang dipinjam', value: '${item.borrowedQty}'),
        _InfoRow(label: 'Dipesan', value: '${item.reservedQty}'),
        _InfoRow(label: 'Rusak', value: '${item.brokenQty}'),
        _InfoRow(label: 'Total', value: '${item.totalQty}'),
        if (isAdmin) ...<Widget>[
          const SizedBox(height: 24),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Ubah'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: theme.colorScheme.error,
            ),
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Hapus'),
          ),
        ],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color secondaryColor = isDark
        ? theme.colorScheme.onSurface.withValues(alpha: 0.78)
        : theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: secondaryColor,
              ),
            ),
          ),
          Text(value, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

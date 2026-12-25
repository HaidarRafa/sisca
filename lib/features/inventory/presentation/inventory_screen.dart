import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/category_model.dart';
import '../../../core/models/item_model.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton.dart';
import '../../auth/application/auth_providers.dart';
import '../application/inventory_providers.dart';
import 'widgets/condition_chip.dart';
import 'widgets/item_card.dart';

/// Daftar inventaris: cari nama/kode, filter kategori & kondisi (PRD §10 F2).
class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _categoryId;
  ItemCondition? _condition;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ItemModel> _applyFilters(List<ItemModel> items) {
    final String query = _query.trim().toLowerCase();
    return items.where((ItemModel item) {
      final bool matchesQuery =
          query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.code.toLowerCase().contains(query);
      final bool matchesCategory =
          _categoryId == null || item.categoryId == _categoryId;
      final bool matchesCondition =
          _condition == null || item.condition == _condition;
      return matchesQuery && matchesCategory && matchesCondition;
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<ItemModel>> itemsAsync = ref.watch(itemsProvider);
    final List<CategoryModel> categories =
        ref.watch(categoriesProvider).value ?? const <CategoryModel>[];
    final bool isAdmin =
        ref.watch(authStateProvider).value?.isAdmin ?? false;

    return AppShellScaffold(
      currentRoute: AppRoutes.inventory,
      title: 'Inventaris',
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              tooltip: 'Tambah barang',
              onPressed: () => context.push(AppRoutes.inventoryManage),
              child: const Icon(Icons.add),
            )
          : null,
      child: Column(
        children: <Widget>[
          _buildFilters(categories),
          Expanded(child: _buildList(itemsAsync)),
        ],
      ),
    );
  }

  Widget _buildFilters(List<CategoryModel> categories) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'Cari nama atau kode',
              prefixIcon: Icon(Icons.search),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            onChanged: (String value) => setState(() => _query = value),
          ),
          const SizedBox(height: 12),
          InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Kategori',
              prefixIcon: Icon(Icons.category_outlined),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                isExpanded: true,
                value: _categoryId,
                hint: const Text('Semua kategori'),
                items: <DropdownMenuItem<String?>>[
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Semua kategori'),
                  ),
                  for (final CategoryModel category in categories)
                    DropdownMenuItem<String?>(
                      value: category.id,
                      child: Text(category.name),
                    ),
                ],
                onChanged: (String? value) =>
                    setState(() => _categoryId = value),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                ChoiceChip(
                  label: const Text('Semua kondisi'),
                  selected: _condition == null,
                  onSelected: (_) => setState(() => _condition = null),
                ),
                const SizedBox(width: 8),
                for (final ItemCondition condition in ItemCondition.values) ...<Widget>[
                  ChoiceChip(
                    label: Text(ConditionChip.label(condition)),
                    selected: _condition == condition,
                    onSelected: (_) => setState(() => _condition = condition),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(AsyncValue<List<ItemModel>> itemsAsync) {
    return itemsAsync.when(
      loading: () => ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 6,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(height: 12),
        itemBuilder: (BuildContext context, int index) =>
            const SkeletonBox(height: 84),
      ),
      error: (Object error, StackTrace stack) => const EmptyState(
        icon: Icons.cloud_off,
        title: 'Gagal memuat inventaris',
        message: 'Periksa koneksi lalu coba lagi.',
      ),
      data: (List<ItemModel> items) {
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Belum ada barang',
            message: 'Barang akan tampil di sini setelah ditambahkan pengurus.',
          );
        }
        final List<ItemModel> filtered = _applyFilters(items);
        if (filtered.isEmpty) {
          return const EmptyState(
            icon: Icons.search_off,
            title: 'Tidak ada barang yang cocok',
            message: 'Ubah kata kunci atau filter.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: filtered.length,
          separatorBuilder: (BuildContext context, int index) =>
              const SizedBox(height: 12),
          itemBuilder: (BuildContext context, int index) {
            final ItemModel item = filtered[index];
            return ItemCard(
              item: item,
              onTap: () =>
                  context.push(AppRoutes.inventoryDetailPath(item.id)),
            );
          },
        );
      },
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/category_model.dart';
import '../../../core/models/item_model.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/inventory_controller.dart';
import '../application/inventory_providers.dart';
import 'widgets/condition_chip.dart';

/// Kelola barang (tambah/ubah) dan kategori (PRD §10 F2, pengurus).
class InventoryManageScreen extends ConsumerWidget {
  const InventoryManageScreen({super.key, this.itemId});

  final String? itemId;

  bool get _isEditing => itemId != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppShellScaffold(
      currentRoute: AppRoutes.inventory,
      title: _isEditing ? 'Ubah Barang' : 'Tambah Barang',
      child: _isEditing ? _buildEdit(ref) : const _ItemForm(initial: null),
    );
  }

  Widget _buildEdit(WidgetRef ref) {
    final AsyncValue<ItemModel?> itemAsync = ref.watch(itemProvider(itemId!));
    return itemAsync.when(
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
        return _ItemForm(initial: item);
      },
    );
  }
}

class _ItemForm extends ConsumerStatefulWidget {
  const _ItemForm({required this.initial});

  final ItemModel? initial;

  @override
  ConsumerState<_ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends ConsumerState<_ItemForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _code;
  late final TextEditingController _location;
  late final TextEditingController _total;
  late final TextEditingController _broken;
  String? _categoryId;
  ItemCondition _condition = ItemCondition.good;

  bool get _isEditing => widget.initial != null;

  int get _borrowed => widget.initial?.borrowedQty ?? 0;

  @override
  void initState() {
    super.initState();
    final ItemModel? item = widget.initial;
    _name = TextEditingController(text: item?.name ?? '');
    _code = TextEditingController(text: item?.code ?? '');
    _location = TextEditingController(text: item?.location ?? '');
    _total = TextEditingController(text: '${item?.totalQty ?? 0}');
    _broken = TextEditingController(text: '${item?.brokenQty ?? 0}');
    _categoryId = item?.categoryId;
    _condition = item?.condition ?? ItemCondition.good;
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _location.dispose();
    _total.dispose();
    _broken.dispose();
    super.dispose();
  }

  String? _validateQty(String? value, String label) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return '$label wajib diisi.';
    }
    final int? parsed = int.tryParse(text);
    if (parsed == null) {
      return '$label harus berupa angka.';
    }
    if (parsed < 0) {
      return '$label tidak boleh negatif.';
    }
    return null;
  }

  String? _validateTotal(String? value) {
    final String? base = _validateQty(value, 'Jumlah total');
    if (base != null) {
      return base;
    }
    final int total = int.parse(value!.trim());
    final int broken = int.tryParse(_broken.text.trim()) ?? 0;
    if (!isValidItemQuantity(
      total: total,
      borrowed: _borrowed,
      broken: broken,
    )) {
      return 'Total minimal ${_borrowed + broken} (dipinjam + rusak).';
    }
    return null;
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final ItemModel item = ItemModel(
      id: widget.initial?.id ?? '',
      name: _name.text.trim(),
      code: _code.text.trim(),
      categoryId: _categoryId,
      photoUrl: widget.initial?.photoUrl,
      location: _location.text.trim(),
      totalQty: int.parse(_total.text.trim()),
      borrowedQty: widget.initial?.borrowedQty ?? 0,
      reservedQty: widget.initial?.reservedQty ?? 0,
      brokenQty: int.parse(_broken.text.trim()),
      condition: _condition,
    );

    final bool ok = await ref
        .read(inventoryControllerProvider.notifier)
        .saveItem(item, isNew: !_isEditing);
    if (!mounted) {
      return;
    }
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'Barang diperbarui.' : 'Barang ditambahkan.',
          ),
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<CategoryModel> categories =
        ref.watch(categoriesProvider).value ?? const <CategoryModel>[];
    final InventoryActionState action = ref.watch(inventoryControllerProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                controller: _name,
                enabled: !action.isLoading,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama barang',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                validator: (String? v) => (v == null || v.trim().isEmpty)
                    ? 'Nama barang wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _code,
                enabled: !action.isLoading,
                decoration: const InputDecoration(
                  labelText: 'Kode barang',
                  helperText: 'Harus unik, mis. ELK-01.',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                validator: (String? v) => (v == null || v.trim().isEmpty)
                    ? 'Kode barang wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 12),
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String?>(
                    isExpanded: true,
                    value: _categoryId,
                    hint: const Text('Tanpa kategori'),
                    items: <DropdownMenuItem<String?>>[
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Tanpa kategori'),
                      ),
                      for (final CategoryModel category in categories)
                        DropdownMenuItem<String?>(
                          value: category.id,
                          child: Text(category.name),
                        ),
                    ],
                    onChanged: action.isLoading
                        ? null
                        : (String? value) =>
                              setState(() => _categoryId = value),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _location,
                enabled: !action.isLoading,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Lokasi penyimpanan',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _total,
                      enabled: !action.isLoading,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah total',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: _validateTotal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _broken,
                      enabled: !action.isLoading,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah rusak',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (String? v) => _validateQty(v, 'Jumlah rusak'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Kondisi',
                  border: OutlineInputBorder(),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<ItemCondition>(
                    isExpanded: true,
                    value: _condition,
                    items: <DropdownMenuItem<ItemCondition>>[
                      for (final ItemCondition condition
                          in ItemCondition.values)
                        DropdownMenuItem<ItemCondition>(
                          value: condition,
                          child: Text(ConditionChip.label(condition)),
                        ),
                    ],
                    onChanged: action.isLoading
                        ? null
                        : (ItemCondition? value) {
                            if (value != null) {
                              setState(() => _condition = value);
                            }
                          },
                  ),
                ),
              ),
              if (_isEditing) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  'Sedang dipinjam: $_borrowed · Dipesan: '
                  '${widget.initial?.reservedQty ?? 0}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (action.errorMessage != null) ...<Widget>[
                const SizedBox(height: 12),
                Text(
                  action.errorMessage!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: action.isLoading ? null : _save,
                child: action.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Simpan'),
              ),
            ],
          ),
        ),
        const Divider(height: 40),
        const _CategoryManager(),
      ],
    );
  }
}

/// Pengelolaan kategori: tambah, ubah, hapus (pengurus).
class _CategoryManager extends ConsumerWidget {
  const _CategoryManager();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final List<CategoryModel> categories =
        ref.watch(categoriesProvider).value ?? const <CategoryModel>[];
    final InventoryActionState action = ref.watch(inventoryControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text('Kategori', style: theme.textTheme.titleMedium),
            ),
            TextButton.icon(
              onPressed: action.isLoading
                  ? null
                  : () => _addCategory(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
            ),
          ],
        ),
        if (categories.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Belum ada kategori.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final CategoryModel category in categories)
            Row(
              children: <Widget>[
                Expanded(child: Text(category.name)),
                IconButton(
                  tooltip: 'Ubah kategori',
                  onPressed: action.isLoading
                      ? null
                      : () => _renameCategory(context, ref, category),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Hapus kategori',
                  onPressed: action.isLoading
                      ? null
                      : () => _deleteCategory(context, ref, category),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
      ],
    );
  }

  Future<void> _addCategory(BuildContext context, WidgetRef ref) async {
    final String? name = await _promptName(context, title: 'Tambah kategori');
    if (name == null || name.trim().isEmpty) {
      return;
    }
    final bool ok = await ref
        .read(inventoryControllerProvider.notifier)
        .createCategory(name.trim());
    if (!context.mounted) {
      return;
    }
    _snack(
      context,
      ok
          ? 'Kategori ditambahkan.'
          : ref.read(inventoryControllerProvider).errorMessage ??
                'Gagal menambah kategori.',
    );
  }

  Future<void> _renameCategory(
    BuildContext context,
    WidgetRef ref,
    CategoryModel category,
  ) async {
    final String? name = await _promptName(
      context,
      title: 'Ubah kategori',
      initial: category.name,
    );
    if (name == null || name.trim().isEmpty) {
      return;
    }
    final bool ok = await ref
        .read(inventoryControllerProvider.notifier)
        .renameCategory(category.id, name.trim());
    if (!context.mounted) {
      return;
    }
    _snack(
      context,
      ok
          ? 'Kategori diperbarui.'
          : ref.read(inventoryControllerProvider).errorMessage ??
                'Gagal mengubah kategori.',
    );
  }

  Future<void> _deleteCategory(
    BuildContext context,
    WidgetRef ref,
    CategoryModel category,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Hapus kategori?'),
        content: Text('Kategori "${category.name}" akan dihapus.'),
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
        .deleteCategory(category.id);
    if (!context.mounted) {
      return;
    }
    if (ok) {
      _snack(context, 'Kategori dihapus.');
    } else {
      final String message =
          ref.read(inventoryControllerProvider).errorMessage ??
          'Gagal menghapus kategori.';
      _snack(context, message);
    }
  }

  Future<String?> _promptName(
    BuildContext context, {
    required String title,
    String initial = '',
  }) {
    return showDialog<String>(
      context: context,
      builder: (BuildContext ctx) =>
          _CategoryNameDialog(title: title, initial: initial),
    );
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Dialog nama kategori yang memiliki controller sendiri.
class _CategoryNameDialog extends StatefulWidget {
  const _CategoryNameDialog({required this.title, this.initial = ''});

  final String title;
  final String initial;

  @override
  State<_CategoryNameDialog> createState() => _CategoryNameDialogState();
}

class _CategoryNameDialogState extends State<_CategoryNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Nama kategori',
          border: OutlineInputBorder(),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

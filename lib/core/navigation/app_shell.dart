import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/application/auth_providers.dart';
import '../models/user_model.dart';
import '../router/routes.dart';
import '../theme/theme_provider.dart';

/// Kerangka layar dengan bottom navigation sesuai role (PRD §9, §10 HCI).
///
/// Tab anggota: Beranda, Inventaris, Booking Saya, Profil.
/// Tab pengurus: Dashboard, Persetujuan, Inventaris, Riwayat, Profil.
class AppShellScaffold extends ConsumerWidget {
  const AppShellScaffold({
    super.key,
    required this.currentRoute,
    required this.title,
    required this.child,
    this.floatingActionButton,
    this.actions,
  });

  final String currentRoute;
  final String title;
  final Widget child;
  final Widget? floatingActionButton;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final UserModel? user = ref.watch(authStateProvider).value;
    final List<Widget> effectiveActions = actions ??
        ((currentRoute == AppRoutes.home || currentRoute == AppRoutes.dashboard)
            ? <Widget>[_ThemeIconButton()]
            : const <Widget>[]);

    // Saat profil belum tersedia (mis. memuat), tampilkan isi tanpa navigasi.
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(title), actions: effectiveActions),
        body: child,
        floatingActionButton: floatingActionButton,
      );
    }

    final List<_NavItem> items = user.isAdmin ? _adminItems : _memberItems;
    final int found = items.indexWhere(
      (_NavItem item) => item.route == currentRoute,
    );
    final int selectedIndex = found < 0 ? 0 : found;

    return Scaffold(
      appBar: AppBar(title: Text(title), actions: effectiveActions),
      body: child,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (int index) => context.go(items[index].route),
        destinations: <Widget>[
          for (final _NavItem item in items)
            NavigationDestination(icon: Icon(item.icon), label: item.label),
        ],
      ),
    );
  }
}

class _ThemeIconButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final IconData icon =
        isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined;
    final String tooltip = isDark ? 'Mode Terang' : 'Mode Gelap';

    return IconButton(
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed:
          () => ref.read(themeModeProvider.notifier).toggleTheme(context),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.route,
    required this.label,
    required this.icon,
  });

  final String route;
  final String label;
  final IconData icon;
}

const List<_NavItem> _memberItems = <_NavItem>[
  _NavItem(route: AppRoutes.home, label: 'Beranda', icon: Icons.home),
  _NavItem(
    route: AppRoutes.inventory,
    label: 'Inventaris',
    icon: Icons.inventory_2,
  ),
  _NavItem(route: AppRoutes.bookings, label: 'Riwayat', icon: Icons.history),
  _NavItem(route: AppRoutes.profile, label: 'Profil', icon: Icons.person),
];

const List<_NavItem> _adminItems = <_NavItem>[
  _NavItem(
    route: AppRoutes.dashboard,
    label: 'Dashboard',
    icon: Icons.dashboard,
  ),
  _NavItem(
    route: AppRoutes.approvals,
    label: 'Persetujuan',
    icon: Icons.fact_check,
  ),
  _NavItem(
    route: AppRoutes.inventory,
    label: 'Inventaris',
    icon: Icons.inventory_2,
  ),
  _NavItem(route: AppRoutes.history, label: 'Riwayat', icon: Icons.history),
  _NavItem(route: AppRoutes.profile, label: 'Profil', icon: Icons.person),
];


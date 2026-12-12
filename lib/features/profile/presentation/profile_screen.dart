import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/user_model.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/application/auth_providers.dart';

/// Profil pengguna dan tombol keluar (PRD §9, F1).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final UserModel? user = ref.watch(authStateProvider).value;
    final bool isLoading = ref.watch(authControllerProvider).isLoading;

    return AppShellScaffold(
      currentRoute: AppRoutes.profile,
      title: 'Profil',
      child: user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: <Widget>[
                const SizedBox(height: 8),
                CircleAvatar(
                  radius: 40,
                  child: Text(
                    _initial(user.name),
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user.name,
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'NIM ${user.nim}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Center(
                  child: Chip(
                    label: Text(user.isAdmin ? 'Pengurus' : 'Anggota'),
                    avatar: Icon(
                      user.isAdmin ? Icons.shield_outlined : Icons.person_outline,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: isLoading
                      ? null
                      : () => ref
                            .read(authControllerProvider.notifier)
                            .signOut(),
                  icon: const Icon(Icons.logout),
                  label: const Text('Keluar'),
                ),
              ],
            ),
    );
  }

  String _initial(String name) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return '?';
    }
    return trimmed.substring(0, 1).toUpperCase();
  }
}

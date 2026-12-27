import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/user_model.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/platform/external_link_launcher.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme_provider.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/application/auth_providers.dart';
import 'privacy_policy_screen.dart';

/// Profil pengguna dan tombol keluar (PRD §9, F1).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final UserModel? user = ref.watch(authStateProvider).value;
    final bool isLoading = ref.watch(authControllerProvider).isLoading;
    final ThemeMode themeMode = ref.watch(themeModeProvider);

    return AppShellScaffold(
      currentRoute: AppRoutes.profile,
      title: 'Profil',
      child: user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              children: <Widget>[
                const SizedBox(height: 8),
                CircleAvatar(
                  radius: 40,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.onPrimaryContainer,
                  child: Text(
                    _initial(user.name),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user.name,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'NIM ${user.nim}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark
                        ? theme.colorScheme.onSurface.withValues(alpha: 0.78)
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Center(
                  child: Chip(
                    label: Text(user.isAdmin ? 'Pengurus' : 'Anggota'),
                    avatar: Icon(
                      user.isAdmin
                          ? Icons.shield_outlined
                          : Icons.person_outline,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Tampilan Aplikasi',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Mode Gelap'),
                          subtitle: Text(
                            themeMode == ThemeMode.system
                                ? 'Mengikuti preferensi sistem'
                                : (themeMode == ThemeMode.dark
                                      ? 'Aktif'
                                      : 'Nonaktif'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? theme.colorScheme.onSurface.withValues(
                                      alpha: 0.75,
                                    )
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          value:
                              themeMode == ThemeMode.dark ||
                              (themeMode == ThemeMode.system &&
                                  MediaQuery.platformBrightnessOf(context) ==
                                      Brightness.dark),
                          onChanged: (bool enable) {
                            ref
                                .read(themeModeProvider.notifier)
                                .setThemeMode(
                                  enable ? ThemeMode.dark : ThemeMode.light,
                                );
                          },
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<ThemeMode>(
                            selected: <ThemeMode>{themeMode},
                            onSelectionChanged: (Set<ThemeMode> selection) {
                              if (selection.isNotEmpty) {
                                ref
                                    .read(themeModeProvider.notifier)
                                    .setThemeMode(selection.first);
                              }
                            },
                            segments: const <ButtonSegment<ThemeMode>>[
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.system,
                                icon: Icon(Icons.brightness_auto, size: 18),
                                label: Text('Sistem'),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.light,
                                icon: Icon(Icons.light_mode, size: 18),
                                label: Text('Terang'),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.dark,
                                icon: Icon(Icons.dark_mode, size: 18),
                                label: Text('Gelap'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Column(
                    children: <Widget>[
                      ListTile(
                        leading: const Icon(Icons.privacy_tip_outlined),
                        title: const Text('Kebijakan Privasi'),
                        subtitle: const Text('Data akun, Booking, dan privasi'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const PrivacyPolicyScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.person_remove_outlined,
                          color: theme.colorScheme.error,
                        ),
                        title: const Text('Minta penghapusan akun'),
                        subtitle: const Text(
                          'Hubungi Pengurus melalui WhatsApp',
                        ),
                        trailing: const Icon(Icons.open_in_new),
                        onTap: () => _requestAccountDeletion(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: theme.colorScheme.error,
                    side: BorderSide(
                      color: theme.colorScheme.error.withValues(
                        alpha: isDark ? 0.75 : 0.50,
                      ),
                    ),
                  ),
                  onPressed: isLoading
                      ? null
                      : () => _confirmSignOut(context, ref),
                  icon: const Icon(Icons.logout),
                  label: const Text('Keluar'),
                ),
                const SizedBox(height: 16),
              ],
            ),
    );
  }

  Future<void> _requestAccountDeletion(BuildContext context) async {
    final Uri requestUri = Uri.https(
      'wa.me',
      '/6285775515180',
      <String, String>{
        'text':
            'Halo Pengurus SiSCA, saya ingin meminta penghapusan akun SiSCA. '
            'NIM: ',
      },
    );
    try {
      await ExternalLinkLauncher.open(requestUri);
    } on PlatformException {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'WhatsApp tidak dapat dibuka. Hubungi Pengurus melalui '
            '0857-7551-5180.',
          ),
        ),
      );
    }
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) {
        final ThemeData theme = Theme.of(ctx);

        return AlertDialog(
          title: const Text('Keluar Akun?'),
          content: const Text(
            'Anda harus masuk kembali dengan NIM dan kata sandi untuk menggunakan SiSCA.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }

  String _initial(String name) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return '?';
    }
    return trimmed.substring(0, 1).toUpperCase();
  }
}

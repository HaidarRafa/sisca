import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/routes.dart';
import '../../../core/utils/validators.dart';
import '../application/auth_controller.dart';
import 'widgets/auth_doodle_background.dart';

/// Layar registrasi dengan kode undangan (PRD §10 F1).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _inviteController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  final FocusNode _nimFocus = FocusNode();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _inviteFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(authControllerProvider.notifier).clearError();
      }
    });
  }

  @override
  void dispose() {
    _nimController.dispose();
    _nameController.dispose();
    _inviteController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _nimFocus.dispose();
    _nameFocus.dispose();
    _inviteFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) {
      _focusFirstInvalid();
      return;
    }
    await ref
        .read(authControllerProvider.notifier)
        .register(
          nim: _nimController.text,
          name: _nameController.text,
          inviteCode: _inviteController.text,
          password: _passwordController.text,
        );
  }

  void _focusFirstInvalid() {
    if (Validators.nim(_nimController.text) != null) {
      _nimFocus.requestFocus();
      return;
    }
    if (Validators.requiredField(_nameController.text, label: 'Nama lengkap') !=
        null) {
      _nameFocus.requestFocus();
      return;
    }
    if (Validators.requiredField(
          _inviteController.text,
          label: 'Kode undangan',
        ) !=
        null) {
      _inviteFocus.requestFocus();
      return;
    }
    if (Validators.password(_passwordController.text) != null) {
      _passwordFocus.requestFocus();
      return;
    }
    _confirmFocus.requestFocus();
  }

  void _clearError() {
    ref.read(authControllerProvider.notifier).clearError();
  }

  String? _validateName(String? value) =>
      Validators.requiredField(value, label: 'Nama lengkap');

  String? _validateInvite(String? value) =>
      Validators.requiredField(value, label: 'Kode undangan');

  String? _validateConfirm(String? value) =>
      Validators.confirmPassword(value, _passwordController.text);

  @override
  Widget build(BuildContext context) {
    final AuthFormState formState = ref.watch(authControllerProvider);
    final bool isLoading = formState.isLoading;

    return AuthDoodleBackground(
      builder: (BuildContext context) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme colors = theme.colorScheme;

        return Scaffold(
          backgroundColor: Colors.transparent,
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: AutofillGroup(
                    child: Form(
                      key: _formKey,
                      autovalidateMode: _submitted
                          ? AutovalidateMode.onUserInteraction
                          : AutovalidateMode.disabled,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            'Daftar Akun',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Pakai kode undangan dari pengurus.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 28),
                          TextFormField(
                            controller: _nimController,
                            focusNode: _nimFocus,
                            enabled: !isLoading,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            autofillHints: const <String>[
                              AutofillHints.username,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'NIM',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                            validator: Validators.nim,
                            onChanged: (_) => _clearError(),
                            onFieldSubmitted: (_) => _nameFocus.requestFocus(),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nameController,
                            focusNode: _nameFocus,
                            enabled: !isLoading,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            autofillHints: const <String>[AutofillHints.name],
                            decoration: const InputDecoration(
                              labelText: 'Nama lengkap',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: _validateName,
                            onChanged: (_) => _clearError(),
                            onFieldSubmitted: (_) =>
                                _inviteFocus.requestFocus(),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _inviteController,
                            focusNode: _inviteFocus,
                            enabled: !isLoading,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Kode undangan',
                              helperText: 'Minta kode undangan ke pengurus.',
                              prefixIcon: Icon(Icons.vpn_key_outlined),
                            ),
                            validator: _validateInvite,
                            onChanged: (_) => _clearError(),
                            onFieldSubmitted: (_) =>
                                _passwordFocus.requestFocus(),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _passwordController,
                            focusNode: _passwordFocus,
                            enabled: !isLoading,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.next,
                            autofillHints: const <String>[
                              AutofillHints.newPassword,
                            ],
                            decoration: InputDecoration(
                              labelText: 'Kata sandi',
                              helperText: 'Minimal 6 karakter.',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  foregroundColor: colors.onSurfaceVariant,
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(40, 40),
                                ),
                                tooltip: _obscurePassword
                                    ? 'Tampilkan kata sandi'
                                    : 'Sembunyikan kata sandi',
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                ),
                                onPressed: isLoading
                                    ? null
                                    : () => setState(
                                        () => _obscurePassword =
                                            !_obscurePassword,
                                      ),
                              ),
                            ),
                            validator: Validators.password,
                            onChanged: (_) => _clearError(),
                            onFieldSubmitted: (_) =>
                                _confirmFocus.requestFocus(),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _confirmController,
                            focusNode: _confirmFocus,
                            enabled: !isLoading,
                            obscureText: _obscureConfirm,
                            textInputAction: TextInputAction.done,
                            autofillHints: const <String>[
                              AutofillHints.newPassword,
                            ],
                            decoration: InputDecoration(
                              labelText: 'Konfirmasi kata sandi',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  foregroundColor: colors.onSurfaceVariant,
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(40, 40),
                                ),
                                tooltip: _obscureConfirm
                                    ? 'Tampilkan kata sandi'
                                    : 'Sembunyikan kata sandi',
                                icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                ),
                                onPressed: isLoading
                                    ? null
                                    : () => setState(
                                        () =>
                                            _obscureConfirm = !_obscureConfirm,
                                      ),
                              ),
                            ),
                            validator: _validateConfirm,
                            onChanged: (_) => _clearError(),
                            onFieldSubmitted: (_) => _submit(),
                          ),
                          if (formState.errorMessage != null) ...<Widget>[
                            const SizedBox(height: 16),
                            _ErrorBox(message: formState.errorMessage!),
                          ],
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: isLoading ? null : _submit,
                            child: isLoading
                                ? SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: colors.onSurface,
                                    ),
                                  )
                                : const Text('Daftar'),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: TextButton(
                              onPressed: isLoading
                                  ? null
                                  : () => context.go(AppRoutes.login),
                              child: Text(
                                'Sudah punya akun? Masuk',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.error.withValues(alpha: 0.35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(Icons.error_outline, size: 20, color: colors.onErrorContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onErrorContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


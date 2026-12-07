import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/network/api_exception.dart';
import '../../../design_system/components/sheet_components.dart';
import '../../../design_system/components/sure_button.dart';
import '../../../design_system/components/sure_text_field.dart';
import '../../../design_system/theme/app_theme.dart';
import '../../../design_system/tokens/sure_metrics.dart';
import '../../../design_system/tokens/sure_typography.dart';
import '../data/auth_repository.dart';
import 'auth_providers.dart';

/// Asks for the member's PIN before an action that spends or moves points
/// (claim a reward, transfer, top up). True once the PIN is right.
///
/// The API has no PIN check of its own on those calls, so the PIN is
/// checked with `POST auth/login` (phone + PIN): the server decides, a
/// wrong PIN gets its usual error and rate limit, and the fresh tokens it
/// returns replace the current ones.
Future<bool> confirmWithPin(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
}) async =>
    await showSureSheet<bool>(
      context,
      title: title,
      builder: (_) => _PinConfirm(message: message, confirmLabel: confirmLabel),
    ) ??
    false;

class _PinConfirm extends ConsumerStatefulWidget {
  const _PinConfirm({required this.message, required this.confirmLabel});

  final String message;
  final String confirmLabel;

  @override
  ConsumerState<_PinConfirm> createState() => _PinConfirmState();
}

class _PinConfirmState extends ConsumerState<_PinConfirm> {
  final _pin = TextEditingController();
  bool _checking = false;
  String? _error;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_pin.text.isEmpty || _checking) return;
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      // Restored from the keychain at launch: wait if it's still loading.
      final session = await ref.read(sessionProvider.future);
      final phone = session is SignedIn ? session.member?.phone : null;
      if (phone == null) {
        if (mounted) setState(() => _error = 'Sign in again to continue.');
        return;
      }
      final tokens = await ref
          .read(authRepositoryProvider)
          .login(phone: phone, password: _pin.text);
      await ref.read(sessionProvider.notifier).reauthenticated(tokens);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      _pin.clear();
      setState(
        () => _error = e.code == 'isure.password_wrong'
            ? "That PIN isn't right. Try again."
            : e.userMessage,
      );
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: c.primaryFaded,
                shape: BoxShape.circle,
              ),
              child: Icon(
                LucideIcons.shieldCheck,
                size: 20,
                color: c.primaryInk,
              ),
            ),
            const SizedBox(width: SureSpace.x3),
            Expanded(
              child: Text(
                widget.message,
                style: SureText.body3().copyWith(color: c.inkFaded),
              ),
            ),
          ],
        ),
        const SizedBox(height: SureSpace.x5),
        const FieldLabel('PIN'),
        const SizedBox(height: 10),
        SureTextField(
          large: true,
          controller: _pin,
          autofocus: true,
          enabled: !_checking,
          obscureText: true,
          error: _error != null,
          startIcon: LucideIcons.lock,
          placeholder: 'Enter your PIN',
          semanticLabel: 'PIN',
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() => _error = null),
          onSubmitted: (_) => _submit(),
        ),
        if (_error != null) ...[const SizedBox(height: 10), FieldError(_error)],
        const SizedBox(height: SureSpace.x5),
        SureButton(
          label: widget.confirmLabel,
          loading: _checking,
          onPressed: _pin.text.isEmpty ? null : _submit,
        ),
      ],
    );
  }
}

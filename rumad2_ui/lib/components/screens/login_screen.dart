import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../provider/credentials.dart';
import '../../provider/session.dart';
import '../../src/rust/api/mirror_types.dart';
import '../../src/rust/api/session.dart';
import '../layout.dart';
import '_actions.dart';

/// Faithful port of Solid's Login.tsx:
/// - ID number is live-formatted as "xxx-xx-xxxx" on every keystroke
/// - Access code + SSN last 4 are masked numeric inputs
/// - Birth date is a date picker, sent as MMDDYYYY
/// - Fields are hardcoded (remote labels arrive mangled over the wire)
class LoginScreenView extends ConsumerStatefulWidget {
  const LoginScreenView({super.key, required this.screen});

  final LoginScreen screen;

  @override
  ConsumerState<LoginScreenView> createState() => _LoginScreenViewState();
}

class _LoginScreenViewState extends ConsumerState<LoginScreenView> {
  final _idNumber = TextEditingController();
  final _accessCode = TextEditingController();
  final _ssnLast4 = TextEditingController();
  DateTime? _birthDate;

  @override
  void dispose() {
    _idNumber.dispose();
    _accessCode.dispose();
    _ssnLast4.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final busy = ref.watch(rumadBusyProvider);
    final twoCol = MediaQuery.sizeOf(context).width >= Breakpoint.md;

    final fields = [
      _idNumberField(context),
      _maskedField(
        label: l10n.loginFieldsAccessCodeLabel,
        hint: l10n.loginFieldsAccessCodeHint,
        controller: _accessCode,
      ),
      _maskedField(
        label: l10n.loginFieldsSsnLast4Label,
        hint: l10n.loginFieldsSsnLast4Hint,
        controller: _ssnLast4,
      ),
      _birthDateField(context),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(l10n.authTitle, style: text.titleLarge),
        const SizedBox(height: Spacing.md),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ContentWidth.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (twoCol)
                  _grid(fields)
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, w) in fields.indexed) ...[
                        if (i > 0) const SizedBox(height: Spacing.sm),
                        w,
                      ],
                    ],
                  ),
                const SizedBox(height: Spacing.md),
                Text(
                  l10n.loginPrivacyNotice,
                  style: text.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: Spacing.sm),
                Center(
                  child: FilledButton.icon(
                    onPressed: busy ? null : _submit,
                    icon: const Icon(LucideIcons.logIn),
                    label: Text(l10n.login),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _grid(List<Widget> fields) {
    final rows = <Widget>[];
    for (var i = 0; i < fields.length; i += 2) {
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: fields[i]),
            const SizedBox(width: Spacing.sm),
            Expanded(
              child: i + 1 < fields.length ? fields[i + 1] : const SizedBox(),
            ),
          ],
        ),
      );
      if (i + 2 < fields.length) rows.add(const SizedBox(height: Spacing.sm));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  Widget _idNumberField(BuildContext context) {
    final l10n = context.l10n;
    return TextField(
      controller: _idNumber,
      decoration: InputDecoration(
        labelText: l10n.loginFieldsIdNumberLabel,
        hintText: l10n.loginFieldsIdNumberHint,
        border: const OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [_IdNumberFormatter()],
      textInputAction: TextInputAction.next,
    );
  }

  Widget _maskedField({
    required String label,
    required String hint,
    required TextEditingController controller,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
      obscureText: true,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      textInputAction: TextInputAction.next,
    );
  }

  Widget _birthDateField(BuildContext context) {
    final l10n = context.l10n;
    final display = _birthDate == null
        ? ''
        : '${_birthDate!.year.toString().padLeft(4, '0')}-'
              '${_birthDate!.month.toString().padLeft(2, '0')}-'
              '${_birthDate!.day.toString().padLeft(2, '0')}';
    return InkWell(
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          firstDate: DateTime(now.year - 100),
          lastDate: now,
          initialDate: _birthDate ?? DateTime(now.year - 20),
        );
        if (picked != null) setState(() => _birthDate = picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText:
              '${l10n.loginFieldsBirthDateLabel}'
              ' (${l10n.loginFieldsBirthDateHint})',
          border: const OutlineInputBorder(),
        ),
        child: Text(display),
      ),
    );
  }

  Future<void> _submit() async {
    final idDigits = _idNumber.text.replaceAll(RegExp(r'\D'), '');
    final birth = _birthDate;
    final birthMmddyyyy = birth == null
        ? ''
        : '${birth.month.toString().padLeft(2, '0')}'
              '${birth.day.toString().padLeft(2, '0')}'
              '${birth.year.toString().padLeft(4, '0')}';
    final credentials = Credentials(
      idNumber: idDigits,
      accessCode: _accessCode.text,
      ssnLast4: _ssnLast4.text,
      birthDate: birthMmddyyyy,
    );
    final savedCredentials = ref.read(studentCredentialsProvider.notifier);
    savedCredentials.save(credentials);
    final succeeded = await runSession(
      context,
      ref,
      (s) => s.login(credentials: credentials),
      onError: (error) {
        if (error is SessionError_CredentialsRejected) {
          savedCredentials.forget();
        }
      },
    );
    if (!mounted || !succeeded) return;
    _idNumber.clear();
    _accessCode.clear();
    _ssnLast4.clear();
    setState(() => _birthDate = null);
  }
}

/// Live "xxx-xx-xxxx" formatter — re-derives groupings from raw digits on
/// every edit so backspace/paste land cleanly instead of leaving dashes.
class _IdNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text
        .replaceAll(RegExp(r'\D'), '')
        .substring(
          0,
          newValue.text.replaceAll(RegExp(r'\D'), '').length.clamp(0, 9),
        );
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 3 || i == 5) buffer.write('-');
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

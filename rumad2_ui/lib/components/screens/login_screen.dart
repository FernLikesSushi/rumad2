import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../provider/credentials.dart';
import '../../provider/session.dart';
import '../../src/rust/api/mirror_types.dart';
import '../../src/rust/api/session.dart';
import '../../util/id_number_formatter.dart';
import '../labeled_text_field.dart';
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(l10n.authTitle, style: text.titleLarge),
        const SizedBox(height: Spacing.md),
        _form(context, l10n, busy),
      ],
    );
  }

  Widget _form(BuildContext context, AppLocalizations l10n, bool busy) {
    final text = Theme.of(context).textTheme;
    final fields = _fields(context, l10n);

    return LayoutBuilder(
      builder: (context, constraints) {
        final twoCol = constraints.maxWidth >= Breakpoint.md;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ContentWidth.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (twoCol) _grid(fields) else _fieldColumn(fields),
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
        );
      },
    );
  }

  List<Widget> _fields(BuildContext context, AppLocalizations l10n) => [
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

  Widget _fieldColumn(List<Widget> fields) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, field) in fields.indexed) ...[
          if (i > 0) const SizedBox(height: Spacing.sm),
          field,
        ],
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
    return LabeledTextField(
      controller: _idNumber,
      label: l10n.loginFieldsIdNumberLabel,
      hint: l10n.loginFieldsIdNumberHint,
      keyboardType: TextInputType.number,
      inputFormatters: [IdNumberFormatter()],
      textInputAction: TextInputAction.next,
    );
  }

  Widget _maskedField({
    required String label,
    required String hint,
    required TextEditingController controller,
  }) {
    return LabeledTextField(
      controller: controller,
      label: label,
      hint: hint,
      obscure: true,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      textInputAction: TextInputAction.next,
    );
  }

  Widget _birthDateField(BuildContext context) {
    final l10n = context.l10n;
    return InkWell(
      onTap: () => _pickBirthDate(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText:
              '${l10n.loginFieldsBirthDateLabel}'
              ' (${l10n.loginFieldsBirthDateHint})',
          border: const OutlineInputBorder(),
        ),
        child: Text(_birthDateLabel()),
      ),
    );
  }

  String _birthDateLabel() {
    final birthDate = _birthDate;
    if (birthDate == null) return '';
    return '${birthDate.year.toString().padLeft(4, '0')}-'
        '${birthDate.month.toString().padLeft(2, '0')}-'
        '${birthDate.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickBirthDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 100),
      lastDate: now,
      initialDate: _birthDate ?? DateTime(now.year - 20),
    );
    if (picked != null) setState(() => _birthDate = picked);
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

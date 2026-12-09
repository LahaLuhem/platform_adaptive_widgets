// Named after the widget file it mirrors, not after its first host class.
// ignore_for_file: prefer-match-file-name

import 'package:flutter/widgets.dart';
import 'package:minted_contact/minted_contact.dart' show Email;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

class const PlatformTextFormFieldSnippet({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      // #region platform_text_form_field
      Form(
        child: PlatformFormSection(
          header: const Text('Account'),
          children: [
            PlatformTextFormField(
              label: 'Email',
              keyboardType: .emailAddress,
              autofillHints: const [AutofillHints.email],
              validator: (email) =>
                  Email.tryParse(email ?? '') == null ? 'Enter an email address' : null,
            ),
            PlatformTextFormField(
              label: 'Password',
              obscureText: true,
              validator: (password) =>
                  (password ?? '').length < 8 ? 'Use at least 8 characters' : null,
            ),
          ],
        ),
      );
  // #endregion
}

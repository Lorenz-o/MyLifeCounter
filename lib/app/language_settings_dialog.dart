import 'package:flutter/material.dart';

import '../generated/l10n/app_localizations.dart';
import 'locale_controller.dart';

class LanguageSettingsDialog extends StatelessWidget {
  final AppLocaleController localeController;

  const LanguageSettingsDialog({
    super.key,
    required this.localeController,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final selectedLanguage =
        localeController.locale?.languageCode ?? 'system';

    return AlertDialog(
      title: Text(strings.settings),
      content: DropdownButtonFormField<String>(
        initialValue: selectedLanguage,
        isExpanded: true,
        decoration: InputDecoration(labelText: strings.appLanguage),
        items: [
          DropdownMenuItem(
            value: 'system',
            child: Text(strings.systemDefault),
          ),
          const DropdownMenuItem(value: 'en', child: Text('English')),
          const DropdownMenuItem(value: 'it', child: Text('Italiano')),
          const DropdownMenuItem(value: 'es', child: Text('Español')),
          const DropdownMenuItem(value: 'fr', child: Text('Français')),
          const DropdownMenuItem(value: 'de', child: Text('Deutsch')),
          const DropdownMenuItem(value: 'pt', child: Text('Português')),
        ],
        onChanged: (value) {
          if (value != null) {
            localeController.setLanguageCode(
              value == 'system' ? null : value,
            );
          }
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    );
  }
}

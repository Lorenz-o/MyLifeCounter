import 'package:material_ui/material_ui.dart';

import '../core/database/app_database.dart';
import '../generated/l10n/app_localizations.dart';
import 'locale_controller.dart';

class LanguageSettingsDialog extends StatefulWidget {
  final AppLocaleController localeController;
  final AppDatabase? database;

  const LanguageSettingsDialog({
    super.key,
    required this.localeController,
    required this.database,
  });

  @override
  State<LanguageSettingsDialog> createState() => _LanguageSettingsDialogState();
}

class _LanguageSettingsDialogState extends State<LanguageSettingsDialog> {
  late String _selectedLanguage;

  @override
  void initState() {
    super.initState();
    _selectedLanguage =
        widget.localeController.locale?.languageCode ?? 'system';
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(strings.settings),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selectedLanguage,
              isExpanded: true,
              decoration: InputDecoration(labelText: strings.appLanguage),
              items: [
                DropdownMenuItem(
                  value: 'system',
                  child: Text(strings.systemDefault),
                ),
                DropdownMenuItem(value: 'en', child: Text(strings.languageEnglish)),
                DropdownMenuItem(value: 'it', child: Text(strings.languageItalian)),
                DropdownMenuItem(value: 'es', child: Text(strings.languageSpanish)),
                DropdownMenuItem(value: 'fr', child: Text(strings.languageFrench)),
                DropdownMenuItem(value: 'de', child: Text(strings.languageGerman)),
                DropdownMenuItem(value: 'pt', child: Text(strings.languagePortuguese)),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedLanguage = value);
                  widget.localeController.setLanguageCode(
                    value == 'system' ? null : value,
                  );
                }
              },
            ),
          ],
        ),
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

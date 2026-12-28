import 'package:material_ui/material_ui.dart';

import '../generated/l10n/app_localizations.dart';
import 'locale_controller.dart';

class LanguageSettingsDialog extends StatefulWidget {
  final AppLocaleController localeController;

  const LanguageSettingsDialog({
    super.key,
    required this.localeController,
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
      content: DropdownButtonFormField<String>(
        initialValue: _selectedLanguage,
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
            setState(() => _selectedLanguage = value);
            widget.localeController.setLanguageCode(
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

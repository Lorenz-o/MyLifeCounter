import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../core/database/app_database.dart';
import '../core/database/database_transfer_service.dart';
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
  bool _transferring = false;

  @override
  void initState() {
    super.initState();
    _selectedLanguage =
        widget.localeController.locale?.languageCode ?? 'system';
  }

  Future<void> _exportData() async {
    final database = widget.database;
    if (database == null || _transferring) return;
    final strings = AppLocalizations.of(context)!;
    setState(() => _transferring = true);
    try {
      final bytes = await DatabaseTransferService(
        appDatabase: database,
      ).exportJson();
      await FilePicker.platform.saveFile(
        dialogTitle: strings.exportData,
        fileName: 'my_life_counter_backup.json',
        type: FileType.custom,
        allowedExtensions: ['json'],
        bytes: bytes,
      );
    } catch (_) {
      if (mounted) _showMessage(strings.dataTransferFailed);
    } finally {
      if (mounted) setState(() => _transferring = false);
    }
  }

  Future<void> _importData() async {
    final database = widget.database;
    if (database == null || _transferring) return;
    final strings = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.replaceDataQuestion),
        content: Text(strings.replaceDataConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.importData),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _transferring = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final bytes = result.files.single.bytes;
      if (bytes == null) throw const FormatException('invalidBackupFile');
      await DatabaseTransferService(appDatabase: database).importJson(bytes);
      if (mounted) _showMessage(strings.dataImportCompleted);
    } on FormatException catch (error) {
      if (mounted) {
        final message = error.message == 'unsupportedBackupFile'
            ? strings.unsupportedBackupFile
            : strings.invalidBackupFile;
        _showMessage(message);
      }
    } catch (_) {
      if (mounted) _showMessage(strings.dataTransferFailed);
    } finally {
      if (mounted) setState(() => _transferring = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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
                DropdownMenuItem(value: 'system', child: Text(strings.systemDefault)),
                DropdownMenuItem(value: 'en', child: Text(strings.languageEnglish)),
                DropdownMenuItem(value: 'it', child: Text(strings.languageItalian)),
                DropdownMenuItem(value: 'es', child: Text(strings.languageSpanish)),
                DropdownMenuItem(value: 'fr', child: Text(strings.languageFrench)),
                DropdownMenuItem(value: 'de', child: Text(strings.languageGerman)),
                DropdownMenuItem(value: 'pt', child: Text(strings.languagePortuguese)),
              ],
              onChanged: _transferring ? null : (value) {
                if (value != null) {
                  setState(() => _selectedLanguage = value);
                  widget.localeController.setLanguageCode(
                    value == 'system' ? null : value,
                  );
                }
              },
            ),
            const Divider(height: 28),
            Text(strings.dataTransfer, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(strings.dataTransferDescription),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _transferring || widget.database == null ? null : _exportData,
              icon: const Icon(Icons.upload_file_outlined),
              label: Text(strings.exportData),
            ),
            OutlinedButton.icon(
              onPressed: _transferring || widget.database == null ? null : _importData,
              icon: const Icon(Icons.download_outlined),
              label: Text(strings.importData),
            ),
            if (_transferring) const LinearProgressIndicator(),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _transferring ? null : () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../core/database/app_database.dart';
import '../features/cards/data/card_catalog_import_service.dart';
import '../features/cards/data/card_catalog_repository.dart';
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
  bool _isImporting = false;
  int _importedPrintings = 0;
  int _existingPrintings = 0;
  String? _importError;
  bool _importCompleted = false;

  CardCatalogRepository? get _repository => widget.database == null
      ? null
      : CardCatalogRepository(appDatabase: widget.database!);

  @override
  void initState() {
    super.initState();
    _selectedLanguage =
        widget.localeController.locale?.languageCode ?? 'system';
    _loadCatalogCount();
  }

  Future<void> _loadCatalogCount() async {
    final repository = _repository;
    if (repository == null) return;
    final count = await repository.countPrintings();
    if (mounted) setState(() => _existingPrintings = count);
  }

  Future<void> _importCatalog() async {
    final repository = _repository;
    if (repository == null || _isImporting) return;
    setState(() {
      _isImporting = true;
      _importedPrintings = 0;
      _importError = null;
      _importCompleted = false;
    });
    try {
      final result = await CardCatalogImportService(
        repository: repository,
      ).importAllCards(
        onProgress: (progress) {
          if (mounted) {
            setState(() {
              _importedPrintings = progress.importedPrintings;
            });
          }
        },
      );
      final currentCount = await repository.countPrintings();
      if (mounted) {
        setState(() {
          _importedPrintings = result.importedPrintings;
          _existingPrintings = currentCount;
          _importCompleted = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _importError = AppLocalizations.of(context)!.unexpectedError);
    } finally {
      if (mounted) setState(() => _isImporting = false);
    }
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
            const Divider(height: 28),
            Text(
              strings.cardCatalog,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              _isImporting
                  ? strings.catalogImporting(_importedPrintings)
                  : _importCompleted
                      ? strings.catalogImportCompleted(_importedPrintings)
                      : '${strings.catalogLocalCount(_existingPrintings)} '
                          '${strings.catalogImportDescription}',
            ),
            if (_isImporting) ...[
              const SizedBox(height: 10),
              const LinearProgressIndicator(),
            ],
            if (_importError != null) ...[
              const SizedBox(height: 8),
              Text(
                '${strings.catalogImportFailed}: $_importError',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _isImporting || widget.database == null
                  ? null
                  : _importCatalog,
              icon: const Icon(Icons.download_outlined),
              label: Text(_isImporting
                  ? strings.catalogImporting(_importedPrintings)
                  : strings.importCatalogButton),
            ),
            const SizedBox(height: 4),
            Text(
              strings.catalogImageNote,
              style: Theme.of(context).textTheme.bodySmall,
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

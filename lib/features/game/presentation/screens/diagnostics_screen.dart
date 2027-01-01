import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/logging/app_logger.dart';

class DiagnosticsScreen extends StatefulWidget {
  const DiagnosticsScreen({super.key});

  @override
  State<DiagnosticsScreen> createState() => _DiagnosticsScreenState();
}

class _DiagnosticsScreenState extends State<DiagnosticsScreen> {
  String _logs = '';
  bool _loading = true;
  String? _message;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final logs = await AppLogger.readAll();
    if (!mounted) return;
    setState(() {
      _logs = logs;
      _loading = false;
    });
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _logs));
    if (!mounted) return;
    setState(() => _message = 'Log copiato negli appunti.');
  }

  Future<void> _export() async {
    final content = await AppLogger.readAll();
    if (!mounted) return;
    if (content.isEmpty) {
      setState(() => _message = 'Non ci sono log da esportare.');
      return;
    }
    try {
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Esporta log diagnostico',
        fileName: 'my_life_counter_logs.txt',
        type: FileType.custom,
        allowedExtensions: ['txt'],
        bytes: Uint8List.fromList(utf8.encode(content)),
      );
      if (!mounted) return;
      setState(() {
        _message = path == null
            ? 'Esportazione annullata.'
            : 'Log esportato correttamente.';
      });
    } catch (error, stack) {
      await AppLogger.error('Exporting diagnostic log failed', error, stack);
      if (!mounted) return;
      setState(() => _message = 'Esportazione non riuscita: $error');
    }
  }

  Future<void> _clear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancellare i log?'),
        content: const Text(
          'Verranno eliminati il log corrente e quello precedente. '
          'L’app continuerà a registrare i nuovi eventi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annulla'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancella'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await AppLogger.clear();
    await _refresh();
    if (!mounted) return;
    setState(() => _message = 'Log cancellati.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnostica'),
        actions: [
          IconButton(
            tooltip: 'Aggiorna log',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Registro errori e attività',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'I log sono salvati nella memoria privata dell’app. '
                'Controlla il contenuto prima di condividerlo: potrebbe '
                'includere dettagli tecnici della sessione.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _logs.isEmpty ? null : _copy,
                    icon: const Icon(Icons.copy),
                    label: const Text('Copia'),
                  ),
                  FilledButton.icon(
                    onPressed: _logs.isEmpty ? null : _export,
                    icon: const Icon(Icons.file_download_outlined),
                    label: const Text('Esporta .txt'),
                  ),
                  TextButton.icon(
                    onPressed: _logs.isEmpty ? null : _clear,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Cancella'),
                  ),
                ],
              ),
              if (_message != null) ...[
                const SizedBox(height: 8),
                Text(_message!, style: Theme.of(context).textTheme.bodySmall),
              ],
              const SizedBox(height: 12),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B1420),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF31536B)),
                  ),
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _logs.isEmpty
                          ? const Center(
                              child: Text('Nessun log registrato.'),
                            )
                          : SingleChildScrollView(
                              padding: const EdgeInsets.all(12),
                              child: SelectableText(
                                _logs,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  height: 1.35,
                                ),
                              ),
                            ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

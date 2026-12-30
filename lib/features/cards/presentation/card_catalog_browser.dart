import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../../../core/database/app_database.dart';
import '../data/card_catalog_repository.dart';
import '../data/card_image_cache.dart';
import '../domain/card_catalog_entry.dart';
import '../domain/card_printing.dart';
import '../../../generated/l10n/app_localizations.dart';

/// Image-first browser for locally imported Magic printings.
class CardCatalogBrowser extends StatefulWidget {
  const CardCatalogBrowser({super.key, required this.database, required this.onSelected});
  final AppDatabase database;
  final ValueChanged<CardCatalogEntry> onSelected;
  @override
  State<CardCatalogBrowser> createState() => _CardCatalogBrowserState();
}

class _CardCatalogBrowserState extends State<CardCatalogBrowser> {
  late final CardCatalogRepository _repository;
  late final CardImageCache _imageCache;
  final _query = TextEditingController();
  final _set = TextEditingController();
  String? _language;
  List<CardCatalogEntry> _entries = const [];
  bool _loading = false, _hasMore = true;
  String? _error;
  int _offset = 0;
  static const _pageSize = 48;

  @override
  void initState() {
    super.initState();
    _repository = CardCatalogRepository(appDatabase: widget.database);
    _imageCache = CardImageCache();
    _load(reset: true);
  }

  @override
  void dispose() {
    _query.dispose();
    _set.dispose();
    _imageCache.close();
    super.dispose();
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading) return;
    if (reset) { _offset = 0; _hasMore = true; }
    if (!_hasMore) return;
    setState(() { _loading = true; _error = null; });
    try {
      final results = await _repository.search(
        query: _query.text, setCode: _set.text, language: _language,
        limit: _pageSize, offset: _offset,
      );
      if (!mounted) return;
      setState(() {
        _entries = reset ? results : [..._entries, ...results];
        _offset += results.length;
        _hasMore = results.length == _pageSize;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context)!.unexpectedError);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
    appBar: AppBar(title: Text(strings.cardImages)),
    body: Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
        child: TextField(
          controller: _query,
          decoration: InputDecoration(
            hintText: strings.searchCard,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              onPressed: () { _query.clear(); _load(reset: true); },
              icon: const Icon(Icons.clear),
            ),
          ),
          onSubmitted: (_) => _load(reset: true),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(children: [
          Expanded(child: TextField(
            controller: _set,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(hintText: strings.setCodeHint),
            onSubmitted: (_) => _load(reset: true),
          )),
          const SizedBox(width: 8),
          DropdownButton<String?>(
            value: _language,
            hint: Text(strings.language),
            items: [
              DropdownMenuItem(value: null, child: Text(strings.allLanguages)),
              DropdownMenuItem(value: 'en', child: Text('EN')),
              DropdownMenuItem(value: 'it', child: Text('IT')),
              DropdownMenuItem(value: 'ja', child: Text('JA')),
              DropdownMenuItem(value: 'de', child: Text('DE')),
              DropdownMenuItem(value: 'fr', child: Text('FR')),
              DropdownMenuItem(value: 'es', child: Text('ES')),
              DropdownMenuItem(value: 'pt', child: Text('PT')),
            ],
            onChanged: (value) { setState(() => _language = value); _load(reset: true); },
          ),
          IconButton(
            tooltip: strings.applyFilters,
            onPressed: () => _load(reset: true),
            icon: const Icon(Icons.filter_alt),
          ),
        ]),
      ),
      if (_error != null) Padding(
        padding: const EdgeInsets.all(12),
        child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
      ),
      Expanded(child: _entries.isEmpty && _loading
        ? const Center(child: CircularProgressIndicator())
        : _entries.isEmpty
          ? Center(child: Text(strings.noImagesFound))
          : GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 190, mainAxisSpacing: 8,
              crossAxisSpacing: 8, childAspectRatio: 0.70,
            ),
            itemCount: _entries.length,
            itemBuilder: (context, index) {
              final entry = _entries[index];
              return _CardImageTile(
                printing: entry.printing, imageCache: _imageCache,
                onTap: () => widget.onSelected(entry),
              );
            },
          ),
      ),
      if (_loading && _entries.isNotEmpty) const LinearProgressIndicator(),
      if (_hasMore && !_loading) Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextButton.icon(
          onPressed: () => _load(),
          icon: const Icon(Icons.expand_more),
          label: Text(strings.loadMoreImages),
        ),
      ),
    ]),
  );
  }
}

class _CardImageTile extends StatelessWidget {
  const _CardImageTile({required this.printing, required this.imageCache, required this.onTap});
  final CardPrinting printing;
  final CardImageCache imageCache;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FutureBuilder<File?>(
    future: imageCache.getImage(printing),
    builder: (context, snapshot) {
      final file = snapshot.data;
      return Material(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: file == null ? null : onTap,
          child: file == null
            ? const Center(child: Icon(Icons.image_not_supported_outlined))
            : Image.file(file, fit: BoxFit.contain),
        ),
      );
    },
  );
}

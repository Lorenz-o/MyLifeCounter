import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/card_printing.dart';

/// Downloads and caches only card artwork. Once cached, images are available
/// without a network connection.
class CardImageCache {
  CardImageCache({HttpClient? httpClient})
      : _httpClient = httpClient ?? HttpClient();

  final HttpClient _httpClient;

  Future<File?> getImage(
    CardPrinting printing, {
    String size = 'normal',
  }) async {
    final imageUri = _imageUri(printing.imageUrisJson, size);
    if (imageUri == null) return null;

    final directory = await getApplicationSupportDirectory();
    final cacheDirectory = Directory(p.join(directory.path, 'card_images'));
    await cacheDirectory.create(recursive: true);

    final extension = _extensionFor(imageUri);
    final safeId = printing.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final file = File(p.join(cacheDirectory.path, '$safeId$extension'));
    if (await file.exists() && await file.length() > 0) return file;

    final request = await _httpClient.getUrl(imageUri);
    request.headers.set(HttpHeaders.userAgentHeader, 'MyLifeCounter/1.0');
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException(
        'Card image request failed with HTTP ${response.statusCode}',
        uri: imageUri,
      );
    }

    final temporaryFile = File('${file.path}.part');
    try {
      await response.pipe(temporaryFile.openWrite());
      if (await temporaryFile.length() == 0) {
        await temporaryFile.delete();
        return null;
      }
      await temporaryFile.rename(file.path);
      return file;
    } catch (_) {
      if (await temporaryFile.exists()) await temporaryFile.delete();
      rethrow;
    }
  }

  Uri? _imageUri(String? imageUrisJson, String size) {
    if (imageUrisJson == null || imageUrisJson.isEmpty) return null;
    final decoded = jsonDecode(imageUrisJson);
    if (decoded is! Map<String, dynamic>) return null;
    final value = decoded[size] ?? decoded['normal'] ?? decoded['large'];
    if (value is! String || value.isEmpty) return null;
    final uri = Uri.tryParse(value);
    return uri != null && (uri.scheme == 'https' || uri.scheme == 'http')
        ? uri
        : null;
  }

  String _extensionFor(Uri uri) {
    final extension = p.extension(uri.path).toLowerCase();
    return const {'.jpg', '.jpeg', '.png', '.webp'}.contains(extension)
        ? extension
        : '.jpg';
  }

  void close() => _httpClient.close(force: true);
}

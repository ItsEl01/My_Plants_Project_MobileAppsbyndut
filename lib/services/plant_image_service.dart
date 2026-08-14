import 'dart:convert';

import 'package:http/http.dart' as http;

class PlantImageService {
  static const _headers = {
    'User-Agent': 'MyPlants/1.0 Flutter plant journal app',
  };

  Future<String?> findImageUrl(String query) async {
    try {
      return await _findImageUrl(query);
    } catch (_) {
      return null;
    }
  }

  Future<String?> _findImageUrl(String query) async {
    final cleanQuery = query.trim();

    if (cleanQuery.isEmpty) {
      return null;
    }

    final searchOptions = [
      _SearchOption('id.wikipedia.org', '$cleanQuery tanaman'),
      _SearchOption('id.wikipedia.org', cleanQuery),
      _SearchOption('en.wikipedia.org', '$cleanQuery plant'),
      _SearchOption('en.wikipedia.org', cleanQuery),
    ];

    for (final option in searchOptions) {
      final title = await _findBestTitle(option.host, option.query);

      if (title == null) {
        continue;
      }

      final imageUrl = await _findImageFromSummary(option.host, title);

      if (imageUrl != null) {
        return imageUrl;
      }
    }

    return null;
  }

  Future<String?> _findBestTitle(String host, String query) async {
    final uri = Uri.https(host, '/w/api.php', {
      'action': 'query',
      'list': 'search',
      'srsearch': query,
      'srlimit': '1',
      'format': 'json',
      'origin': '*',
    });

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode != 200) {
      return null;
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final queryData = data['query'] as Map<String, dynamic>?;
    final search = queryData?['search'] as List<dynamic>?;

    if (search == null || search.isEmpty) {
      return null;
    }

    final firstResult = search.first as Map<String, dynamic>;

    return firstResult['title'] as String?;
  }

  Future<String?> _findImageFromSummary(String host, String title) async {
    final uri = Uri.parse(
      'https://$host/api/rest_v1/page/summary/${Uri.encodeComponent(title)}',
    );

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode != 200) {
      return null;
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final thumbnail = data['thumbnail'] as Map<String, dynamic>?;
    final originalImage = data['originalimage'] as Map<String, dynamic>?;

    return thumbnail?['source'] as String? ??
        originalImage?['source'] as String?;
  }
}

class _SearchOption {
  final String host;
  final String query;

  _SearchOption(this.host, this.query);
}

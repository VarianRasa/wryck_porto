import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ProfileQuote {
  const ProfileQuote({
    required this.text,
    required this.attribution,
    this.sourceTitle,
    this.sourceUri,
  });

  factory ProfileQuote.fromJson(Map<String, dynamic> json) {
    final text = json['quote'];
    final attribution = json['attribution'];
    if (text is! String ||
        text.trim().isEmpty ||
        attribution is! String ||
        attribution.trim().isEmpty) {
      throw const FormatException('Quote response is missing required fields.');
    }

    final source = json['source'];
    final sourceTitle = source is Map ? source['title'] : null;
    final sourceUrl = source is Map ? source['url'] : null;
    final parsedSourceUri = sourceUrl is String
        ? Uri.tryParse(sourceUrl)
        : null;
    final safeSourceUri =
        parsedSourceUri != null &&
            parsedSourceUri.scheme == 'https' &&
            const {
              'gutenberg.org',
              'www.gutenberg.org',
            }.contains(parsedSourceUri.host)
        ? parsedSourceUri
        : null;

    return ProfileQuote(
      text: text.trim(),
      attribution: attribution.trim(),
      sourceTitle: sourceTitle is String && sourceTitle.trim().isNotEmpty
          ? sourceTitle.trim()
          : null,
      sourceUri: safeSourceUri,
    );
  }

  final String text;
  final String attribution;
  final String? sourceTitle;
  final Uri? sourceUri;
}

class ProfileQuoteService {
  ProfileQuoteService({http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  static final _endpoint = Uri.https(
    'positivequotation.com',
    '/api/v1/quotes',
    {'limit': '30'},
  );

  final http.Client _client;
  final bool _ownsClient;

  Future<List<ProfileQuote>> fetchQuotes() async {
    try {
      final response = await _client
          .get(_endpoint)
          .timeout(const Duration(seconds: 5));
      if (response.statusCode != 200) return const [];

      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['data'] is! List) return const [];

      final quotes = <ProfileQuote>[];
      for (final item in decoded['data'] as List) {
        if (item is! Map) continue;
        try {
          quotes.add(ProfileQuote.fromJson(Map<String, dynamic>.from(item)));
        } on FormatException {
          continue;
        }
      }
      return quotes;
    } on Exception catch (error) {
      debugPrint('Profile quote feed unavailable: $error');
      return const [];
    }
  }

  void close() {
    if (_ownsClient) _client.close();
  }
}

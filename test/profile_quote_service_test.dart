import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wryck_porto/services/profile_quote_service.dart';

void main() {
  group('ProfileQuoteService', () {
    test('loads quotes with their attribution and source', () async {
      late Uri requestedUri;
      final client = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(
          jsonEncode({
            'data': [
              {
                'quote': 'Small steps lead to progress.',
                'attribution': 'English Proverb',
                'source': {
                  'title': 'A Dictionary of English Proverbs',
                  'url': 'https://www.gutenberg.org/ebooks/39281',
                },
              },
            ],
          }),
          200,
        );
      });
      final service = ProfileQuoteService(client: client);

      final quotes = await service.fetchQuotes();

      expect(requestedUri.host, 'positivequotation.com');
      expect(requestedUri.path, '/api/v1/quotes');
      expect(requestedUri.queryParameters['limit'], '30');
      expect(quotes, hasLength(1));
      expect(quotes.single.text, 'Small steps lead to progress.');
      expect(quotes.single.attribution, 'English Proverb');
      expect(quotes.single.sourceTitle, 'A Dictionary of English Proverbs');
      expect(
        quotes.single.sourceUri,
        Uri.parse('https://www.gutenberg.org/ebooks/39281'),
      );

      client.close();
    });

    test('does not keep external source URLs from API responses', () async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({
            'data': [
              {
                'quote': 'A quote.',
                'attribution': 'An author',
                'source': {
                  'title': 'Unexpected source',
                  'url': 'https://attacker.example/redirect',
                },
              },
            ],
          }),
          200,
        ),
      );
      final service = ProfileQuoteService(client: client);

      final quotes = await service.fetchQuotes();

      expect(quotes.single.sourceUri, isNull);
      expect(quotes.single.sourceTitle, 'Unexpected source');

      client.close();
    });

    test('returns no remote quotes when API request fails', () async {
      final client = MockClient(
        (_) async => http.Response('service unavailable', 503),
      );
      final service = ProfileQuoteService(client: client);

      expect(await service.fetchQuotes(), isEmpty);

      client.close();
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/models/portfolio_models.dart';
import 'package:wryck_porto/utils/link_preview.dart';

void main() {
  group('LinkPreviewInfo', () {
    test('embeds public Figma prototype links with pan and zoom controls', () {
      final preview = LinkPreviewInfo.fromUri(
        Uri.parse(
          'https://www.figma.com/proto/abc123/Portfolio?node-id=10-2&starting-point-node-id=10%3A2&utm_source=share',
        ),
      );

      expect(preview.type, LinkPreviewType.figma);
      expect(preview.embedUri!.host, 'embed.figma.com');
      expect(preview.embedUri!.path, '/proto/abc123/Portfolio');
      expect(preview.embedUri!.queryParameters['embed-host'], 'wryck-porto');
      expect(preview.embedUri!.queryParameters['node-id'], '10-2');
      expect(
        preview.embedUri!.queryParameters['starting-point-node-id'],
        '10:2',
      );
      expect(preview.embedUri!.queryParameters, isNot(contains('utm_source')));
    });

    test('opens public Figma design links in an interactive embed', () {
      final preview = LinkPreviewInfo.fromUri(
        Uri.parse('https://figma.com/design/abc123/Portfolio?node-id=4-8'),
      );

      expect(preview.type, LinkPreviewType.figma);
      expect(preview.embedUri!.path, '/design/abc123/Portfolio');
      expect(preview.embedUri!.queryParameters['node-id'], '4-8');
    });

    test(
      'previews PDF attachments and keeps the original signed URL intact',
      () {
        final uri = Uri.parse('https://cdn.example.com/resume.pdf?token=abc');
        final preview = LinkPreviewInfo.fromUri(uri);

        expect(preview.type, LinkPreviewType.pdf);
        expect(preview.embedUri, uri);
      },
    );

    test('uses Google Docs preview route for shared documents', () {
      final preview = LinkPreviewInfo.fromUri(
        Uri.parse('https://docs.google.com/document/d/document123/edit'),
      );

      expect(preview.type, LinkPreviewType.document);
      expect(preview.embedUri!.host, 'docs.google.com');
      expect(preview.embedUri!.path, '/document/d/document123/preview');
    });

    test('uses Google Drive preview route for shared files', () {
      final preview = LinkPreviewInfo.fromUri(
        Uri.parse('https://drive.google.com/file/d/file123/view?usp=sharing'),
      );

      expect(preview.type, LinkPreviewType.document);
      expect(preview.embedUri!.path, '/file/d/file123/preview');
      expect(preview.embedUri!.queryParameters['usp'], isNull);
    });

    test('uses Google Drive embeddedfolderview for shared folders', () {
      final preview = LinkPreviewInfo.fromUri(
        Uri.parse(
          'https://drive.google.com/drive/folders/folder123?usp=sharing',
        ),
      );

      expect(preview.type, LinkPreviewType.document);
      expect(preview.embedUri!.host, 'drive.google.com');
      expect(preview.embedUri!.path, '/embeddedfolderview');
      expect(preview.embedUri!.queryParameters['id'], 'folder123');
      expect(preview.embedUri!.queryParameters['usp'], isNull);
      expect(preview.embedUri!.fragment, 'list');
    });

    test('wraps Office documents in Microsoft Office Web Viewer', () {
      final source = Uri.parse('https://cdn.example.com/portfolio.pptx');
      final preview = LinkPreviewInfo.fromUri(source);

      expect(preview.type, LinkPreviewType.document);
      expect(preview.embedUri!.host, 'view.officeapps.live.com');
      expect(preview.embedUri!.path, '/op/embed.aspx');
      expect(preview.embedUri!.queryParameters['src'], source.toString());
    });

    test('keeps mixed-content HTTP URLs out of the iframe preview', () {
      final preview = LinkPreviewInfo.fromUri(
        Uri.parse('http://example.com/portfolio'),
      );

      expect(preview.type, LinkPreviewType.external);
      expect(preview.embedUri, isNull);
      expect(preview.canOpenExternally, isTrue);
    });

    test('allows an explicit preview attempt for plain HTTPS websites', () {
      final source = Uri.parse(
        'https://www.linkedin.com/in/muhammad-varian-warrick/',
      );
      final preview = LinkPreviewInfo.fromUri(source);

      expect(preview.type, LinkPreviewType.website);
      expect(preview.embedUri, source);
      expect(preview.canOpenExternally, isTrue);
    });

    test('keeps X-Frame-Options denied hosts out of website embed frames', () {
      for (final blocked in [
        Uri.parse('https://github.com/VarianRasa/FocusBro'),
      ]) {
        final preview = LinkPreviewInfo.fromUri(blocked);
        expect(preview.type, LinkPreviewType.website);
        expect(preview.canEmbed, isFalse);
        expect(preview.canOpenExternally, isTrue);
      }

      for (final embeddable in [
        Uri.parse('https://varian.web.app/'),
        Uri.parse('https://var-lifeos.web.app/app/'),
        Uri.parse('https://varianwarrick.web.app/'),
        Uri.parse('https://warrieck-timer.web.app/'),
        Uri.parse('https://warrieck-c7d03.web.app/'),
        Uri.parse('https://smartemployee-app-59c4f.web.app/'),
        Uri.parse('https://focusbro-35cd2.web.app/'),
      ]) {
        final preview = LinkPreviewInfo.fromUri(embeddable);
        expect(preview.type, LinkPreviewType.website);
        expect(preview.canEmbed, isTrue);
        expect(
          preview.isMobileWebPreview,
          embeddable.host == 'focusbro-35cd2.web.app',
        );
      }

      final videoPreview = LinkPreviewInfo.fromUri(
        Uri.parse('https://varianwarrick.web.app/videos/focusbro-demo.mp4'),
        mediaKind: PortfolioMediaKind.video,
      );
      expect(videoPreview.type, LinkPreviewType.video);
      expect(videoPreview.canEmbed, isTrue);
    });

    test('does not embed websites with a query or fragment', () {
      for (final source in [
        Uri.parse('https://example.com/portfolio?token=private'),
        Uri.parse('https://example.com/portfolio#private'),
        Uri.parse('https://example.com/portfolio?'),
        Uri.parse('https://example.com/portfolio#'),
      ]) {
        final preview = LinkPreviewInfo.fromUri(source);

        expect(preview.type, LinkPreviewType.website);
        expect(preview.embedUri, isNull);
        expect(preview.canOpenExternally, isTrue);
      }
    });

    test('does not forward ordinary query strings to a third-party viewer', () {
      final source = Uri.parse(
        'https://files.example.com/brief.docx?download=1',
      );
      final preview = LinkPreviewInfo.fromUri(source);

      expect(preview.type, LinkPreviewType.document);
      expect(preview.embedUri!.host, 'view.officeapps.live.com');
      expect(preview.embedUri!.queryParameters['src'], source.toString());
    });

    test('does not leak signed Office URLs to a third-party viewer', () {
      final preview = LinkPreviewInfo.fromUri(
        Uri.parse(
          'https://files.example.com/brief.docx?X-Amz-Signature=secret',
        ),
      );

      expect(preview.type, LinkPreviewType.document);
      expect(preview.embedUri, isNull);
      expect(preview.canOpenExternally, isTrue);
    });

    test('keeps native email and phone actions out of the embed viewer', () {
      for (final uri in [
        Uri.parse('mailto:hello@example.com'),
        Uri.parse('tel:+15551234567'),
      ]) {
        final preview = LinkPreviewInfo.fromUri(uri);

        expect(preview.type, LinkPreviewType.external);
        expect(preview.embedUri, isNull);
        expect(preview.canOpenExternally, isTrue);
      }
    });

    test('rejects localhost and private IPv4 addresses', () {
      for (final uri in [
        Uri.parse('https://localhost/document.pdf'),
        Uri.parse('https://192.168.1.5/document.pdf'),
        Uri.parse('https://10.2.3.4/document.pdf'),
      ]) {
        expect(LinkPreviewInfo.fromUri(uri).embedUri, isNull);
      }
    });

    test('does not embed unsafe schemes or URLs with user information', () {
      for (final uri in [
        Uri.parse('javascript:alert(1)'),
        Uri.parse('data:text/html,<h1>unsafe</h1>'),
        Uri.parse('file:///etc/passwd'),
        Uri.parse('https://user:password@example.com/private'),
      ]) {
        expect(LinkPreviewInfo.fromUri(uri).type, LinkPreviewType.external);
        expect(LinkPreviewInfo.fromUri(uri).embedUri, isNull);
      }
    });
  });
}

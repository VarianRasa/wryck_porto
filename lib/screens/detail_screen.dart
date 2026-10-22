import 'package:flutter/material.dart';

import '../controllers/portfolio_controller.dart';
import '../models/portfolio_models.dart';
import '../widgets/document_shell.dart';
import '../widgets/entry_detail_view.dart';
import '../widgets/fade_in_widget.dart';
import '../widgets/neumorphic_controls.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({
    super.key,
    required this.slug,
    required this.controller,
    this.language = PortfolioLanguage.id,
  });

  final String slug;
  final PortfolioController controller;
  final PortfolioLanguage language;

  void _goBack(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = controller.entryBySlug[slug];
    if (entry == null) {
      return _NotFoundDetail(slug: slug, onBack: () => _goBack(context));
    }
    return _EntryDetail(
      entry: entry,
      language: language,
      onBack: () => _goBack(context),
    );
  }
}

class _EntryDetail extends StatelessWidget {
  const _EntryDetail({
    required this.entry,
    required this.language,
    required this.onBack,
  });

  final PortfolioEntry entry;
  final PortfolioLanguage language;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return DocumentShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button
          FadeInSlide(
            child: NeumorphicIconButton(
              tooltip: 'Kembali',
              onPressed: onBack,
              icon: Icons.arrow_back,
            ),
          ),
          const SizedBox(height: 16),
          EntryDetailView(entry: entry, language: language),
        ],
      ),
    );
  }
}

class _NotFoundDetail extends StatelessWidget {
  const _NotFoundDetail({required this.slug, required this.onBack});
  final String slug;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DocumentShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NeumorphicIconButton(
            tooltip: 'Kembali',
            onPressed: onBack,
            icon: Icons.arrow_back,
          ),
          const SizedBox(height: 24),
          Text('Konten tidak ditemukan', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 10),
          Text(
            'Tidak ada detail portofolio untuk "$slug".',
            style: theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

import '../models/portfolio_models.dart';
import '../theme/editorial_theme.dart';
import '../theme/moru_tokens.dart';
import '../theme/quiet_editorial_icons.dart';
import '../theme/quiet_editorial_theme.dart';
import 'glass_container.dart';
import 'neumorphic_surface.dart';

class ContactFormDialog extends StatefulWidget {
  const ContactFormDialog({super.key, this.language = PortfolioLanguage.id});

  final PortfolioLanguage language;

  static Future<void> show(
    BuildContext context, {
    PortfolioLanguage language = PortfolioLanguage.id,
  }) {
    return showDialog(
      context: context,
      barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.7),
      builder: (_) => ContactFormDialog(language: language),
    );
  }

  @override
  State<ContactFormDialog> createState() => _ContactFormDialogState();
}

class _ContactFormDialogState extends State<ContactFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSubmitting = false;

  bool get _isEnglish => widget.language == PortfolioLanguage.en;

  String _text(String id, String en) => _isEnglish ? en : id;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      if (Firebase.apps.isEmpty) {
        throw StateError(
          _text(
            'Layanan pesan langsung belum aktif. Hubungi m.varianwarrick04@gmail.com.',
            'Direct messaging is unavailable right now. Email m.varianwarrick04@gmail.com.',
          ),
        );
      }
      await FirebaseFirestore.instance.collection('messages').add({
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'subject': _subjectController.text.trim(),
        'message': _messageController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
      });
      await Posthog().capture(eventName: 'contact_message_sent');

      if (!mounted) return;
      final theme = Theme.of(context);
      final editorial = theme.extension<EditorialStyle>() != null;
      final quietEditorial = theme.extension<QuietEditorialTokens>() != null;
      final success = MoruTokens.colorsFor(theme.brightness).success;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _text('Pesan berhasil dikirim.', 'Message sent successfully.'),
            style: TextStyle(
              color: editorial && !quietEditorial
                  ? theme.colorScheme.onSecondaryContainer
                  : success.text,
            ),
          ),
          backgroundColor: editorial && !quietEditorial
              ? theme.colorScheme.secondaryContainer
              : success.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              quietEditorial
                  ? 0
                  : editorial
                  ? 3
                  : MoruRadius.control,
            ),
            side: BorderSide(
              color: editorial && !quietEditorial
                  ? theme.colorScheme.outline
                  : success.border,
            ),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final theme = Theme.of(context);
      final editorial = theme.extension<EditorialStyle>() != null;
      final quietEditorial = theme.extension<QuietEditorialTokens>() != null;
      final danger = MoruTokens.colorsFor(theme.brightness).danger;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is StateError
                ? e.message
                : '${_text('Gagal mengirim pesan', 'Failed to send message')}: $e',
            style: TextStyle(
              color: editorial && !quietEditorial
                  ? theme.colorScheme.onErrorContainer
                  : danger.text,
            ),
          ),
          action: SnackBarAction(
            label: _text('Salin email', 'Copy email'),
            textColor: editorial && !quietEditorial
                ? theme.colorScheme.onErrorContainer
                : danger.text,
            onPressed: () {
              Clipboard.setData(
                const ClipboardData(text: 'm.varianwarrick04@gmail.com'),
              );
            },
          ),
          backgroundColor: editorial && !quietEditorial
              ? theme.colorScheme.errorContainer
              : danger.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              quietEditorial
                  ? 0
                  : editorial
                  ? 3
                  : MoruRadius.control,
            ),
            side: BorderSide(
              color: editorial && !quietEditorial
                  ? theme.colorScheme.error
                  : danger.border,
            ),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final editorial = theme.extension<EditorialStyle>() != null;
    final quietEditorial = theme.extension<QuietEditorialTokens>() != null;
    final flatSurface = editorial || quietEditorial;
    final form = Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  _text('Kontak langsung', 'Direct contact'),
                  style: quietEditorial
                      ? QuietEditorialTheme.withWeight(
                          theme.textTheme.titleMedium,
                          FontWeight.w500,
                        )
                      : theme.textTheme.headlineSmall,
                ),
              ),
              IconButton(
                tooltip: _text('Tutup formulir kontak', 'Close contact form'),
                icon: Icon(
                  quietEditorial ? QuietEditorialIcons.clear : Icons.close,
                ),
                onPressed: () => Navigator.of(context).pop(),
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: MoruSpacing.xl),
          _CustomTextField(
            controller: _nameController,
            label: _text('Nama', 'Name'),
            icon: Icons.person_outline,
            validator: (value) => value == null || value.isEmpty
                ? _text('Wajib diisi', 'Required')
                : null,
          ),
          const SizedBox(height: MoruSpacing.lg),
          _CustomTextField(
            controller: _emailController,
            label: 'Email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return _text('Wajib diisi', 'Required');
              }
              if (!value.contains('@')) {
                return _text('Email tidak valid', 'Invalid email');
              }
              return null;
            },
          ),
          const SizedBox(height: MoruSpacing.lg),
          _CustomTextField(
            controller: _subjectController,
            label: _text('Subjek', 'Subject'),
            icon: Icons.subject,
            validator: (value) => value == null || value.isEmpty
                ? _text('Wajib diisi', 'Required')
                : null,
          ),
          const SizedBox(height: MoruSpacing.lg),
          _CustomTextField(
            controller: _messageController,
            label: _text('Pesan', 'Message'),
            icon: Icons.message_outlined,
            maxLines: 5,
            validator: (value) => value == null || value.isEmpty
                ? _text('Wajib diisi', 'Required')
                : null,
          ),
          const SizedBox(height: MoruSpacing.xxl),
          FilledButton(
            onPressed: _isSubmitting ? null : _submit,
            child: _isSubmitting
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: theme.colorScheme.onPrimary,
                    ),
                  )
                : Text(_text('Kirim pesan', 'Send Message')),
          ),
        ],
      ),
    );
    final surface = flatSurface
        ? Container(
            padding: const EdgeInsets.all(MoruSpacing.xxl),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border.all(color: theme.dividerColor),
              borderRadius: BorderRadius.circular(quietEditorial ? 0 : 3),
            ),
            child: form,
          )
        : GlassContainer(
            neonGlow: true,
            borderRadius: MoruRadius.panel,
            padding: const EdgeInsets.all(MoruSpacing.xxl),
            child: form,
          );

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(MoruSpacing.lg),
        child: Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: surface,
          ),
        ),
      ),
    );
  }
}

class _CustomTextField extends StatelessWidget {
  const _CustomTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.maxLines = 1,
    this.keyboardType,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final editorial = theme.extension<EditorialStyle>() != null;
    final quietEditorial = theme.extension<QuietEditorialTokens>() != null;
    final flatSurface = editorial || quietEditorial;
    final borderRadius = BorderRadius.circular(
      quietEditorial
          ? 0
          : editorial
          ? 3
          : MoruRadius.control,
    );
    final field = TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      style: theme.textTheme.bodyMedium,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: flatSurface
            ? null
            : Icon(icon, color: theme.colorScheme.onSurfaceVariant),
        labelStyle: theme.textTheme.bodySmall,
        filled: !flatSurface,
        fillColor: Colors.transparent,
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: flatSurface
              ? BorderSide(color: theme.dividerColor)
              : BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: flatSurface
              ? BorderSide(color: theme.dividerColor)
              : BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(
            color: quietEditorial
                ? QuietEditorialTokens.of(context).focus
                : theme.colorScheme.primary,
            width: editorial ? 3 : 2,
          ),
        ),
      ),
    );
    if (flatSurface) return field;
    return DecoratedBox(
      decoration: NeumorphicTokens.decoration(
        context,
        radius: MoruRadius.control,
        depth: 3,
        inset: true,
      ),
      child: field,
    );
  }
}

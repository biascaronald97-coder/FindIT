import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/item_report.dart';
import '../services/local_app_store.dart';

Future<void> showItemDetails(
  BuildContext context,
  LocalAppStore store,
  ItemReport report,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => ItemDetailsSheet(store: store, report: report),
  );
}

class ItemReportTile extends StatelessWidget {
  const ItemReportTile({required this.report, required this.onTap, super.key});

  final ItemReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final imagePath = report.imagePath;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _ItemImage(path: imagePath, isLost: report.isLost),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      report.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: const Color(0xFF61718A)),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: [
                        _StatusPill(isLost: report.isLost),
                        Text(
                          report.category,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF61718A)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemImage extends StatelessWidget {
  const _ItemImage({required this.path, required this.isLost});

  final String? path;
  final bool isLost;

  @override
  Widget build(BuildContext context) {
    final background = isLost
        ? const Color(0xFFEAF3FF)
        : const Color(0xFFE6F5F0);
    final iconColor = isLost
        ? const Color(0xFF1769D2)
        : const Color(0xFF16836D);
    if (!kIsWeb && path != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(
          File(path!),
          width: 60,
          height: 60,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _placeholder(background, iconColor),
        ),
      );
    }
    return _placeholder(background, iconColor);
  }

  Widget _placeholder(Color background, Color iconColor) => Container(
    width: 60,
    height: 60,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(
      isLost ? Icons.search_rounded : Icons.inventory_2_outlined,
      color: iconColor,
    ),
  );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.isLost});

  final bool isLost;

  @override
  Widget build(BuildContext context) {
    final color = isLost ? const Color(0xFF1769D2) : const Color(0xFF16836D);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isLost ? 'Lost' : 'Found',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class ItemDetailsSheet extends StatelessWidget {
  const ItemDetailsSheet({
    required this.store,
    required this.report,
    super.key,
  });

  final LocalAppStore store;
  final ItemReport report;

  @override
  Widget build(BuildContext context) {
    final claims = store.claims.where((claim) => claim.itemId == report.id);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!kIsWeb && report.imagePath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  File(report.imagePath!),
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            const SizedBox(height: 16),
            _StatusPill(isLost: report.isLost),
            const SizedBox(height: 10),
            Text(
              report.name,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Text(report.description),
            const SizedBox(height: 16),
            _DetailRow(icon: Icons.category_outlined, text: report.category),
            _DetailRow(icon: Icons.place_outlined, text: report.location),
            _DetailRow(
              icon: Icons.calendar_today_outlined,
              text: MaterialLocalizations.of(context)
                  .formatMediumDate(report.date),
            ),
            if (claims.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Your claim status: ${claims.first.status}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () async {
                  final submitted = await showModalBottomSheet<bool>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    showDragHandle: true,
                    builder: (_) =>
                        ClaimFormSheet(store: store, report: report),
                  );
                  if (submitted == true && context.mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Claim request submitted.')),
                    );
                  }
                },
                icon: const Icon(Icons.send_outlined),
                label: const Text('Submit a claim'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF61718A)),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class ClaimFormSheet extends StatefulWidget {
  const ClaimFormSheet({required this.store, required this.report, super.key});

  final LocalAppStore store;
  final ItemReport report;

  @override
  State<ClaimFormSheet> createState() => _ClaimFormSheetState();
}

class _ClaimFormSheetState extends State<ClaimFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _contactController;
  final _messageController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.store.profile.name);
    _contactController = TextEditingController(
      text: widget.store.profile.contact,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    try {
      await widget.store.addClaim(
        ClaimRequest(
          id: now.microsecondsSinceEpoch.toString(),
          itemId: widget.report.id,
          claimantName: _nameController.text.trim(),
          contact: _contactController.text.trim(),
          message: _messageController.text.trim(),
          createdAt: now,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not submit the claim: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Claim ${widget.report.name}',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Your name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contactController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email or phone',
                  prefixIcon: Icon(Icons.contact_mail_outlined),
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _messageController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'How can you identify it? (optional)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Send claim request'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _requiredValidator(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required' : null;
}

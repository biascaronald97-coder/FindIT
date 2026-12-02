import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../models/item_report.dart';
import '../services/local_app_store.dart';

const itemCategories = [
  'Accessories',
  'Bags',
  'Books & stationery',
  'Clothing',
  'Electronics',
  'Keys & cards',
  'Other',
];

Future<void> showReportForm(
  BuildContext context,
  LocalAppStore store, {
  required bool isLost,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => ReportFormSheet(store: store, isLost: isLost),
  );
  if (saved == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isLost ? 'Lost item report saved.' : 'Found item saved.'),
      ),
    );
  }
}

class ReportFormSheet extends StatefulWidget {
  const ReportFormSheet({required this.store, required this.isLost, super.key});

  final LocalAppStore store;
  final bool isLost;

  @override
  State<ReportFormSheet> createState() => _ReportFormSheetState();
}

class _ReportFormSheetState extends State<ReportFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _imagePicker = ImagePicker();
  String _category = itemCategories.first;
  DateTime _date = DateTime.now();
  String? _imagePath;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (selected != null && mounted) setState(() => _date = selected);
  }

  Future<void> _chooseImage() async {
    try {
      if (kIsWeb) {
        throw UnsupportedError('Photo uploads are available on Android only.');
      }
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 78,
      );
      if (image == null) return;
      final documents = await getApplicationDocumentsDirectory();
      final extension = path.extension(image.path);
      final storedImage = path.join(
        documents.path,
        'findit_${DateTime.now().microsecondsSinceEpoch}'
        '${extension.isEmpty ? '.jpg' : extension}',
      );
      await File(image.path).copy(storedImage);
      if (mounted) setState(() => _imagePath = storedImage);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not select that image: $error')),
        );
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    try {
      await widget.store.addReport(
        ItemReport(
          id: now.microsecondsSinceEpoch.toString(),
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          category: _category,
          location: _locationController.text.trim(),
          date: _date,
          isLost: widget.isLost,
          createdAt: now,
          imagePath: _imagePath,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save your report: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.isLost ? 'Report a lost item' : 'Report a found item',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Item name',
                  hintText: 'e.g. Blue water bottle',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descriptionController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Add details that could help identify it',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: itemCategories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _locationController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: widget.isLost
                      ? 'Where was it lost?'
                      : 'Where was it found?',
                  hintText: 'e.g. Main library, second floor',
                  prefixIcon: const Icon(Icons.place_outlined),
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _selectDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  '${widget.isLost ? 'Date lost' : 'Date found'} · '
                  '${MaterialLocalizations.of(context).formatMediumDate(_date)}',
                ),
              ),
              const SizedBox(height: 8),
              if (_imagePath != null) ...[
                _SelectedImage(path: _imagePath!),
                TextButton.icon(
                  onPressed: () => setState(() => _imagePath = null),
                  icon: const Icon(Icons.close),
                  label: const Text('Remove image'),
                ),
              ] else
                TextButton.icon(
                  onPressed: _chooseImage,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: const Text('Add a photo (optional)'),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save report'),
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

class _SelectedImage extends StatelessWidget {
  const _SelectedImage({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return const Text('Image preview is unavailable on web.');
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.file(
        File(path),
        height: 140,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Padding(
          padding: EdgeInsets.all(12),
          child: Text('Image preview is unavailable.'),
        ),
      ),
    );
  }
}

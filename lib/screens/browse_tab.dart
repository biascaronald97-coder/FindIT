import 'package:flutter/material.dart';

import '../services/local_app_store.dart';
import 'item_sheets.dart';
import 'report_form_sheet.dart';

class BrowseTab extends StatefulWidget {
  const BrowseTab({required this.store, super.key});

  final LocalAppStore store;

  @override
  State<BrowseTab> createState() => _BrowseTabState();
}

class _BrowseTabState extends State<BrowseTab> {
  final _searchController = TextEditingController();
  String _type = 'All';
  String _category = 'All categories';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories =
        widget.store.reports.map((report) => report.category).toSet().toList()
          ..sort();
    final reports = widget.store.reports.where((report) {
      final matchesType =
          _type == 'All' ||
          (_type == 'Lost' && report.isLost) ||
          (_type == 'Found' && !report.isLost);
      final matchesCategory =
          _category == 'All categories' || report.category == _category;
      final matchesSearch = report.name.toLowerCase().contains(
        _searchController.text.trim().toLowerCase(),
      );
      return matchesType && matchesCategory && matchesSearch;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
      children: [
        Text(
          'Browse items',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Search campus lost and found reports.',
          style: TextStyle(color: Color(0xFF61718A)),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search by item name',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        const SizedBox(height: 14),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'All', label: Text('All')),
            ButtonSegment(value: 'Lost', label: Text('Lost')),
            ButtonSegment(value: 'Found', label: Text('Found')),
          ],
          selected: {_type},
          onSelectionChanged: (selection) =>
              setState(() => _type = selection.first),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _category,
          decoration: const InputDecoration(
            labelText: 'Category',
            prefixIcon: Icon(Icons.filter_list_rounded),
          ),
          items: [
            const DropdownMenuItem(
              value: 'All categories',
              child: Text('All categories'),
            ),
            ...categories.map(
              (category) =>
                  DropdownMenuItem(value: category, child: Text(category)),
            ),
          ],
          onChanged: (category) {
            if (category != null) setState(() => _category = category);
          },
        ),
        const SizedBox(height: 16),
        if (reports.isEmpty)
          _NoBrowseResults(
            hasReports: widget.store.reports.isNotEmpty,
            onReportLost: () =>
                showReportForm(context, widget.store, isLost: true),
          )
        else ...[
          Text(
            '${reports.length} ${reports.length == 1 ? 'item' : 'items'}',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: const Color(0xFF61718A)),
          ),
          const SizedBox(height: 8),
          ...reports.map(
            (report) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ItemReportTile(
                report: report,
                onTap: () => showItemDetails(context, widget.store, report),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _NoBrowseResults extends StatelessWidget {
  const _NoBrowseResults({
    required this.hasReports,
    required this.onReportLost,
  });

  final bool hasReports;
  final VoidCallback onReportLost;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      children: [
        const Icon(
          Icons.search_off_rounded,
          size: 36,
          color: Color(0xFF61718A),
        ),
        const SizedBox(height: 10),
        Text(
          hasReports ? 'No matching items' : 'No reports have been shared yet',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          hasReports
              ? 'Try another search or filter.'
              : 'Be the first to report an item.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFF61718A)),
        ),
        if (!hasReports) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onReportLost,
            icon: const Icon(Icons.add),
            label: const Text('Create a report'),
          ),
        ],
      ],
    ),
  );
}

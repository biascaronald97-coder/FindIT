import 'package:flutter/material.dart';

import '../services/local_app_store.dart';
import 'item_sheets.dart';
import 'report_form_sheet.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({required this.store, required this.onBrowse, super.key});

  final LocalAppStore store;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final lostCount = store.reports.where((report) => report.isLost).length;
    final foundCount = store.reports.length - lostCount;
    final recent = store.reports.take(3).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      children: [
        Text(
          store.profile.isComplete
              ? 'Welcome back, ${store.profile.name.split(' ').first}!'
              : 'Welcome to FindIT',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: const Color(0xFF172B4D),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'A little help from your campus community.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: const Color(0xFF61718A)),
        ),
        const SizedBox(height: 20),
        _WelcomeCard(onBrowse: onBrowse),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Lost reports',
                count: lostCount,
                icon: Icons.search_rounded,
                color: const Color(0xFF1769D2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'Found items',
                count: foundCount,
                icon: Icons.inventory_2_outlined,
                color: const Color(0xFF16836D),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Quick actions',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                title: 'I lost something',
                subtitle: 'Report a missing item',
                icon: Icons.help_outline_rounded,
                onTap: () => showReportForm(context, store, isLost: true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                title: 'I found something',
                subtitle: 'Help its owner find it',
                icon: Icons.volunteer_activism_outlined,
                onTap: () => showReportForm(context, store, isLost: false),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recently reported',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            TextButton(onPressed: onBrowse, child: const Text('See all')),
          ],
        ),
        if (recent.isEmpty)
          const _EmptyRecent()
        else
          ...recent.map(
            (report) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ItemReportTile(
                report: report,
                onTap: () => showItemDetails(context, store, report),
              ),
            ),
          ),
      ],
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF1769D2), Color(0xFF4292ED)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.travel_explore_rounded,
            color: Colors.white,
            size: 32,
          ),
          const SizedBox(height: 12),
          Text(
            'Lost it on campus?\nLet’s get it back.',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Browse reports or share a new sighting with your campus.',
            style: TextStyle(color: Colors.white70, height: 1.4),
          ),
          const SizedBox(height: 14),
          FilledButton.tonal(
            onPressed: onBrowse,
            style: FilledButton.styleFrom(
              foregroundColor: const Color(0xFF1458AC),
              backgroundColor: Colors.white,
            ),
            child: const Text('Browse items'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 10),
            Text(
              '$count',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: const Color(0xFF61718A)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: const Color(0xFF1769D2)),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: const Color(0xFF61718A)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyRecent extends StatelessWidget {
  const _EmptyRecent();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Row(
      children: [
        Icon(Icons.inbox_outlined, color: Color(0xFF61718A)),
        SizedBox(width: 12),
        Expanded(
          child: Text('No reports yet. Use a quick action to get started.'),
        ),
      ],
    ),
  );
}

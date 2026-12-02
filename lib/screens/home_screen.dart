import 'package:flutter/material.dart';

import '../services/local_app_store.dart';
import 'browse_tab.dart';
import 'dashboard_tab.dart';
import 'report_form_sheet.dart';
import 'profile_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({required this.store, super.key});

  final LocalAppStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  Future<void> _chooseReportType() async {
    final isLost = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'What would you like to report?',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.search_rounded),
              title: const Text('I lost an item'),
              onTap: () => Navigator.pop(context, true),
            ),
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: const Text('I found an item'),
              onTap: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    );
    if (isLost != null && mounted) {
      await showReportForm(context, widget.store, isLost: isLost);
    }
  }

  @override
  void initState() {
    super.initState();
    widget.store.load();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardTab(
        store: widget.store,
        onBrowse: () => setState(() => _selectedIndex = 1),
      ),
      BrowseTab(store: widget.store),
      ProfileTab(store: widget.store),
    ];

    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text(
            'FindIT',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFFEAF3FF),
                child: Text(
                  widget.store.profile.name.isEmpty
                      ? 'F'
                      : widget.store.profile.name.trim()[0].toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF1769D2),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              if (widget.store.errorMessage != null)
                MaterialBanner(
                  content: Text(widget.store.errorMessage!),
                  leading: const Icon(Icons.error_outline),
                  actions: [
                    TextButton(
                      onPressed: widget.store.retryLoad,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              Expanded(
                child: widget.store.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: KeyedSubtree(
                          key: ValueKey(_selectedIndex),
                          child: pages[_selectedIndex],
                        ),
                      ),
              ),
            ],
          ),
        ),
        floatingActionButton: _selectedIndex == 2
            ? null
            : FloatingActionButton.extended(
                onPressed: _chooseReportType,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Report item'),
              ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.space_dashboard_outlined),
              selectedIcon: Icon(Icons.space_dashboard_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_rounded),
              label: 'Browse',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

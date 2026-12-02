import 'package:flutter/material.dart';

import '../models/item_report.dart';
import '../services/local_app_store.dart';
import 'item_sheets.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({required this.store, super.key});

  final LocalAppStore store;

  @override
  Widget build(BuildContext context) {
    final profile = store.profile;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      children: [
        Text(
          'My profile',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: const Color(0xFFEAF3FF),
                  child: Text(
                    profile.name.isEmpty
                        ? '?'
                        : profile.name.trim()[0].toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF1769D2),
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  profile.name.isEmpty ? 'Student profile' : profile.name,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  profile.contact.isEmpty
                      ? 'Add contact information for your claims'
                      : profile.contact,
                  style: const TextStyle(color: Color(0xFF61718A)),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () => _editProfile(context, store),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(
                    profile.isComplete ? 'Edit profile' : 'Set up profile',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        _SectionTitle(title: 'My reports', count: store.reports.length),
        const SizedBox(height: 8),
        if (store.reports.isEmpty)
          const _EmptySection(message: 'Your item reports will appear here.')
        else
          ...store.reports.map(
            (report) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ItemReportTile(
                report: report,
                onTap: () => showItemDetails(context, store, report),
              ),
            ),
          ),
        const SizedBox(height: 16),
        _SectionTitle(title: 'Claim requests', count: store.claims.length),
        const SizedBox(height: 8),
        if (store.claims.isEmpty)
          const _EmptySection(message: 'Your claim requests will appear here.')
        else
          ...store.claims.map(
            (claim) => _ClaimTile(
              claim: claim,
              report: _reportForClaim(store.reports, claim),
            ),
          ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: profile.isComplete ? () => _logout(context, store) : null,
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Log out'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFB42318),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'This app stores reports and profile details on this device. '
          'There is no campus-wide account or shared server yet.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF61718A), fontSize: 12),
        ),
      ],
    );
  }

  static ItemReport? _reportForClaim(
    List<ItemReport> reports,
    ClaimRequest claim,
  ) {
    for (final report in reports) {
      if (report.id == claim.itemId) return report;
    }
    return null;
  }

  static Future<void> _editProfile(
    BuildContext context,
    LocalAppStore store,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: store.profile.name);
    final contactController = TextEditingController(
      text: store.profile.contact,
    );
    try {
      final result = await showModalBottomSheet<StudentProfile>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (sheetContext) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            MediaQuery.viewInsetsOf(sheetContext).bottom + 20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Student information',
                  style: Theme.of(sheetContext).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: contactController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email or phone',
                    prefixIcon: Icon(Icons.contact_mail_outlined),
                  ),
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                        Navigator.of(sheetContext).pop(
                          StudentProfile(
                            name: nameController.text.trim(),
                            contact: contactController.text.trim(),
                          ),
                        );
                      }
                    },
                    child: const Text('Save profile'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      if (result != null) {
        await store.saveProfile(result);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile saved on this device.')),
          );
        }
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save your profile: $error')),
        );
      }
    } finally {
      nameController.dispose();
      contactController.dispose();
    }
  }

  static Future<void> _logout(BuildContext context, LocalAppStore store) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out on this device?'),
        content: const Text(
          'Your saved student details will be cleared. Reports and claims '
          'will remain on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await store.clearProfile();
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not clear profile: $error')),
        );
      }
    }
  }

  static String? _requiredValidator(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required' : null;
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      CircleAvatar(
        radius: 13,
        backgroundColor: const Color(0xFFEAF3FF),
        child: Text(
          '$count',
          style: const TextStyle(
            color: Color(0xFF1769D2),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(message, style: const TextStyle(color: Color(0xFF61718A))),
  );
}

class _ClaimTile extends StatelessWidget {
  const _ClaimTile({required this.claim, required this.report});

  final ClaimRequest claim;
  final ItemReport? report;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      leading: const CircleAvatar(
        backgroundColor: Color(0xFFEAF3FF),
        child: Icon(Icons.send_outlined, color: Color(0xFF1769D2)),
      ),
      title: Text(report?.name ?? 'Item report no longer available'),
      subtitle: Text('Claimed by ${claim.claimantName} · ${claim.status}'),
      isThreeLine: false,
    ),
  );
}

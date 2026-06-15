import 'package:flutter/material.dart';

import '../login.dart';
import '../models/truecaller_profile.dart';
import '../services/session_service.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.profile});

  final TruecallerProfile profile;

  Future<void> _logout(BuildContext context) async {
    await SessionService().clearSession();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const Login()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final details = <String, String>{
      'Name': profile.fullName.isEmpty ? '—' : profile.fullName,
      'Phone number': profile.phoneNumber.isEmpty ? '—' : profile.phoneNumber,
      'User ID': profile.id.isEmpty ? '—' : profile.id,
      if (profile.email != null && profile.email!.isNotEmpty)
        'Email': profile.email!,
      if (profile.countryCode != null && profile.countryCode!.isNotEmpty)
        'Country code': profile.countryCode!,
      if (profile.phoneVerified != null)
        'Phone verified': profile.phoneVerified! ? 'Yes' : 'No',
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundImage: profile.picture != null &&
                            profile.picture!.isNotEmpty
                        ? NetworkImage(profile.picture!)
                        : null,
                    child: profile.picture == null || profile.picture!.isEmpty
                        ? const Icon(Icons.person, size: 44)
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    profile.fullName.isEmpty
                        ? 'Truecaller user'
                        : profile.fullName,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (profile.phoneNumber.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        profile.phoneNumber,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Your details',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ...details.entries.map(
              (entry) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.key,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      const SizedBox(height: 4),
                      SelectableText(
                        entry.value,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _logout(context),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}

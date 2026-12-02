import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../../core/env.dart';
import 'about_screen.dart';

import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final model = context.watch<UsersModel>();

    final cities = {
      ...model.items.map((user) => user.address.city),
      settings.cityFilter,
    }.where((city) => city.isNotEmpty).toList()..sort();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            subtitle: const Text('Remember appearance'),
            value: settings.darkMode,
            onChanged: (value) async {
              await settings.setDarkMode(value);
            },
          ),
          const Divider(),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: settings.cityFilter,
            decoration: const InputDecoration(
              labelText: 'Filter by city',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem(value: '', child: Text('All cities')),
              ...cities.map(
                (city) => DropdownMenuItem(value: city, child: Text(city)),
              ),
            ],
            onChanged: (value) async {
              await settings.setCityFilter(value ?? '');
            },
          ),
          const SizedBox(height: 24),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
          if (kDebugMode)
            ListTile(
              title: const Text('Developer: API host'),
              subtitle: Text(settings.apiHost),
              onTap: () async {
                final host = await showDialog<String>(
                  context: context,
                  builder: (context) => SimpleDialog(
                    title: const Text('API host'),
                    children: [
                      for (final host in {
                        Env.host,
                        if (Env.host != 'jsonplaceholder.typicode.com')
                          'jsonplaceholder.typicode.com',
                        'example.invalid',
                      })
                        SimpleDialogOption(
                          onPressed: () => Navigator.pop(context, host),
                          child: Text(host),
                        ),
                    ],
                  ),
                );
                if (host != null) await settings.setApiHost(host);
              },
            ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () async {
              await context.read<AuthModel>().logout();
            },
          ),
        ],
      ),
    );
  }
}

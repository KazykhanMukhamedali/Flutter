import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import 'settings_model.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final host = context.watch<SettingsModel>().apiHost;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final info = snapshot.data;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Icon(Icons.groups, size: 80, color: Color(0xFF800020)),
              const Center(
                child: Text(
                  'Users',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
              ),
              Center(
                child: Text(
                  info == null
                      ? 'Loading version…'
                      : 'Version ${info.version} (${info.buildNumber})',
                ),
              ),
              const SizedBox(height: 24),
              const ListTile(
                title: Text('Build mode'),
                subtitle: Text(
                  kReleaseMode
                      ? 'release'
                      : kProfileMode
                      ? 'profile'
                      : 'debug',
                ),
              ),
              const ListTile(
                title: Text('Environment'),
                subtitle: Text(Env.name),
              ),
              ListTile(title: const Text('API host'), subtitle: Text(host)),
              const ListTile(
                title: Text('Build-time host'),
                subtitle: Text(Env.host),
              ),
              const ListTile(
                title: Text('Fake mode'),
                subtitle: Text(Env.useFakes ? 'On' : 'Off'),
              ),
              ListTile(
                title: const Text('Open source licenses'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Users',
                  applicationVersion: info?.version,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

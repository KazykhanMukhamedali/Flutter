import '../settings/settings_model.dart';
import '../settings/settings_page.dart';
import '../profile/profile_page.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import 'add_user_page.dart';
import 'user_detail_page.dart';
import 'users_model.dart';

class UsersPage extends StatelessWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Users',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
            onPressed: () {
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const ProfilePage()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingsPage()));
            },
          ),
          IconButton(
            onPressed: model.loading || model.saving
                ? null
                : () async {
                    await model.refresh();
                  },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      floatingActionButton: model.loading || model.saving || model.error != null
          ? null
          : FloatingActionButton(
              backgroundColor: const Color(0xFF800020),
              foregroundColor: Colors.white,
              onPressed: () async {
                final created = await Navigator.of(context).push<bool>(
                  MaterialPageRoute<bool>(
                    builder: (context) => const AddUserPage(),
                  ),
                );

                if (!context.mounted) return;

                if (created == true) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('User created successfully!'),
                      backgroundColor: Color(0xFF388E3C),
                    ),
                  );
                }
              },
              child: const Icon(Icons.add),
            ),

      body: switch ((model.loading, model.error)) {
        (true, _) => const Center(child: CircularProgressIndicator()),

        (false, NoConnectionException()) => _errorView(
          context,
          icon: Icons.wifi_off,
          title: 'No Internet Connection',
          message: 'Check your internet connection and try again.',
        ),

        (false, ServerException(:final status)) => _errorView(
          context,
          icon: Icons.cloud_off,
          title: 'Server Error',
          message: 'Server returned status $status.',
        ),

        (false, NotFoundException()) => _errorView(
          context,
          icon: Icons.person_off_outlined,
          title: 'Not Found',
          message: 'The requested resource was not found.',
        ),

        (false, UnauthorizedException()) => _errorView(
          context,
          icon: Icons.lock_outline,
          title: 'Unauthorized',
          message: 'Access to the resource was denied.',
        ),

        (false, BadResponseException()) => _errorView(
          context,
          icon: Icons.error_outline,
          title: 'Something Went Wrong',
          message: 'The server returned invalid data.',
        ),

        (false, null) => Column(
          children: [
            if (model.fromCache)
              MaterialBanner(
                content: const Text('Saved data · no connection'),
                leading: const Icon(Icons.wifi_off),
                actions: [
                  TextButton(
                    onPressed: () async {
                      await model.refresh();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            Expanded(child: _usersList(context, model)),
          ],
        ),
      },
    );
  }

  Widget _usersList(BuildContext context, UsersModel model) {
    final settings = context.watch<SettingsModel>();
    final users = model.items.where((user) {
      return settings.cityFilter.isEmpty ||
          user.address.city == settings.cityFilter;
    }).toList();

    return RefreshIndicator(
      onRefresh: model.refresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        itemCount: users.length + 1,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '${users.length} users available',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
              ),
            );
          }

          final user = users[index - 1];

          return Card(
            elevation: 0,
            margin: EdgeInsets.zero,
            color: Theme.of(context).colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              leading: CircleAvatar(
                radius: 25,
                backgroundColor: const Color(0xFFF3E0E5),
                child: Text(
                  user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF800020),
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              title: Text(
                user.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(user.email),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 15),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          user.address.city.isEmpty
                              ? 'City not provided'
                              : user.address.city,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: const Icon(
                Icons.chevron_right,
                color: Color(0xFF800020),
              ),
              onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => UserDetailPage(user: user),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _errorView(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 80, color: const Color(0xFF800020)),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () async {
                await context.read<UsersModel>().load();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

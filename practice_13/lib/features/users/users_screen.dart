import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import '../profile/profile_screen.dart';
import 'add_user_screen.dart';
import 'user_detail_screen.dart';
import 'users_model.dart';
import 'widgets/user_tile.dart';
import 'widgets/offline_banner.dart';
import 'widgets/users_error_view.dart';
import 'widgets/users_header.dart';
import 'widgets/users_filter.dart';
import 'widgets/users_empty_view.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});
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
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: model.loading || model.saving ? null : model.refresh,
          ),
        ],
      ),
      floatingActionButton: model.loading || model.saving || model.error != null
          ? null
          : FloatingActionButton(
              onPressed: () => _add(context),
              child: const Icon(Icons.add),
            ),
      body: _body(context, model),
    );
  }

  Future<void> _add(BuildContext context) async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const AddUserScreen()),
    );
    if (context.mounted && created == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User created successfully!')),
      );
    }
  }

  Widget _body(BuildContext context, UsersModel model) {
    if (model.loading) return const Center(child: CircularProgressIndicator());
    final error = model.error;
    if (error != null) return UsersErrorView(error: error, retry: model.load);
    final settings = context.watch<SettingsModel?>();
    final city = settings?.cityFilter ?? '';
    final users = model.items
        .where((u) => city.isEmpty || u.address.city == city)
        .toList();
    return Column(
      children: [
        if (model.fromCache) OfflineBanner(retry: model.refresh),
        if (settings != null)
          UsersFilter(
            cities: model.items.map((u) => u.address.city).toSet(),
            city: city,
            onChanged: settings.setCityFilter,
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: model.refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                UsersHeader(count: users.length),
                if (users.isEmpty) const UsersEmptyView(),
                for (final user in users)
                  UserTile(
                    user: user,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => UserDetailScreen(user: user),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

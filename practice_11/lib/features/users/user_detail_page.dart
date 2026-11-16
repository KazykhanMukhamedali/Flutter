import 'package:flutter/material.dart';

import 'user.dart';

class UserDetailPage extends StatelessWidget {
  final User user;

  const UserDetailPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('User Details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 46,
              backgroundColor: colors.primary,
              child: Text(
                user.name.isEmpty ? '?' : user.name[0],
                style: const TextStyle(
                  fontSize: 36,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            user.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          Text(
            '@${user.username}',
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.primary, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text('User ID: ${user.id}', textAlign: TextAlign.center),
          const SizedBox(height: 24),
          _section(context, 'Contact Information', [
            _info(Icons.email_outlined, 'Email', user.email),
            _info(Icons.phone_outlined, 'Phone', user.phone, onTap: () {}),
            _info(
              Icons.language,
              'Website',
              user.website ?? 'Not provided',
              onTap: user.website == null ? null : () {},
            ),
          ]),
          _section(context, 'Address', [
            _info(Icons.location_city, 'City', user.address.city),
            _info(Icons.home_outlined, 'Street', user.address.street),
            _info(Icons.apartment, 'Suite', user.address.suite),
            _info(
              Icons.local_post_office_outlined,
              'Zipcode',
              user.address.zipcode,
            ),
            _info(
              Icons.location_on_outlined,
              'Latitude',
              user.address.geo.lat.toString(),
            ),
            _info(
              Icons.location_on_outlined,
              'Longitude',
              user.address.geo.lng.toString(),
            ),
          ]),
          _section(context, 'Company', [
            _info(Icons.business_outlined, 'Company Name', user.company.name),
            _info(Icons.format_quote, 'Catch Phrase', user.company.catchPhrase),
            _info(Icons.work_outline, 'Business', user.companyBs),
          ]),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }

  Widget _info(
    IconData icon,
    String label,
    String value, {
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF800020)),
      title: Text(label),
      subtitle: Text(value),
      onTap: onTap,
    );
  }
}

import 'package:flutter/material.dart';

class UsersFilter extends StatelessWidget {
  const UsersFilter({
    super.key,
    required this.cities,
    required this.city,
    required this.onChanged,
  });
  final Set<String> cities;
  final String city;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: DropdownButton<String>(
      isExpanded: true,
      value: city,
      items: [
        const DropdownMenuItem(value: '', child: Text('All cities')),
        for (final c in ({
          ...cities,
          city,
        }.where((c) => c.isNotEmpty).toList()..sort()))
          DropdownMenuItem(value: c, child: Text(c)),
      ],
      onChanged: (v) => onChanged(v ?? ''),
    ),
  );
}

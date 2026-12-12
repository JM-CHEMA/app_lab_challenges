import 'package:flutter/material.dart';

import '../theme_settings.dart';

class ProfileScreen extends StatelessWidget {
  final Map<String, dynamic> profile;
  final Future<void> Function() onLogout;
  const ProfileScreen({
    super.key,
    required this.profile,
    required this.onLogout,
  });
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final name = '${profile['firstName'] ?? ''} ${profile['lastName'] ?? ''}'
        .trim();
    final address = profile['address'];
    final location = address is Map
        ? [
            address['address'],
            address['city'],
            address['state'],
          ].whereType<String>().where((v) => v.isNotEmpty).join(', ')
        : '';
    final fields = <(IconData, String, String)>[
      (Icons.mail_outline, 'Correo electrónico', '${profile['email'] ?? ''}'),
      (Icons.phone_outlined, 'Teléfono', '${profile['phone'] ?? ''}'),
      (Icons.location_on_outlined, 'Dirección', location),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                ClipOval(
                  child: SizedBox(
                    width: 76,
                    height: 76,
                    child: Image.network(
                      '${profile['image'] ?? ''}',
                      fit: BoxFit.cover,
                      errorBuilder: (_, error, stack) => ColoredBox(
                        color: c.surfaceContainerLow,
                        child: Icon(
                          Icons.person_outline,
                          color: c.onSurface,
                          size: 36,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      Text(
                        '@${profile['username'] ?? ''}',
                        style: TextStyle(color: c.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Text(
              'INFORMACIÓN PERSONAL',
              style: TextStyle(
                color: c.primary,
                letterSpacing: 1.2,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            for (final field in fields)
              if (field.$3.isNotEmpty)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(field.$1),
                  title: Text(field.$2),
                  subtitle: Text(field.$3),
                ),
            const Divider(),
            const SizedBox(height: 16),
            Text(
              'PREFERENCIAS',
              style: TextStyle(
                color: c.primary,
                letterSpacing: 1.2,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Modo oscuro'),
              value: Theme.of(context).brightness == Brightness.dark,
              onChanged: (value) async {
                try {
                  await ThemeSettings.setDark(value);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('No se pudo guardar la preferencia'),
                      ),
                    );
                  }
                }
              },
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: c.error,
                side: BorderSide(color: c.error),
              ),
              onPressed: onLogout,
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar sesión'),
            ),
          ],
        ),
      ),
    );
  }
}

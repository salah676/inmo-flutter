import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/property_provider.dart';
import 'login_screen.dart';
import 'add_property_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Consumer<AuthProvider>(
        builder: (_, auth, __) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: const [
                  Text('Mi Perfil', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildProfileHeader(auth),
                  const SizedBox(height: 24),
                  if (auth.user != null && (auth.user!.isAgency || auth.user!.isAgent)) ...[
                    _buildMenuItem(
                      context,
                      icon: Icons.add_home_outlined,
                      title: 'Publicar Propiedad',
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddPropertyScreen())),
                    ),
                    _buildMenuItem(
                      context,
                      icon: Icons.list_alt_outlined,
                      title: 'Mis Propiedades',
                      onTap: () => context.read<PropertyProvider>().loadMyProperties(),
                    ),
                    _buildMenuItem(
                      context,
                      icon: Icons.people_outline,
                      title: 'Gestionar Equipo',
                      onTap: () {},
                    ),
                    _buildMenuItem(
                      context,
                      icon: Icons.chat_outlined,
                      title: 'Mensajes',
                      onTap: () {},
                    ),
                  ],
                  _buildMenuItem(
                    context,
                    icon: Icons.favorite_outline,
                    title: 'Favoritos',
                    onTap: () {},
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.settings_outlined,
                    title: 'Configuración',
                    onTap: () {},
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.security_outlined,
                    title: 'Seguridad',
                    onTap: () {},
                  ),
                  const SizedBox(height: 16),
                  _buildMenuItem(
                    context,
                    icon: Icons.logout,
                    title: 'Cerrar Sesión',
                    color: Colors.red,
                    onTap: () => _logout(context, auth),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(AuthProvider auth) {
    final user = auth.user;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1E40AF), Color(0xFF2563EB)]),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: Colors.white.withAlpha(38),
            child: Text(
              (user?.name ?? 'U')[0].toUpperCase(),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.name ?? 'Usuario', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                Text(user?.email ?? '', style: TextStyle(color: Colors.white.withAlpha(179))),
                if (user != null)
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(38),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(_roleLabel(user.role), style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, {required IconData icon, required String title, VoidCallback? onTap, Color? color}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon, color: color ?? const Color(0xFF2563EB)),
        title: Text(title, style: TextStyle(color: color)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onTap: onTap,
      ),
    );
  }

  String _roleLabel(String role) {
    return {
      'super_admin': 'Super Admin',
      'agency_admin': 'Agencia',
      'agent': 'Agente',
      'client': 'Cliente',
    }[role] ?? role;
  }

  void _logout(BuildContext context, AuthProvider auth) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de cerrar sesión?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Salir')),
        ],
      ),
    );
    if (confirmed == true) {
      await auth.logout();
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false,
      );
    }
  }
}

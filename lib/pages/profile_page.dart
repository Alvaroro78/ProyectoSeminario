import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/page_header.dart';
import 'package:proyecto_seminario_alvaro/components/tag.dart';
import 'package:proyecto_seminario_alvaro/models/app_user.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// A tab page displaying the user's profile and logout action.
class ProfilePage extends StatelessWidget {
  final AppUser user;
  final Function() onLogout;
  final Function() onChangePhoto;
  final bool uploadingPhoto;

  const ProfilePage({
    super.key,
    required this.user,
    required this.onLogout,
    required this.onChangePhoto,
    this.uploadingPhoto = false,
  });

  String get _roleLabel =>
      user.role == 'organizer' ? 'Organizador' : 'Invitado';

  String get _initials {
    final parts = user.name.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Widget _optionRow(BuildContext context, IconData icon, String title, String detail) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(title, style: textTheme.titleSmall),
                Text(
                  detail,
                  style: textTheme.bodySmall?.copyWith(color: AppColors.mutedText),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.mutedText),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final organizer = user.role == 'organizer';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          eyebrow: 'Cuenta',
          title: 'Mi perfil',
          badge: Tag(text: 'Activa', foreground: AppColors.primary),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              spacing: 16,
              children: [
                Column(
                  spacing: 4,
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: AppColors.primary,
                      foregroundImage: user.photoUrl == null
                          ? null
                          : NetworkImage(user.photoUrl!),
                      child: uploadingPhoto
                          ? const CircularProgressIndicator(
                              color: AppColors.surface,
                            )
                          : Text(
                              _initials,
                              style: textTheme.titleLarge?.copyWith(
                                color: AppColors.surface,
                              ),
                            ),
                    ),
                    TextButton(
                      onPressed: uploadingPhoto ? null : () => onChangePhoto(),
                      child: const Text('Cambiar foto'),
                    ),
                  ],
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(user.name, style: textTheme.titleMedium),
                          Tag(text: _roleLabel, foreground: AppColors.primary),
                        ],
                      ),
                      Text(
                        user.email,
                        style: textTheme.bodyMedium?.copyWith(color: AppColors.mutedText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'OPCIONES Y CONFIGURACIÓN',
          style: textTheme.labelSmall?.copyWith(color: AppColors.mutedText),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              _optionRow(
                context,
                organizer ? Icons.view_agenda_outlined : Icons.workspace_premium_outlined,
                organizer ? 'Mis series' : 'Mis certificados',
                organizer
                    ? 'Ciclos que organizas y sus ediciones'
                    : 'Constancias de los eventos a los que asististe',
              ),
              const Divider(height: 1),
              _optionRow(
                context,
                Icons.tune,
                'Preferencias',
                'Recordatorios y datos de contacto',
              ),
              const Divider(height: 1),
              _optionRow(
                context,
                Icons.help_outline,
                'Ayuda y soporte',
                'Mesa de ayuda para eventos',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => onLogout(),
          icon: const Icon(Icons.logout),
          label: const Text('Cerrar sesión'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.late,
            side: const BorderSide(color: AppColors.border),
          ),
        ),
      ],
    );
  }
}

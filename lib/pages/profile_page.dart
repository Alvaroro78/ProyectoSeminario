import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/page_header.dart';
import 'package:proyecto_seminario_alvaro/components/tag.dart';
import 'package:proyecto_seminario_alvaro/models/app_user.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// A tab page displaying the user's profile and logout action.
// Última pestaña de las dos Screens principales. Sin estado: avisa con onLogout / onChangePhoto.
class ProfilePage extends StatelessWidget {
  final AppUser user;
  // Avisa hacia arriba: la Screen le pasa su propia función en onLogout.
  final Function() onLogout;
  // Avisa hacia arriba: la Screen le pasa su propia función en onChangePhoto.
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

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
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
        FilledButton.icon(
          // Aquí avisa a la Screen (llama la función que le pasaron).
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

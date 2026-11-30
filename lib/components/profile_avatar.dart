import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// The round profile icon shown at the right of every app bar; shows the
/// user's photo from Supabase Storage when there is one.
// Componente. Lo usa: la barra superior de las Screens.
class ProfileAvatar extends StatelessWidget {
  final String? photoUrl;

  const ProfileAvatar({super.key, this.photoUrl});

  @override
  // Dibuja con los datos que recibió; no guarda nada propio.
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: CircleAvatar(
        radius: 17,
        backgroundColor: AppColors.primary,
        foregroundImage: photoUrl == null ? null : NetworkImage(photoUrl!),
        child: const Icon(Icons.person_outline, size: 20, color: AppColors.surface),
      ),
    );
  }
}

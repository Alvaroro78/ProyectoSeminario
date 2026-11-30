import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';

/// The round profile icon shown at the right of every app bar.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(right: 16),
      child: CircleAvatar(
        radius: 17,
        backgroundColor: AppColors.primary,
        child: Icon(Icons.person_outline, size: 20, color: AppColors.surface),
      ),
    );
  }
}

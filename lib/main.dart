import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/screens/attendance_screen.dart';
import 'package:proyecto_seminario_alvaro/screens/attendee_main_screen.dart';
import 'package:proyecto_seminario_alvaro/screens/edition_screen.dart';
import 'package:proyecto_seminario_alvaro/screens/event_detail_screen.dart';
import 'package:proyecto_seminario_alvaro/screens/form_builder_screen.dart';
import 'package:proyecto_seminario_alvaro/screens/login_screen.dart';
import 'package:proyecto_seminario_alvaro/screens/messages_screen.dart';
import 'package:proyecto_seminario_alvaro/screens/new_edition_screen.dart';
import 'package:proyecto_seminario_alvaro/screens/new_series_screen.dart';
import 'package:proyecto_seminario_alvaro/screens/organizer_main_screen.dart';
import 'package:proyecto_seminario_alvaro/screens/register_screen.dart';
import 'package:proyecto_seminario_alvaro/screens/series_screen.dart';
import 'package:proyecto_seminario_alvaro/screens/start_screen.dart';
import 'package:proyecto_seminario_alvaro/screens/tasks_screen.dart';
import 'package:proyecto_seminario_alvaro/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Arranque: inicializa Supabase con env.json y declara la tabla de rutas (nombre → Screen).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Values come from env.json: flutter run --dart-define-from-file=env.json
  await Supabase.initialize(
    url: const String.fromEnvironment('SUPABASE_URL'),
    publishableKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
  );
  runApp(const App());
}

/// The root application widget with routes and theme configuration.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ProyectoSeminarioAlvaro',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // La app arranca en StartScreen.
      initialRoute: '/',
      // Tabla de rutas: cada nombre construye su Screen. pushNamed('/x') busca aquí.
      routes: {
        '/': (context) => const StartScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/organizer': (context) => const OrganizerMainScreen(),
        '/series/new': (context) => const NewSeriesScreen(),
        '/series': (context) => const SeriesScreen(),
        '/editions/new': (context) => const NewEditionScreen(),
        '/editions': (context) => const EditionScreen(),
        '/editions/form': (context) => const FormBuilderScreen(),
        '/editions/messages': (context) => const MessagesScreen(),
        '/editions/tasks': (context) => const TasksScreen(),
        '/editions/attendance': (context) => const AttendanceScreen(),
        '/attendee': (context) => const AttendeeMainScreen(),
        '/events/detail': (context) => const EventDetailScreen(),
      },
    );
  }
}

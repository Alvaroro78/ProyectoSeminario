import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/centered_body.dart';
import 'package:proyecto_seminario_alvaro/components/load_error.dart';
import 'package:proyecto_seminario_alvaro/components/profile_avatar.dart';
import 'package:proyecto_seminario_alvaro/logic/ids.dart';
import 'package:proyecto_seminario_alvaro/logic/registrations.dart';
import 'package:proyecto_seminario_alvaro/models/app_user.dart';
import 'package:proyecto_seminario_alvaro/models/edition.dart';
import 'package:proyecto_seminario_alvaro/models/event_series.dart';
import 'package:proyecto_seminario_alvaro/models/nav_args.dart';
import 'package:proyecto_seminario_alvaro/models/registration.dart';
import 'package:proyecto_seminario_alvaro/pages/events_page.dart';
import 'package:proyecto_seminario_alvaro/pages/my_registrations_page.dart';
import 'package:proyecto_seminario_alvaro/pages/profile_page.dart';
import 'package:proyecto_seminario_alvaro/services/auth_service.dart';
import 'package:proyecto_seminario_alvaro/services/repository.dart';
import 'package:proyecto_seminario_alvaro/services/storage_service.dart';

/// The main dashboard for attendees, containing events, registrations and profile tabs.
// Ruta '/attendee'. Llega del login con el AppUser. Pestañas: EventsPage, MyRegistrationsPage, ProfilePage. Specs F-10, F-11, F-12.
class AttendeeMainScreen extends StatefulWidget {
  const AttendeeMainScreen({super.key});

  @override
  State<AttendeeMainScreen> createState() => _AttendeeMainScreenState();
}

class _AttendeeMainScreenState extends State<AttendeeMainScreen> {
  late AppUser _user;
  List<EventSeries> _series = [];
  bool _initialized = false;
  bool _uploadingPhoto = false;
  bool _loading = true;
  String? _loadError;
  int _index = 0;

  @override
  // Flutter lo llama al entrar a la pantalla; aquí ya se puede leer la ruta (en initState no).
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      // Lee lo que mandó quien abrió esta pantalla (arguments del pushNamed).
      _user = ModalRoute.of(context)!.settings.arguments as AppUser;
      _initialized = true;
      _load();
    }
  }

  Future<void> _load() async {
    // Cambia el estado y Flutter vuelve a ejecutar build.
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      // Repository.loadSeries: Supabase: lee series con todo lo de adentro en una petición.
      final series = await Repository.loadSeries();
      // Hubo await: si la pantalla ya no está, no sigue.
      if (!mounted) return;
      setState(() {
        _series = series;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = friendlyError(e);
      });
    }
  }

  // Lo llama: ProfilePage.onChangePhoto.
  Future<void> _changePhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _uploadingPhoto = true;
    });
    try {
      final bytes = await picked.readAsBytes();
      final ext = picked.name.contains('.') ? picked.name.split('.').last : 'jpg';
      // StorageService.uploadProfilePhoto: Supabase Storage: sube a fotos/<id>/ y guarda foto_url.
      final url = await StorageService.uploadProfilePhoto(_user.id, bytes, ext);
      if (!mounted) return;
      setState(() {
        _user = _user.copyWith(photoUrl: url);
        _uploadingPhoto = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _uploadingPhoto = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo subir la foto: ${friendlyError(e)}')),
      );
    }
  }

  // Lo llama: ProfilePage.onLogout.
  Future<void> _logout() async {
    // AuthService.signOut: borra la sesión guardada.
    await AuthService.signOut();
    if (!mounted) return;
    // Va a otra ruta y borra toda la pila: atrás no regresa.
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  // Lo llama: EventsPage.onOpen.
  Future<void> _openEvent(EventSeries series, Edition edition) async {
    // Abre EventDetailScreen ('/events/detail') encima; el await espera lo que devuelva con pop.
    final result = await Navigator.pushNamed(
      context,
      '/events/detail',
      arguments: EventArgs(series: series, edition: edition, user: _user),
    );

    if (result is Map<String, String> && mounted) {
      _register(series.id, edition.id, result);
    }
  }

  Future<void> _register(
    String seriesId,
    String editionId,
    Map<String, String> answers,
  ) async {
    final seriesIndex = _series.indexWhere((s) => s.id == seriesId);
    if (seriesIndex < 0) return;
    final series = _series[seriesIndex];
    final editionIndex = series.editions.indexWhere((e) => e.id == editionId);
    if (editionIndex < 0) return;
    final edition = series.editions[editionIndex];
    // freeSpots → logic/registrations.dart: cupo − inscritos.
    if (isRegistered(edition, _user.id) || freeSpots(edition) <= 0) return;

    final registration = Registration(
      // generateId → logic/ids.dart: UUID v4 para Supabase.
      id: generateId(),
      userId: _user.id,
      userName: _user.name,
      userEmail: _user.email,
      // nextRegistrationCode → logic/registrations.dart: código R<edición>-<consecutivo>.
      code: nextRegistrationCode(edition),
      registeredAt: DateTime.now(),
      attended: false,
      answers: answers,
    );

    final editions = [...series.editions];
    editions[editionIndex] = edition.copyWith(
      registrations: [...edition.registrations, registration],
    );
    final updatedSeries = [..._series];
    updatedSeries[seriesIndex] = series.copyWith(editions: editions);

    setState(() {
      _series = updatedSeries;
      _index = 1;
    });

    try {
      // Repository.insertRegistrations: Supabase: inserta en inscripciones y respuestas.
      await Repository.insertRegistrations(editionId, [registration]);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se guardó la inscripción: ${friendlyError(e)}')),
      );
      _load();
    }
  }

  String get _title {
    switch (_index) {
      case 0:
        return 'Eventos';
      case 1:
        return 'Mis inscripciones';
      case 2:
      default:
        return 'Perfil';
    }
  }

  @override
  // Dibuja con el estado actual; se vuelve a ejecutar en cada setState.
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [ProfileAvatar(photoUrl: _user.photoUrl)],
      ),
      body: CenteredBody(
        child: _index < 2 && _loading
            ? const Padding(
                padding: EdgeInsets.only(top: 64),
                child: Center(child: CircularProgressIndicator()),
              )
            : _index < 2 && _loadError != null
                ? LoadError(message: _loadError!, onRetry: _load)
                : IndexedStack(
          index: _index,
          children: [
            EventsPage(
              userName: _user.name,
              series: _series,
              userId: _user.id,
              // Cuando el componente llama onOpen, corre _openEvent de esta Screen.
              onOpen: (s, e) => _openEvent(s, e),
            ),
            MyRegistrationsPage(
              series: _series,
              user: _user,
            ),
            ProfilePage(
              user: _user,
              // onLogout → _logout de esta Screen.
              onLogout: _logout,
              // onChangePhoto → _changePhoto de esta Screen.
              onChangePhoto: _changePhoto,
              uploadingPhoto: _uploadingPhoto,
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Eventos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.confirmation_number_outlined),
            label: 'Inscripciones',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proyecto_seminario_alvaro/components/centered_body.dart';
import 'package:proyecto_seminario_alvaro/components/load_error.dart';
import 'package:proyecto_seminario_alvaro/components/profile_avatar.dart';
import 'package:proyecto_seminario_alvaro/data/seed.dart';
import 'package:proyecto_seminario_alvaro/models/app_user.dart';
import 'package:proyecto_seminario_alvaro/models/event_series.dart';
import 'package:proyecto_seminario_alvaro/pages/profile_page.dart';
import 'package:proyecto_seminario_alvaro/pages/series_page.dart';
import 'package:proyecto_seminario_alvaro/services/auth_service.dart';
import 'package:proyecto_seminario_alvaro/services/repository.dart';
import 'package:proyecto_seminario_alvaro/services/storage_service.dart';

/// The main dashboard for organizers, containing series and profile tabs.
// Ruta '/organizer'. Llega del login con el AppUser en arguments. Pestañas: SeriesPage y ProfilePage. Spec F-02.
class OrganizerMainScreen extends StatefulWidget {
  const OrganizerMainScreen({super.key});

  @override
  State<OrganizerMainScreen> createState() => _OrganizerMainScreenState();
}

class _OrganizerMainScreenState extends State<OrganizerMainScreen> {
  late AppUser _user;
  List<EventSeries> _series = [];
  bool _initialized = false;
  bool _uploadingPhoto = false;
  bool _loading = true;
  String? _loadError;
  bool _canSeed = false;
  bool _seeding = false;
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
      final series = await Repository.loadSeries(organizerId: _user.id);
      // Repository.isEmpty: Supabase: ¿la tabla series está vacía? (botón de demo).
      final canSeed = series.isEmpty && await Repository.isEmpty();
      // Hubo await: si la pantalla ya no está, no sigue.
      if (!mounted) return;
      setState(() {
        _series = series;
        _canSeed = canSeed;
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

  void _showError(Object e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(friendlyError(e))),
    );
  }

  // Lo llama: SeriesPage.onSeed.
  Future<void> _seed() async {
    setState(() {
      _seeding = true;
    });
    try {
      // seedDemoData: data/seed.dart: carga los datos de práctica a Supabase.
      await seedDemoData();
    } catch (e) {
      if (mounted) _showError(e);
    }
    if (!mounted) return;
    setState(() {
      _seeding = false;
    });
    _load();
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

  // Lo llama: un botón.
  Future<void> _newSeries() async {
    final names = _series.map((s) => s.name).toList();
    // Abre NewSeriesScreen ('/series/new') encima; el await espera lo que devuelva con pop.
    final created = await Navigator.pushNamed(
      context,
      '/series/new',
      arguments: names,
    );

    if (created is EventSeries && mounted) {
      final series = created.copyWith(organizerId: _user.id);
      setState(() {
        _series = [..._series, series];
      });
      try {
        // Repository.insertSeries: Supabase: inserta en series.
        await Repository.insertSeries(series);
      } catch (e) {
        if (!mounted) return;
        _showError(e);
        _load();
      }
    }
  }

  // Lo llama: SeriesPage.onOpen.
  Future<void> _openSeries(EventSeries series) async {
    // Abre SeriesScreen ('/series') encima; el await espera lo que devuelva con pop.
    final updated = await Navigator.pushNamed(
      context,
      '/series',
      arguments: series,
    );

    if (updated is EventSeries && mounted) {
      setState(() {
        final index = _series.indexWhere((s) => s.id == updated.id);
        if (index >= 0) {
          _series[index] = updated;
        }
      });
    }
  }

  Widget _seriesTab() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.only(top: 64),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_loadError != null) {
      return LoadError(message: _loadError!, onRetry: _load);
    }
    return SeriesPage(
      userName: _user.name,
      series: _series,
      // onOpen → _openSeries de esta Screen.
      onOpen: _openSeries,
      onSeed: _canSeed ? _seed : null,
      seeding: _seeding,
    );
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
        title: Text(_index == 0 ? 'Series' : 'Perfil'),
        actions: [ProfileAvatar(photoUrl: _user.photoUrl)],
      ),
      body: CenteredBody(
        child: IndexedStack(
          index: _index,
          children: [
            _seriesTab(),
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
            icon: Icon(Icons.view_agenda_outlined),
            label: 'Series',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              // onPressed → _newSeries de esta Screen.
              onPressed: _newSeries,
              icon: const Icon(Icons.add),
              label: const Text('Nueva serie'),
            )
          : null,
    );
  }
}

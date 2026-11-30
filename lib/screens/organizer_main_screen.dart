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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _user = ModalRoute.of(context)!.settings.arguments as AppUser;
      _initialized = true;
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final series = await Repository.loadSeries(organizerId: _user.id);
      final canSeed = series.isEmpty && await Repository.isEmpty();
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

  Future<void> _seed() async {
    setState(() {
      _seeding = true;
    });
    try {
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

  Future<void> _logout() async {
    await AuthService.signOut();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  Future<void> _newSeries() async {
    final names = _series.map((s) => s.name).toList();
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
        await Repository.insertSeries(series);
      } catch (e) {
        if (!mounted) return;
        _showError(e);
        _load();
      }
    }
  }

  Future<void> _openSeries(EventSeries series) async {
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
      onOpen: _openSeries,
      onSeed: _canSeed ? _seed : null,
      seeding: _seeding,
    );
  }

  @override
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
              onLogout: _logout,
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
              onPressed: _newSeries,
              icon: const Icon(Icons.add),
              label: const Text('Nueva serie'),
            )
          : null,
    );
  }
}

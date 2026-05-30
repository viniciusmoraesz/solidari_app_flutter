import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../theme/app_colors.dart' as colors;
import '../../services/location_service.dart';
import '../../services/ong_service.dart';
import '../../models/ong_model.dart';

const _defaultCenter = LatLng(-23.5505, -46.6333);

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  String _selectedFilter = 'Todos os Pontos';
  final _mapController = MapController();
  LatLng? _currentPosition;
  LocationStatus _locationStatus = LocationStatus.loading;
  StreamSubscription<Position>? _positionSubscription;
  List<OngModel> _ongs = [];
  final _ongService = OngService();

  @override
  void initState() {
    super.initState();
    _initLocation(); // _loadOngs é chamado dentro de _initLocation com a posição real
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _initLocation() async {
    final result = await LocationService.requestAndGetPosition();
    if (!mounted) return;

    if (result.status != LocationStatus.ready) {
      setState(() => _locationStatus = result.status);
      _loadOngs(); // sem posição — usa coordenadas padrão
      return;
    }

    final latLng = LatLng(
      result.position!.latitude,
      result.position!.longitude,
    );
    setState(() {
      _currentPosition = latLng;
      _locationStatus = LocationStatus.ready;
    });

    _mapController.move(latLng, 15);
    _loadOngs(latLng); // posiciona marcadores perto do usuário real

    _positionSubscription = LocationService.positionStream().listen((pos) {
      if (!mounted) return;
      final updated = LatLng(pos.latitude, pos.longitude);
      setState(() => _currentPosition = updated);
      _mapController.move(updated, _mapController.camera.zoom);
    });
  }

  Future<void> _loadOngs([LatLng? center]) async {
    try {
      final lat = center?.latitude ?? -22.9099; // Campinas como fallback
      final lng = center?.longitude ?? -47.0626;
      final ongs = await _ongService.getOngsNear(lat, lng);
      if (!mounted) return;
      setState(() => _ongs = ongs);
    } catch (_) {
      // falha silenciosa — mapa continua funcional sem marcadores de ONG
    }
  }

  void _goToMyLocation() {
    if (_currentPosition == null) return;
    _mapController.move(_currentPosition!, 15);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.backgroundStart,
      body: Stack(
        children: [
          Column(
            children: [
              // Header com gradiente — idêntico às outras telas
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [colors.backgroundStart, colors.backgroundEnd],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: _AppHeader(),
                  ),
                ),
              ),
              // Mapa ocupa o resto do espaço
              Expanded(
                child: _MapSection(
                  selectedFilter: _selectedFilter,
                  onFilterSelected: (f) =>
                      setState(() => _selectedFilter = f),
                  mapController: _mapController,
                  currentPosition: _currentPosition,
                  locationStatus: _locationStatus,
                  ongs: _ongs,
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _BottomCard(onLocationButtonTap: _goToMyLocation),
          ),
        ],
      ),
    );
  }
}

// Header — idêntico ao _TopBar do CashbackScreen
class _AppHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: colors.greenLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person, color: colors.white),
            ),
            const SizedBox(width: 8),
            const Text(
              'Solidari',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: colors.greenDark,
              ),
            ),
          ],
        ),
        const Icon(Icons.notifications, color: colors.greenDark, size: 28),
      ],
    );
  }
}

// MapSection — mapa limpo + search + filtros + marcadores de POI
class _MapSection extends StatelessWidget {
  const _MapSection({
    required this.selectedFilter,
    required this.onFilterSelected,
    required this.mapController,
    this.currentPosition,
    this.locationStatus = LocationStatus.loading,
    this.ongs = const [],
  });

  final String selectedFilter;
  final ValueChanged<String> onFilterSelected;
  final MapController mapController;
  final LatLng? currentPosition;
  final LocationStatus locationStatus;
  final List<OngModel> ongs;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Mapa limpo, sem overlay escuro
        Positioned.fill(
          child: FlutterMap(
            mapController: mapController,
            options: const MapOptions(
              initialCenter: _defaultCenter,
              initialZoom: 15,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.solidari.app',
              ),
              if (ongs.isNotEmpty)
                MarkerLayer(
                  markers: ongs.map((ong) => Marker(
                    point: LatLng(ong.lat, ong.lng),
                    width: 42,
                    height: 42,
                    child: _OngMapMarker(category: ong.category),
                  )).toList(),
                ),
              if (currentPosition != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: currentPosition!,
                      width: 44,
                      height: 44,
                      child: Container(
                        decoration: BoxDecoration(
                          color: colors.greenDark,
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: colors.greenDark.withValues(alpha: 0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.my_location,
                          color: colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),

        // Gradiente sutil no topo — só para legibilidade da search bar
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 130,
          child: IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.backgroundEnd.withValues(alpha: 0.85),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),

        // Status de localização centralizado
        if (locationStatus != LocationStatus.ready)
          Positioned.fill(
            child: Center(
              child: _LocationStatusWidget(status: locationStatus),
            ),
          ),

        // Search bar + filtros + marcadores de POI
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              const _SearchBar(),
              const SizedBox(height: 10),
              _FilterRow(
                selectedFilter: selectedFilter,
                onFilterSelected: onFilterSelected,
              ),
              // Marcadores de POI flutuando sobre o mapa
              Expanded(
                child: Stack(
                  children: [
                    Align(
                      alignment: const Alignment(0.85, -0.7),
                      child: _PoiMarker(
                        icon: Icons.medical_services_outlined,
                        label: 'Centro de Saúde',
                        accentColor: colors.greenLight,
                      ),
                    ),
                    Align(
                      alignment: const Alignment(0.0, -0.1),
                      child: _PoiMarker(
                        icon: Icons.volunteer_activism,
                        label: 'Cozinha Comunitária',
                        accentColor: colors.greenDark,
                      ),
                    ),
                    Align(
                      alignment: const Alignment(-0.2, 0.5),
                      child: _PoiMarker(
                        icon: Icons.store_outlined,
                        label: 'Parceiro: EcoStore',
                        accentColor: colors.greenAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// SearchBar — pill branco com sombra sutil
class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: colors.white,
        borderRadius: BorderRadius.circular(27),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.search, color: colors.textHint, size: 22),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Buscar pontos de doação...',
              style: TextStyle(
                color: colors.textHint,
                fontSize: 15,
                fontFamily: 'Nunito',
              ),
            ),
          ),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: colors.greenDark,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.tune, color: colors.white, size: 17),
          ),
        ],
      ),
    );
  }
}

// FilterRow — chips com mesmo estilo do _CategoriasRow do CashbackScreen
class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.selectedFilter,
    required this.onFilterSelected,
  });

  final String selectedFilter;
  final ValueChanged<String> onFilterSelected;

  static const _filters = [
    'Todos os Pontos',
    'Alimentos',
    'Roupas',
    'Saúde',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.map((filter) {
          final selected = filter == selectedFilter;
          return GestureDetector(
            onTap: () => onFilterSelected(filter),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: selected
                    ? colors.greenDark
                    : colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                filter,
                style: TextStyle(
                  fontSize: 13,
                  fontFamily: 'Nunito',
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.normal,
                  color: selected ? colors.white : colors.textSecondary,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// Marcador de POI — estilo consistente com os cards do app
class _PoiMarker extends StatelessWidget {
  const _PoiMarker({
    required this.icon,
    required this.label,
    required this.accentColor,
  });

  final IconData icon;
  final String label;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: accentColor,
            shape: BoxShape.circle,
            border: Border.all(color: colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(icon, color: colors.white, size: 22),
        ),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            color: colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
              fontFamily: 'Nunito',
            ),
          ),
        ),
      ],
    );
  }
}

// Marcador de ONG no mapa (MarkerLayer do FlutterMap)
class _OngMapMarker extends StatelessWidget {
  const _OngMapMarker({required this.category});
  final String category;

  static const _categoryColors = {
    'Alimentos': Color(0xFF2D6A4F),
    'Educação': Color(0xFF1565C0),
    'Saúde': Color(0xFFC62828),
    'Meio Ambiente': Color(0xFF2E7D32),
    'Roupas': Color(0xFF6A1B9A),
  };

  static IconData _iconFor(String cat) => switch (cat) {
        'Alimentos' => Icons.restaurant,
        'Educação' => Icons.school,
        'Saúde' => Icons.medical_services,
        'Meio Ambiente' => Icons.park,
        'Roupas' => Icons.checkroom,
        _ => Icons.volunteer_activism,
      };

  @override
  Widget build(BuildContext context) {
    final color = _categoryColors[category] ?? colors.greenDark;
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(_iconFor(category), color: colors.white, size: 18),
    );
  }
}

// Status de localização — card branco centralizado
class _LocationStatusWidget extends StatelessWidget {
  const _LocationStatusWidget({required this.status});
  final LocationStatus status;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      LocationStatus.loading => const CircularProgressIndicator(
          color: colors.greenLight,
        ),
      LocationStatus.permissionDenied => _StatusCard(
          icon: Icons.location_off_outlined,
          message: 'Permissão negada.\nToque para tentar novamente.',
          onTap: LocationService.requestAndGetPosition,
        ),
      LocationStatus.permissionDeniedForever => _StatusCard(
          icon: Icons.location_disabled_outlined,
          message: 'Permissão negada permanentemente.\nAbra as configurações.',
          onTap: LocationService.openSettings,
        ),
      LocationStatus.serviceDisabled => _StatusCard(
          icon: Icons.gps_off,
          message: 'Serviço de localização desativado.',
        ),
      LocationStatus.ready => const SizedBox.shrink(),
    };
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.message,
    this.onTap,
  });

  final IconData icon;
  final String message;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 32),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: colors.greenLight.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: colors.greenDark, size: 26),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: colors.textPrimary,
                fontSize: 14,
                height: 1.5,
                fontFamily: 'Nunito',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Card inferior — localização ativa + botão "minha localização" + nav
class _BottomCard extends StatelessWidget {
  const _BottomCard({this.onLocationButtonTap});
  final VoidCallback? onLocationButtonTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            color: colors.white,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            children: [
              // Alça de drag
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.cardBackground,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Barra de acento verde
                  Container(
                    width: 4,
                    height: 72,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [colors.greenLight, colors.greenDark],
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Badge "Ativo agora"
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colors.greenLight.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'ATIVO AGORA',
                            style: TextStyle(
                              color: colors.greenDark,
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                              fontFamily: 'Nunito',
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Banco de Alimentos Comunitário',
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            fontFamily: 'Nunito',
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 13,
                              color: colors.greenAccent,
                            ),
                            const SizedBox(width: 3),
                            const Text(
                              '0,6 km de distância',
                              style: TextStyle(
                                color: colors.greenAccent,
                                fontSize: 12,
                                fontFamily: 'Nunito',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Botão minha localização — gradiente do projeto
                  GestureDetector(
                    onTap: onLocationButtonTap,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [colors.greenLight, colors.greenDark],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.my_location,
                        color: colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const _LocationBottomNav(),
      ],
    );
  }
}

// NavigationBar — Localização selecionada
class _LocationBottomNav extends StatelessWidget {
  const _LocationBottomNav();

  @override
  Widget build(BuildContext context) {
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        indicatorColor: colors.greenLight,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: colors.greenDark);
          }
          return const IconThemeData(color: colors.textSecondary);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
                color: colors.greenDark, fontSize: 12, fontFamily: 'Nunito');
          }
          return const TextStyle(
              color: colors.textSecondary,
              fontSize: 12,
              fontFamily: 'Nunito');
        }),
      ),
      child: NavigationBar(
        backgroundColor: colors.backgroundStart,
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 1) {
            Navigator.pushReplacementNamed(context, '/cashback');
          } else if (index == 2) {
            Navigator.pushNamed(context, '/profile');
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.map), label: 'Localização'),
          NavigationDestination(
              icon: Icon(Icons.attach_money), label: 'Cashback'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
          NavigationDestination(
              icon: Icon(Icons.settings), label: 'Opções'),
        ],
      ),
    );
  }
}

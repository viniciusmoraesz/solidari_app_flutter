import '../models/ong_model.dart';
import '../repositories/ong_repository.dart';

class OngService {
  OngService({OngRepository? repository})
      : _repository = repository ?? OngRepository();

  final OngRepository _repository;

  Future<List<OngModel>> getOngs() => _repository.getOngs();

  Future<List<OngModel>> getOngsByCategory(String category) =>
      _repository.getOngsByCategory(category);

  /// Retorna ONGs com coordenadas reposicionadas ao redor do ponto [lat]/[lng].
  /// Isso garante que os marcadores apareçam visíveis no mapa do usuário.
  Future<List<OngModel>> getOngsNear(double lat, double lng) async {
    final all = await getOngs();
    final count = all.length;
    return all.asMap().entries.map((e) {
      final i = e.key;
      final ong = e.value;
      final offset = (i - count / 2) * 0.003;
      return OngModel(
        id: ong.id,
        name: ong.name,
        category: ong.category,
        city: ong.city,
        lat: lat + offset,
        lng: lng + offset * 1.5,
        description: ong.description,
        phone: ong.phone,
      );
    }).toList();
  }

  Future<OngModel?> getNearestOng(double lat, double lng) async {
    final ongs = await getOngs();
    if (ongs.isEmpty) return null;

    final sorted = List<OngModel>.from(ongs);
    sorted.sort((a, b) {
      final da = _squaredDistance(lat, lng, a.lat, a.lng);
      final db = _squaredDistance(lat, lng, b.lat, b.lng);
      return da.compareTo(db);
    });
    return sorted.first;
  }

  double _squaredDistance(
      double lat1, double lng1, double lat2, double lng2) {
    final dlat = lat1 - lat2;
    final dlng = lng1 - lng2;
    return dlat * dlat + dlng * dlng;
  }
}

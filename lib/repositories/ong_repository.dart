import '../datasources/ong_datasource.dart';
import '../models/ong_model.dart';

class OngRepository {
  OngRepository({OngDatasource? datasource})
      : _datasource = datasource ?? OngDatasource();

  final OngDatasource _datasource;

  Future<List<OngModel>> getOngs() => _datasource.fetchOngs();

  Future<List<OngModel>> getOngsByCategory(String category) async {
    final all = await getOngs();
    if (category == 'Todos') return all;
    return all.where((o) => o.category == category).toList();
  }
}

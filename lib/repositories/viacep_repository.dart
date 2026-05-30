import '../datasources/viacep_datasource.dart';
import '../models/address_model.dart';

class ViaCepRepository {
  ViaCepRepository({ViaCepDatasource? datasource})
      : _datasource = datasource ?? ViaCepDatasource();

  final ViaCepDatasource _datasource;

  Future<AddressModel> getAddress(String cep) =>
      _datasource.fetchAddress(cep);
}

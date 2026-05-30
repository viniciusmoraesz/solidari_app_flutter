import '../models/address_model.dart';
import '../repositories/viacep_repository.dart';

class ViaCepService {
  ViaCepService({ViaCepRepository? repository})
      : _repository = repository ?? ViaCepRepository();

  final ViaCepRepository _repository;

  Future<AddressModel> searchByCep(String cep) =>
      _repository.getAddress(cep);

  static bool isValidCep(String cep) {
    final cleaned = cep.replaceAll(RegExp(r'\D'), '');
    return cleaned.length == 8;
  }

  static String formatCep(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length == 8) {
      return '${cleaned.substring(0, 5)}-${cleaned.substring(5)}';
    }
    return cleaned;
  }
}

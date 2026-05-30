import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/address_model.dart';

class ViaCepDatasource {
  static const _baseUrl = 'https://viacep.com.br/ws';

  Future<AddressModel> fetchAddress(String cep) async {
    final cleanCep = cep.replaceAll(RegExp(r'\D'), '');

    if (cleanCep.length != 8) {
      throw const FormatException('CEP deve ter 8 dígitos.');
    }

    final response = await http
        .get(Uri.parse('$_baseUrl/$cleanCep/json/'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Erro ao buscar CEP: ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    // ViaCEP retorna {"erro": "true"} (string, não bool) para CEPs inválidos
    if (json.containsKey('erro')) {
      throw Exception('CEP não encontrado.');
    }

    return AddressModel.fromJson(json);
  }
}

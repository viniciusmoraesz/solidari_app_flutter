import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ong_model.dart';

// URL configurável — substituir pela URL real do MockAPI quando disponível:
// https://SEU_PROJETO.mockapi.io/api/v1/ongs
//
// O endpoint real do MockAPI deve retornar objetos no formato:
// { "id": 1, "name": "ONG Esperança", "category": "Alimentos",
//   "city": "São Paulo", "lat": -23.5480, "lng": -46.6363,
//   "description": "...", "phone": "..." }
//
// Enquanto o MockAPI não está configurado, o app usa JSONPlaceholder
// como demonstração de chamada HTTP real com parsing de JSON.
const _apiUrl = 'https://jsonplaceholder.typicode.com/users';

class OngDatasource {
  Future<List<OngModel>> fetchOngs() async {
    try {
      final response = await http
          .get(Uri.parse(_apiUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        return _localFallback();
      }

      final list = jsonDecode(response.body) as List<dynamic>;

      // Mapeamento de dados do endpoint de demonstração para o formato ONG.
      // Em produção, o MockAPI retornaria os campos diretamente.
      return list.asMap().entries.map((entry) {
        final i = entry.key;
        final user = entry.value as Map<String, dynamic>;
        final company = user['company'] as Map<String, dynamic>;
        return OngModel(
          id: user['id'] as int,
          name: user['name'] as String,
          category: OngModel.categories[i % OngModel.categories.length],
          city: 'São Paulo',
          // Distribui as ONGs ao redor do centro de SP
          lat: -23.5505 + (i - 4) * 0.006,
          lng: -46.6333 + (i - 4) * 0.006,
          description: company['catchPhrase'] as String? ?? '',
          phone: user['phone'] as String? ?? '',
        );
      }).toList();
    } catch (_) {
      return _localFallback();
    }
  }

  List<OngModel> _localFallback() {
    return const [
      OngModel(
        id: 1,
        name: 'ONG Esperança',
        category: 'Alimentos',
        city: 'São Paulo',
        lat: -23.5480,
        lng: -46.6363,
        description: 'Distribuição de alimentos para famílias em vulnerabilidade social',
        phone: '(11) 9 8765-4321',
      ),
      OngModel(
        id: 2,
        name: 'Fundação Saber',
        category: 'Educação',
        city: 'São Paulo',
        lat: -23.5550,
        lng: -46.6380,
        description: 'Apoio educacional para crianças e adolescentes em risco',
        phone: '(11) 9 8765-1234',
      ),
      OngModel(
        id: 3,
        name: 'Saúde Viva',
        category: 'Saúde',
        city: 'São Paulo',
        lat: -23.5460,
        lng: -46.6290,
        description: 'Atendimento médico e odontológico gratuito em áreas periféricas',
        phone: '(11) 9 8765-5678',
      ),
      OngModel(
        id: 4,
        name: 'EcoFuturo',
        category: 'Meio Ambiente',
        city: 'São Paulo',
        lat: -23.5580,
        lng: -46.6400,
        description: 'Reflorestamento urbano e educação ambiental nas escolas',
        phone: '(11) 9 8765-9012',
      ),
      OngModel(
        id: 5,
        name: 'Roupa e Vida',
        category: 'Roupas',
        city: 'São Paulo',
        lat: -23.5520,
        lng: -46.6270,
        description: 'Arrecadação e distribuição de roupas, calçados e cobertores',
        phone: '(11) 9 8765-3456',
      ),
    ];
  }
}

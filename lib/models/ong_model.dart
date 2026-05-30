class OngModel {
  const OngModel({
    required this.id,
    required this.name,
    required this.category,
    required this.city,
    required this.lat,
    required this.lng,
    this.description = '',
    this.phone = '',
  });

  final int id;
  final String name;
  final String category;
  final String city;
  final double lat;
  final double lng;
  final String description;
  final String phone;

  factory OngModel.fromJson(Map<String, dynamic> json) {
    return OngModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      category: json['category'] as String? ?? 'Geral',
      city: json['city'] as String? ?? 'São Paulo',
      lat: (json['lat'] as num?)?.toDouble() ?? -23.5505,
      lng: (json['lng'] as num?)?.toDouble() ?? -46.6333,
      description: json['description'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
    );
  }

  static const List<String> categories = [
    'Alimentos',
    'Educação',
    'Saúde',
    'Meio Ambiente',
    'Roupas',
  ];
}
